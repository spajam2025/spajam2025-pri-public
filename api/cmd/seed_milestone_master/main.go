package main

import (
	"context"
	"fmt"
	"log"
	"time"

	"cloud.google.com/go/firestore"
	"github.com/spajam2025/spajam2025-pri/internal/models"
	"github.com/spajam2025/spajam2025-pri/pkg/id"
)

func main() {
	ctx := context.Background()

	client, err := firestore.NewClient(ctx, "spajam2025-pri")
	if err != nil {
		log.Fatalf("Failed to create firestore client: %v", err)
	}
	defer client.Close()

	milestones := getMilestoneMasterData()

	for _, milestone := range milestones {
		// 同じカテゴリーと重さの既存データをチェック
		query := client.Collection("milestone_masters").Doc(string(milestone.CategoryName)).
			Collection("milestone").Where("weight", "==", milestone.Weight).Limit(1)

		docs, err := query.Documents(ctx).GetAll()
		if err != nil {
			log.Printf("Failed to query existing milestones: %v", err)
			continue
		}

		// 既に同じ重さのマイルストーンが存在する場合はスキップ
		if len(docs) > 0 {
			fmt.Printf("Skipped: %dkg milestone already exists for %s\n", milestone.Weight, milestone.CategoryName)
			continue
		}

		// 新規作成
		doc := client.Collection("milestone_masters").Doc(string(milestone.CategoryName)).
			Collection("milestone").Doc(milestone.ID)
		_, err = doc.Set(ctx, milestone)
		if err != nil {
			log.Printf("Failed to create milestone %s: %v", milestone.ID, err)
			continue
		}
		fmt.Printf("Created milestone: %s - %s (%dkg)\n", milestone.ID, milestone.Title, milestone.Weight)
	}

	fmt.Println("Milestone master data seeding completed!")
}

func getMilestoneMasterData() []models.MilestoneMaster {
	now := time.Now()
	milestones := []models.MilestoneMaster{}

	// ベンチプレス
	milestones = append(milestones, generateMilestones(now, models.CategoryBenchPress, 0)...)
	// スクワット
	milestones = append(milestones, generateMilestones(now.Add(100*time.Millisecond), models.CategorySquat, 100)...)
	// デッドリフト
	milestones = append(milestones, generateMilestones(now.Add(200*time.Millisecond), models.CategoryDeadlift, 200)...)
	// オーバーヘッドプレス
	milestones = append(milestones, generateMilestones(now.Add(300*time.Millisecond), models.CategoryOverheadPress, 300)...)
	// プルアップ（自重なので回数ベース）
	milestones = append(milestones, generateBodyweightMilestones(now.Add(400*time.Millisecond), models.CategoryPullUp, 400)...)
	// プッシュアップ（自重なので回数ベース）
	milestones = append(milestones, generateBodyweightMilestones(now.Add(500*time.Millisecond), models.CategoryPushUp, 500)...)

	return milestones
}

func generateMilestones(baseTime time.Time, categoryName models.CategoryName, offset int) []models.MilestoneMaster {
	weights := []int{1, 3, 5, 8, 10, 12, 15, 18, 20, 25, 30, 35, 40, 45, 50}
	titles := []string{
		"ファーストステップ", "ビギナー", "軽量級", "アマチュア", "中量級",
		"ストロング", "パワーリフター", "アイアンアーム", "エリート", "マスター",
		"キング", "レジェンド", "ゴッド", "超人", "究極",
	}

	milestones := []models.MilestoneMaster{}

	for i, weight := range weights {
		var description string
		exerciseName := categoryName.String()
		switch weight {
		case 1:
			description = fmt.Sprintf("まずは%dkgから始めよう！", weight)
		case 50:
			description = fmt.Sprintf("%dkgの頂点！", weight)
		default:
			description = fmt.Sprintf("%dkgの%sに挑戦！", weight, exerciseName)
		}

		milestones = append(milestones, models.MilestoneMaster{
			ID:           id.NewUlid(baseTime.Add(time.Duration(i+offset) * time.Millisecond)),
			CategoryName: categoryName,
			Title:        titles[i],
			Description:  description,
			Condition:    fmt.Sprintf("%dkgの%sで1回達成", weight, exerciseName),
			Weight:       weight,
		})
	}

	return milestones
}

func generateBodyweightMilestones(baseTime time.Time, categoryName models.CategoryName, offset int) []models.MilestoneMaster {
	reps := []int{1, 3, 5, 8, 10, 15, 20, 25, 30, 40, 50, 60, 75, 85, 100}
	titles := []string{
		"ファーストステップ", "ビギナー", "軽量級", "アマチュア", "中量級",
		"ストロング", "パワーリフター", "アイアンアーム", "エリート", "マスター",
		"キング", "レジェンド", "ゴッド", "超人", "究極",
	}

	milestones := []models.MilestoneMaster{}
	exerciseName := categoryName.String()

	for i, rep := range reps {
		var description string
		switch rep {
		case 1:
			description = fmt.Sprintf("まずは%d回から始めよう！", rep)
		case 100:
			description = fmt.Sprintf("%d回の頂点！", rep)
		default:
			description = fmt.Sprintf("%d回の%sに挑戦！", rep, exerciseName)
		}

		milestones = append(milestones, models.MilestoneMaster{
			ID:           id.NewUlid(baseTime.Add(time.Duration(i+offset) * time.Millisecond)),
			CategoryName: categoryName,
			Title:        titles[i],
			Description:  description,
			Condition:    fmt.Sprintf("%sを%d回達成", exerciseName, rep),
			Weight:       rep,
		})
	}

	return milestones
}
