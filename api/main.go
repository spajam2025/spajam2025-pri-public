package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"os"

	"cloud.google.com/go/firestore"
	firebase "firebase.google.com/go/v4"
	"firebase.google.com/go/v4/auth"
	"github.com/joho/godotenv"
	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
	"github.com/spajam2025/spajam2025-pri/internal/handler"
	customMiddleware "github.com/spajam2025/spajam2025-pri/internal/middleware"
	"github.com/spajam2025/spajam2025-pri/internal/repository"
	"github.com/spajam2025/spajam2025-pri/internal/service"
	"github.com/spajam2025/spajam2025-pri/internal/storage"
	"github.com/spajam2025/spajam2025-pri/routes"
	"google.golang.org/api/option"
)

func main() {
	ctx := context.Background()

	// .envファイル読み込み
	if err := godotenv.Load(); err != nil {
		log.Println("No .env file found")
	}

	// Firebase初期化
	authClient, firestoreClient, err := initializeFirebase(ctx)
	if err != nil {
		log.Fatalf("Failed to initialize Firebase: %v", err)
	}
	defer firestoreClient.Close()

	// S3 Storage
	s3Storage, err := storage.NewS3Storage()
	if err != nil {
		log.Fatalf("Failed to initialize S3 storage: %v", err)
	}

	// Repository初期化
	sampleRepo := repository.NewSampleRepository(firestoreClient)

	// Service初期化
	sampleService := service.NewSampleService(sampleRepo)

	// Handler初期化
	sampleHandler := handler.NewSampleHandler(sampleService)

	// echo
	e := echo.New()

	e.Use(middleware.Logger())
	e.Use(middleware.Recover())

	e.GET("/", func(c echo.Context) error {
		return c.String(http.StatusOK, "Hello World")
	})

	trainingRepo := repository.NewTrainingRecordRepository(firestoreClient)
	milestoneMasterRepo := repository.NewMilestoneMastersRepository(firestoreClient)
	userMilestoneRepo := repository.NewUserMilestonesRepository(firestoreClient)
	scoreRepo := repository.NewScoreRepository(firestoreClient)
	latestScoreRepo := repository.NewLatestScoreRepository(firestoreClient)
	trainingService := service.NewTrainingRecordService(trainingRepo, milestoneMasterRepo, userMilestoneRepo, scoreRepo, latestScoreRepo, s3Storage)
	trainingHandler := handler.NewTrainingRecordHandler(trainingService)

	// Recruit初期化
	recruitRepo := repository.NewRecruitRepository(firestoreClient)
	recruitService := service.NewRecruitService(recruitRepo)
	recruitHandler := handler.NewRecruitHandler(recruitService)

	api := e.Group("/api")
	api.Use(customMiddleware.JWT(authClient))

	routes.RegisterMainRoutes(api, sampleHandler)

	// トレーニング記録
	routes.RegisterTrainingRecordRoutes(api, trainingHandler)

	// 募集機能
	routes.RegisterRecruitRoutes(api, recruitHandler)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	e.Logger.Fatal(e.Start(":" + port))
}

func initializeFirebase(ctx context.Context) (*auth.Client, *firestore.Client, error) {
	credentialsPath := os.Getenv("GOOGLE_APPLICATION_CREDENTIALS")
	if credentialsPath == "" {
		return nil, nil, fmt.Errorf("GOOGLE_APPLICATION_CREDENTIALS environment variable is required")
	}

	opt := option.WithCredentialsFile(credentialsPath)
	app, err := firebase.NewApp(ctx, nil, opt)
	if err != nil {
		return nil, nil, fmt.Errorf("failed to initialize Firebase app: %w", err)
	}

	// Auth Client
	authClient, err := app.Auth(ctx)
	if err != nil {
		return nil, nil, fmt.Errorf("failed to initialize Auth client: %w", err)
	}

	// Firestore Client
	firestoreClient, err := app.Firestore(ctx)
	if err != nil {
		return nil, nil, fmt.Errorf("failed to initialize Firestore client: %w", err)
	}

	return authClient, firestoreClient, nil
}
