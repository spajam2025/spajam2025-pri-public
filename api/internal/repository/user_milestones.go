package repository

import (
	"context"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
)

type UserMilestonesRepository interface {
	GetByUserID(ctx context.Context, userID string) ([]models.UserMilestone, error)
	GetByUserIDAndMilestoneID(ctx context.Context, userID string, milestoneID string) (*models.UserMilestone, error)
	Create(ctx context.Context, userID string, milestone models.UserMilestone) error
	Update(ctx context.Context, userID string, milestone models.UserMilestone) error
	Delete(ctx context.Context, userID string, milestoneID string) error
}

type userMilestonesRepository struct{ fs *firestore.Client }

func NewUserMilestonesRepository(fs *firestore.Client) UserMilestonesRepository {
	return &userMilestonesRepository{fs: fs}
}

func (r *userMilestonesRepository) GetByUserID(ctx context.Context, userID string) ([]models.UserMilestone, error) {
	docs, err := r.fs.Collection("user_milestones").Doc(userID).
		Collection("milestones").Documents(ctx).GetAll()
	if err != nil {
		return nil, err
	}

	milestones := make([]models.UserMilestone, 0, len(docs))
	for _, doc := range docs {
		var milestone models.UserMilestone
		if err := doc.DataTo(&milestone); err != nil {
			return nil, err
		}
		milestones = append(milestones, milestone)
	}

	return milestones, nil
}

func (r *userMilestonesRepository) GetByUserIDAndMilestoneID(ctx context.Context, userID string, milestoneID string) (*models.UserMilestone, error) {
	doc, err := r.fs.Collection("user_milestones").Doc(userID).
		Collection("milestones").Doc(milestoneID).Get(ctx)
	if err != nil {
		return nil, err
	}

	var milestone models.UserMilestone
	if err := doc.DataTo(&milestone); err != nil {
		return nil, err
	}

	return &milestone, nil
}

func (r *userMilestonesRepository) Create(ctx context.Context, userID string, milestone models.UserMilestone) error {
	doc := r.fs.Collection("user_milestones").Doc(userID).
		Collection("milestones").Doc(milestone.ID)
	_, err := doc.Set(ctx, map[string]any{
		"id":            milestone.ID,
		"category_name": milestone.CategoryName,
		"title":         milestone.Title,
		"description":   milestone.Description,
		"condition":     milestone.Condition,
		"weight":        milestone.Weight,
	})
	return err
}

func (r *userMilestonesRepository) Update(ctx context.Context, userID string, milestone models.UserMilestone) error {
	doc := r.fs.Collection("user_milestones").Doc(userID).
		Collection("milestones").Doc(milestone.ID)
	_, err := doc.Set(ctx, map[string]any{
		"id":            milestone.ID,
		"category_name": milestone.CategoryName,
		"title":         milestone.Title,
		"description":   milestone.Description,
		"condition":     milestone.Condition,
		"weight":        milestone.Weight,
	})
	return err
}

func (r *userMilestonesRepository) Delete(ctx context.Context, userID string, milestoneID string) error {
	doc := r.fs.Collection("user_milestones").Doc(userID).
		Collection("milestones").Doc(milestoneID)
	_, err := doc.Delete(ctx)
	return err
}
