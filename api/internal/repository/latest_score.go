package repository

import (
	"context"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
)

type LatestScoreRepository interface {
	Get(ctx context.Context, userID string) (*models.LatestScore, error)
	Set(ctx context.Context, userID string, giraScore int) error
	Update(ctx context.Context, userID string, giraScore int) error
	Delete(ctx context.Context, userID string) error
}

type latestScoreRepository struct {
	fs *firestore.Client
}

func NewLatestScoreRepository(fs *firestore.Client) LatestScoreRepository {
	return &latestScoreRepository{fs: fs}
}

func (r *latestScoreRepository) Get(ctx context.Context, userID string) (*models.LatestScore, error) {
	doc := r.fs.Collection("latest_scores").Doc(userID)

	snapshot, err := doc.Get(ctx)
	if err != nil {
		return nil, err
	}

	var latestScore models.LatestScore
	if err := snapshot.DataTo(&latestScore); err != nil {
		return nil, err
	}

	return &latestScore, nil
}

func (r *latestScoreRepository) Set(ctx context.Context, userID string, giraScore int) error {
	doc := r.fs.Collection("latest_scores").Doc(userID)

	_, err := doc.Set(ctx, map[string]any{
		"gira_score": giraScore,
		"user_id":    userID,
	})
	return err
}

func (r *latestScoreRepository) Update(ctx context.Context, userID string, giraScore int) error {
	doc := r.fs.Collection("latest_scores").Doc(userID)

	_, err := doc.Set(ctx, map[string]any{
		"gira_score": giraScore,
		"user_id":    userID,
	}, firestore.MergeAll)
	return err
}

func (r *latestScoreRepository) Delete(ctx context.Context, userID string) error {
	doc := r.fs.Collection("latest_scores").Doc(userID)

	_, err := doc.Delete(ctx)
	return err
}
