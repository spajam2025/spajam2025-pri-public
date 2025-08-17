package handler

import (
	"net/http"
	"time"

	"github.com/labstack/echo/v4"
	"github.com/spajam2025/spajam2025-pri/internal/service"
)

type SampleHandler struct {
	sampleService *service.SampleService
}

func NewSampleHandler(sampleService *service.SampleService) *SampleHandler {
	return &SampleHandler{
		sampleService: sampleService,
	}
}

func (h *SampleHandler) CreateSample(c echo.Context) error {
	userID, ok := c.Get("userID").(string)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "userID not	found")
	}

	requestTime, ok := c.Get("requestTime").(time.Time)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "requestTime not found")
	}

	err := h.sampleService.CreateSample(c.Request().Context(), userID, requestTime)
	if err != nil {
		return echo.NewHTTPError(http.StatusInternalServerError, err.Error())
	}

	return c.JSON(201, "success")
}
