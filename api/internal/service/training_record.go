package service

import (
	"context"
	"fmt"
	"time"

	"github.com/spajam2025/spajam2025-pri/internal/models"
	"github.com/spajam2025/spajam2025-pri/internal/repository"
	"github.com/spajam2025/spajam2025-pri/internal/storage"
	"github.com/spajam2025/spajam2025-pri/pkg/id"
	"github.com/spajam2025/spajam2025-pri/pkg/utils"
)

type TrainingRecordService interface {
	Create(ctx context.Context, userID string, requestTime time.Time, req models.TrainingRecordRequest) (models.TrainingRecord, error)
}

type trainingRecordService struct {
	repo              repository.TrainingRecordRepository
	milestoneRepo     repository.MilestoneMastersRepository
	userMilestoneRepo repository.UserMilestonesRepository
	scoreRepo         repository.ScoreRepository
	latestScoreRepo   repository.LatestScoreRepository
	s3Storage         *storage.S3Storage
}

func NewTrainingRecordService(repo repository.TrainingRecordRepository, milestoneRepo repository.MilestoneMastersRepository, userMilestoneRepo repository.UserMilestonesRepository, scoreRepo repository.ScoreRepository, latestScoreRepo repository.LatestScoreRepository, s3Storage *storage.S3Storage) TrainingRecordService {
	return &trainingRecordService{
		repo:              repo,
		milestoneRepo:     milestoneRepo,
		userMilestoneRepo: userMilestoneRepo,
		scoreRepo:         scoreRepo,
		latestScoreRepo:   latestScoreRepo,
		s3Storage:         s3Storage,
	}
}

func (s *trainingRecordService) Create(ctx context.Context, userID string, requestTime time.Time, req models.TrainingRecordRequest) (models.TrainingRecord, error) {

	trainedAt, err := time.Parse(time.RFC3339, req.TrainedAt)
	if err != nil {
		return models.TrainingRecord{}, err
	}

	recordID := id.NewUlid(requestTime)

	// Upload images to S3
	var imageURLs []string
	for i, base64Image := range req.ImagesBase64 {
		if base64Image != "" {
			key := fmt.Sprintf("training-records/%s/image-%d.jpg", recordID, i)
			imageURL, err := s.s3Storage.UploadBase64Image(ctx, key, base64Image)
			if err != nil {
				return models.TrainingRecord{}, fmt.Errorf("failed to upload image %d: %w", i, err)
			}
			imageURLs = append(imageURLs, imageURL)
		}
	}

	rec := models.TrainingRecord{
		ID:              recordID,
		CategoryName:    req.CategoryName,
		TrainingContent: req.TrainingContent,
		Weight:          req.Weight,
		IsJointTraining: req.IsJointTraining,
		ImageURLs:       imageURLs,
		TrainedAt:       trainedAt,
		CreatedAt:       requestTime,
	}

	// トレーニングレコードを作成
	if err := s.repo.Create(ctx, userID, rec); err != nil {
		return models.TrainingRecord{}, err
	}
	// マイルストーンチェック・更新
	// if err := s.updateUserMilestones(ctx, userID, rec); err != nil {
	// 	return models.TrainingRecord{}, err
	// }

	// スコアを計算
	// TODO: マイルストーン考慮
	isRecordBroken := true
	previousRecordPeriod := time.Now().AddDate(0, 0, -1)
	currentRecordPeriod := rec.TrainedAt

	score := utils.CalculateGiraScore(rec.IsJointTraining, isRecordBroken, rec.IsJointTraining, rec.Weight, previousRecordPeriod, currentRecordPeriod)

	// 同じカテゴリの既存スコアを取得
	categoryName := models.CategoryName(rec.CategoryName)
	existingScores, err := s.scoreRepo.GetByUserAndCategory(ctx, userID, categoryName)
	if err != nil {
		return models.TrainingRecord{}, err
	}

	// 累積スコアを計算
	totalScore := score
	for _, existingScore := range existingScores {
		totalScore += existingScore.Value
	}

	// 新しいスコアを作成
	newScore := models.Score{
		ID:           id.NewUlid(requestTime),
		UserID:       userID,
		CategoryName: categoryName,
		Value:        totalScore,
		Details: models.ScoreDetails{
			IsTrainingDone:       rec.IsJointTraining,
			IsRecordBroken:       isRecordBroken,
			IsGroupTraining:      rec.IsJointTraining,
			M:                    rec.Weight,
			PreviousRecordPeriod: previousRecordPeriod.Sub(currentRecordPeriod).Hours() / 24,
			CurrentRecordPeriod:  currentRecordPeriod.Sub(previousRecordPeriod).Hours() / 24,
		},
		CreatedAt: requestTime,
		UpdatedAt: requestTime,
	}
	// スコアを保存
	if err := s.scoreRepo.Create(ctx, userID, newScore); err != nil {
		return models.TrainingRecord{}, err
	}
	// 最新のスコアを更新
	if err := s.latestScoreRepo.Set(ctx, userID, totalScore); err != nil {
		return models.TrainingRecord{}, err
	}
	return rec, nil
}

// func (s *trainingRecordService) updateUserMilestones(ctx context.Context, userID string, rec models.TrainingRecord) error {
// 	// 同じカテゴリのマイルストーンマスターを取得
// 	categoryName := models.CategoryName(rec.CategoryName)
// 	milestoneMasters, err := s.milestoneRepo.GetByCategory(ctx, categoryName)
// 	if err != nil {
// 		return err
// 	}

// 	// 現在のトレーニング重量以下で最大のweightを持つマイルストーンを見つける
// 	var maxAchievedMilestone *models.MilestoneMaster
// 	for _, milestone := range milestoneMasters {
// 		if milestone.Weight <= rec.Weight {
// 			if maxAchievedMilestone == nil || milestone.Weight > maxAchievedMilestone.Weight {
// 				maxAchievedMilestone = &milestone
// 			}
// 		}
// 	}

// 	// 達成したマイルストーンがない場合は何もしない
// 	if maxAchievedMilestone == nil {
// 		return nil
// 	}

// 	// 現在のユーザーマイルストーンを取得
// 	existingUserMilestones, err := s.userMilestoneRepo.GetByUserID(ctx, userID)
// 	if err != nil {
// 		return err
// 	}

// 	// 同じカテゴリの既存のマイルストーンを検索
// 	var existingMilestone *models.UserMilestone
// 	for _, um := range existingUserMilestones {
// 		if um.CategoryName == categoryName {
// 			existingMilestone = &um
// 			break
// 		}
// 	}

// 	// 新しいユーザーマイルストーンを作成/更新
// 	userMilestone := models.UserMilestone{
// 		ID:           maxAchievedMilestone.ID,
// 		CategoryName: maxAchievedMilestone.CategoryName,
// 		Title:        maxAchievedMilestone.Title,
// 		Description:  maxAchievedMilestone.Description,
// 		Condition:    maxAchievedMilestone.Condition,
// 		Weight:       maxAchievedMilestone.Weight,
// 	}

// 	// 既存のマイルストーンがない、または新しいマイルストーンの方が重い場合のみ更新
// 	if existingMilestone == nil || maxAchievedMilestone.Weight > existingMilestone.Weight {
// 		if existingMilestone == nil {
// 			return s.userMilestoneRepo.Create(ctx, userID, userMilestone)
// 		} else {
// 			return s.userMilestoneRepo.Update(ctx, userID, userMilestone)
// 		}
// 	}

// 	return nil
// }
