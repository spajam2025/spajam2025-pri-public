package repository

import (
	"context"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
)

type TrainingRecordRepository interface {
	Create(ctx context.Context, userID string, rec models.TrainingRecord) error
}

type trainingRecordRepository struct{ fs *firestore.Client }

func NewTrainingRecordRepository(fs *firestore.Client) TrainingRecordRepository {
	return &trainingRecordRepository{fs: fs}
}

func (r *trainingRecordRepository) Create(ctx context.Context, userID string, rec models.TrainingRecord) error {
	doc := r.fs.Collection("user_training_records").Doc(userID).
		Collection("records").Doc(rec.ID)
	_, err := doc.Set(ctx, map[string]any{
		"id":                rec.ID,
		"category_name":     rec.CategoryName,
		"training_content":  rec.TrainingContent,
		"weight":            rec.Weight,
		"is_joint_training": rec.IsJointTraining,
		"image_urls":        rec.ImageURLs,
		"trained_at":        rec.TrainedAt,
		"created_at":        rec.CreatedAt,
	})
	return err
}
