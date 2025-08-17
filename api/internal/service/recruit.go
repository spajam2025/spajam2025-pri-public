package service

import (
	"context"
	"time"

	"github.com/spajam2025/spajam2025-pri/internal/models"
	"github.com/spajam2025/spajam2025-pri/internal/repository"
)

type RecruitService interface {
	Create(ctx context.Context, in models.Recruit) (models.Recruit, error)
	List(ctx context.Context, limit int) ([]models.Recruit, error)
	Search(ctx context.Context, keyword string, lat, long *float64, radius *float64, startDate, endDate *time.Time, limit int) ([]models.Recruit, error)
}

type recruitService struct {
	repo repository.RecruitRepository
}

func NewRecruitService(repo repository.RecruitRepository) RecruitService {
	return &recruitService{repo: repo}
}

func (s *recruitService) Create(ctx context.Context, in models.Recruit) (models.Recruit, error) {
	return s.repo.Create(ctx, in)
}

func (s *recruitService) List(ctx context.Context, limit int) ([]models.Recruit, error) {
	return s.repo.List(ctx, limit)
}

func (s *recruitService) Search(ctx context.Context, keyword string, lat, long *float64, radius *float64, startDate, endDate *time.Time, limit int) ([]models.Recruit, error) {
	return s.repo.Search(ctx, keyword, lat, long, radius, startDate, endDate, limit)
}
