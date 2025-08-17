package repository

import (
	"context"
	"fmt"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
	"google.golang.org/api/iterator"
)

type ScoreRepository interface {
	Create(ctx context.Context, userID string, score models.Score) error
	GetByID(ctx context.Context, userID string, categoryName models.CategoryName, scoreID string) (*models.Score, error)
	Update(ctx context.Context, userID string, categoryName models.CategoryName, scoreID string, score models.Score) error
	GetByUserAndCategory(ctx context.Context, userID string, categoryName models.CategoryName) ([]*models.Score, error)
	GetByUser(ctx context.Context, userID string) ([]*models.Score, error)
}

type scoreRepository struct {
	fs *firestore.Client
}

func NewScoreRepository(fs *firestore.Client) ScoreRepository {
	return &scoreRepository{fs: fs}
}

func (r *scoreRepository) Create(ctx context.Context, userID string, score models.Score) error {
	categoryName := score.CategoryName.String()

	doc := r.fs.Collection("scores").Doc(userID).
		Collection("category_names").Doc(categoryName).
		Collection("scores").Doc(score.ID)

	_, err := doc.Set(ctx, map[string]any{
		"id":            score.ID,
		"user_id":       score.UserID,
		"category_name": score.CategoryName.String(),
		"value":         score.Value,
		"details":       score.Details,
		"created_at":    score.CreatedAt,
		"updated_at":    score.UpdatedAt,
	})
	return err
}

func (r *scoreRepository) GetByID(ctx context.Context, userID string, categoryName models.CategoryName, scoreID string) (*models.Score, error) {
	doc := r.fs.Collection("scores").Doc(userID).
		Collection("category_names").Doc(categoryName.String()).
		Collection("scores").Doc(scoreID)

	snapshot, err := doc.Get(ctx)
	if err != nil {
		return nil, err
	}

	var score models.Score
	if err := snapshot.DataTo(&score); err != nil {
		return nil, err
	}

	return &score, nil
}

func (r *scoreRepository) Update(ctx context.Context, userID string, categoryName models.CategoryName, scoreID string, score models.Score) error {
	doc := r.fs.Collection("scores").Doc(userID).
		Collection("category_names").Doc(categoryName.String()).
		Collection("scores").Doc(scoreID)

	_, err := doc.Set(ctx, map[string]any{
		"id":            score.ID,
		"user_id":       score.UserID,
		"category_name": score.CategoryName.String(),
		"value":         score.Value,
		"details":       score.Details,
		"created_at":    score.CreatedAt,
		"updated_at":    score.UpdatedAt,
	})
	return err
}

func (r *scoreRepository) Delete(ctx context.Context, userID string, categoryName models.CategoryName, scoreID string) error {
	doc := r.fs.Collection("scores").Doc(userID).
		Collection("category_names").Doc(categoryName.String()).
		Collection("scores").Doc(scoreID)

	_, err := doc.Delete(ctx)
	return err
}

func (r *scoreRepository) GetByUserAndCategory(ctx context.Context, userID string, categoryName models.CategoryName) ([]*models.Score, error) {
	collection := r.fs.Collection("scores").Doc(userID).
		Collection("category_names").Doc(categoryName.String()).
		Collection("scores")

	iter := collection.Documents(ctx)
	defer iter.Stop()

	var scores []*models.Score
	for {
		doc, err := iter.Next()
		if err == iterator.Done {
			break
		}
		if err != nil {
			return nil, fmt.Errorf("failed to iterate documents: %w", err)
		}

		var score models.Score
		if err := doc.DataTo(&score); err != nil {
			return nil, fmt.Errorf("failed to parse score data: %w", err)
		}

		scores = append(scores, &score)
	}

	return scores, nil
}

func (r *scoreRepository) GetByUser(ctx context.Context, userID string) ([]*models.Score, error) {
	categoryCollection := r.fs.Collection("scores").Doc(userID).Collection("category_names")

	categoryIter := categoryCollection.Documents(ctx)
	defer categoryIter.Stop()

	var allScores []*models.Score

	for {
		categoryDoc, err := categoryIter.Next()
		if err == iterator.Done {
			break
		}
		if err != nil {
			return nil, fmt.Errorf("failed to iterate category documents: %w", err)
		}

		scoreCollection := categoryDoc.Ref.Collection("scores")
		scoreIter := scoreCollection.Documents(ctx)

		for {
			scoreDoc, err := scoreIter.Next()
			if err == iterator.Done {
				break
			}
			if err != nil {
				scoreIter.Stop()
				return nil, fmt.Errorf("failed to iterate score documents: %w", err)
			}

			var score models.Score
			if err := scoreDoc.DataTo(&score); err != nil {
				scoreIter.Stop()
				return nil, fmt.Errorf("failed to parse score data: %w", err)
			}

			allScores = append(allScores, &score)
		}
		scoreIter.Stop()
	}

	return allScores, nil
}
