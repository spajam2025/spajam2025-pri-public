package repository

import (
	"context"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
)

type SampleRepository struct {
	firestoreClient *firestore.Client
}

func NewSampleRepository(firestoreClient *firestore.Client) *SampleRepository {
	return &SampleRepository{
		firestoreClient: firestoreClient,
	}
}

func (r *SampleRepository) Create(ctx context.Context, sample *models.Sample) error {
	_, err := r.firestoreClient.Collection("samples").Doc(sample.ID).Set(ctx, sample)
	return err
}
