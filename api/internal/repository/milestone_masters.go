package repository

import (
	"context"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
)

type MilestoneMastersRepository interface {
	GetAll(ctx context.Context) ([]models.MilestoneMaster, error)
	GetByCategory(ctx context.Context, categoryName models.CategoryName) ([]models.MilestoneMaster, error)
	GetByCategoryAndID(ctx context.Context, categoryName models.CategoryName, milestoneID string) (*models.MilestoneMaster, error)
	Create(ctx context.Context, milestone models.MilestoneMaster) error
	Update(ctx context.Context, milestone models.MilestoneMaster) error
	Delete(ctx context.Context, categoryName models.CategoryName, milestoneID string) error
}

type milestoneMastersRepository struct{ fs *firestore.Client }

func NewMilestoneMastersRepository(fs *firestore.Client) MilestoneMastersRepository {
	return &milestoneMastersRepository{fs: fs}
}

func (r *milestoneMastersRepository) GetAll(ctx context.Context) ([]models.MilestoneMaster, error) {
	// Get all categories
	categoryDocs, err := r.fs.Collection("milestone_masters").Documents(ctx).GetAll()
	if err != nil {
		return nil, err
	}

	var milestones []models.MilestoneMaster
	for _, categoryDoc := range categoryDocs {
		// Get milestones for each category
		milestoneDocs, err := categoryDoc.Ref.Collection("milestones").Documents(ctx).GetAll()
		if err != nil {
			return nil, err
		}

		for _, milestoneDoc := range milestoneDocs {
			var milestone models.MilestoneMaster
			if err := milestoneDoc.DataTo(&milestone); err != nil {
				return nil, err
			}
			milestones = append(milestones, milestone)
		}
	}

	return milestones, nil
}

func (r *milestoneMastersRepository) GetByCategory(ctx context.Context, categoryName models.CategoryName) ([]models.MilestoneMaster, error) {
	docs, err := r.fs.Collection("milestone_masters").Doc(string(categoryName)).
		Collection("milestones").Documents(ctx).GetAll()
	if err != nil {
		return nil, err
	}

	milestones := make([]models.MilestoneMaster, 0, len(docs))
	for _, doc := range docs {
		var milestone models.MilestoneMaster
		if err := doc.DataTo(&milestone); err != nil {
			return nil, err
		}
		milestones = append(milestones, milestone)
	}

	return milestones, nil
}

func (r *milestoneMastersRepository) GetByCategoryAndID(ctx context.Context, categoryName models.CategoryName, milestoneID string) (*models.MilestoneMaster, error) {
	doc, err := r.fs.Collection("milestone_masters").Doc(string(categoryName)).
		Collection("milestones").Doc(milestoneID).Get(ctx)
	if err != nil {
		return nil, err
	}

	var milestone models.MilestoneMaster
	if err := doc.DataTo(&milestone); err != nil {
		return nil, err
	}

	return &milestone, nil
}

func (r *milestoneMastersRepository) Create(ctx context.Context, milestone models.MilestoneMaster) error {
	doc := r.fs.Collection("milestone_masters").Doc(string(milestone.CategoryName)).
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

func (r *milestoneMastersRepository) Update(ctx context.Context, milestone models.MilestoneMaster) error {
	doc := r.fs.Collection("milestone_masters").Doc(string(milestone.CategoryName)).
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

func (r *milestoneMastersRepository) Delete(ctx context.Context, categoryName models.CategoryName, milestoneID string) error {
	doc := r.fs.Collection("milestone_masters").Doc(string(categoryName)).
		Collection("milestones").Doc(milestoneID)
	_, err := doc.Delete(ctx)
	return err
}
