package service

import (
	"context"
	"time"

	"github.com/spajam2025/spajam2025-pri/internal/models"
	"github.com/spajam2025/spajam2025-pri/internal/repository"
	"github.com/spajam2025/spajam2025-pri/pkg/id"
)

type SampleService struct {
	sampleRepo *repository.SampleRepository
}

func NewSampleService(sampleRepo *repository.SampleRepository) *SampleService {
	return &SampleService{
		sampleRepo: sampleRepo,
	}
}

func (s *SampleService) CreateSample(ctx context.Context, userID string, requestTime time.Time) error {
	sample := &models.Sample{
		ID:        id.NewUlid(requestTime),
		UserID:    userID,
		Message:   "Health check accessed",
		CreatedAt: requestTime,
		UpdatedAt: requestTime,
	}

	if err := s.sampleRepo.Create(ctx, sample); err != nil {
		return err
	}

	return nil
}
