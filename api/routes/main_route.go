package routes

import (
	"github.com/labstack/echo/v4"
	"github.com/spajam2025/spajam2025-pri/internal/handler"
)

func RegisterMainRoutes(api *echo.Group, sampleHandler *handler.SampleHandler) {
	api.POST("/health", sampleHandler.CreateSample)
}

func RegisterTrainingRecordRoutes(api *echo.Group, trainingHandler *handler.TrainingRecordHandler) {
	api.POST("/records", trainingHandler.Create)
}

func RegisterRecruitRoutes(api *echo.Group, recruitHandler *handler.RecruitHandler) {
	api.POST("/recruit", recruitHandler.CreateRecruit)
	api.GET("/recruits", recruitHandler.ListRecruits)
	api.GET("/recruits/search", recruitHandler.SearchRecruits)
}
