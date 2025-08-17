package repository

import (
	"context"
	"math"
	"strings"
	"time"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
	"google.golang.org/api/iterator"
)

type RecruitRepository interface {
	Create(ctx context.Context, in models.Recruit) (models.Recruit, error)
	List(ctx context.Context, limit int) ([]models.Recruit, error)
	Search(ctx context.Context, keyword string, lat, long *float64, radius *float64, startDate, endDate *time.Time, limit int) ([]models.Recruit, error)
}

type recruitRepository struct {
	fs *firestore.Client
}

func NewRecruitRepository(fs *firestore.Client) RecruitRepository {
	return &recruitRepository{fs: fs}
}

func (r *recruitRepository) Create(ctx context.Context, in models.Recruit) (models.Recruit, error) {
	_, _, err := r.fs.Collection("joint_training_recruits").Add(ctx, map[string]any{
		"id":          in.ID,
		"title":       in.Title,
		"description": in.Description,
		"dates":       in.Dates,
		"lat":         in.Lat,
		"long":        in.Long,
		"user_id":     in.UserID,
		"created_at":  in.CreatedAt,
	})
	if err != nil {
		return in, err
	}
	return in, nil
}

func (r *recruitRepository) List(ctx context.Context, limit int) ([]models.Recruit, error) {
	query := r.fs.Collection("joint_training_recruits").OrderBy("created_at", firestore.Desc).Limit(limit)
	iter := query.Documents(ctx)
	defer iter.Stop()

	var recruits []models.Recruit
	for {
		doc, err := iter.Next()
		if err == iterator.Done {
			break
		}
		if err != nil {
			return nil, err
		}

		var recruit models.Recruit
		if err := doc.DataTo(&recruit); err != nil {
			continue
		}
		recruits = append(recruits, recruit)
	}

	return recruits, nil
}

func (r *recruitRepository) Search(ctx context.Context, keyword string, lat, long *float64, radius *float64, startDate, endDate *time.Time, limit int) ([]models.Recruit, error) {
	query := r.fs.Collection("joint_training_recruits").OrderBy("created_at", firestore.Desc)

	// 日付フィルタリング
	if startDate != nil {
		query = query.Where("created_at", ">=", *startDate)
	}
	if endDate != nil {
		query = query.Where("created_at", "<=", *endDate)
	}

	query = query.Limit(limit)
	iter := query.Documents(ctx)
	defer iter.Stop()

	var recruits []models.Recruit
	for {
		doc, err := iter.Next()
		if err == iterator.Done {
			break
		}
		if err != nil {
			return nil, err
		}

		var recruit models.Recruit
		if err := doc.DataTo(&recruit); err != nil {
			continue
		}

		// キーワード検索（タイトルと説明でのマッチ）
		if keyword != "" {
			lowerKeyword := strings.ToLower(keyword)
			if !strings.Contains(strings.ToLower(recruit.Title), lowerKeyword) &&
				!strings.Contains(strings.ToLower(recruit.Description), lowerKeyword) {
				continue
			}
		}

		// 位置による検索（Haversine距離で計算）
		if lat != nil && long != nil && radius != nil {
			distance := haversineDistance(*lat, *long, recruit.Lat, recruit.Long)
			if distance > *radius {
				continue
			}
		}

		recruits = append(recruits, recruit)
	}

	return recruits, nil
}

// haversineDistance calculates the distance between two geographic points in kilometers
func haversineDistance(lat1, lon1, lat2, lon2 float64) float64 {
	const earthRadius = 6371 // Earth's radius in kilometers

	dLat := toRadians(lat2 - lat1)
	dLon := toRadians(lon2 - lon1)

	a := math.Sin(dLat/2)*math.Sin(dLat/2) +
		math.Cos(toRadians(lat1))*math.Cos(toRadians(lat2))*
			math.Sin(dLon/2)*math.Sin(dLon/2)

	c := 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))
	return earthRadius * c
}

func toRadians(degrees float64) float64 {
	return degrees * math.Pi / 180
}
