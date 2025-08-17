package handler

import (
	"net/http"
	"time"

	"github.com/labstack/echo/v4"
	"github.com/spajam2025/spajam2025-pri/internal/models"
	"github.com/spajam2025/spajam2025-pri/internal/service"
)

type TrainingRecordHandler struct{ svc service.TrainingRecordService }

func NewTrainingRecordHandler(svc service.TrainingRecordService) *TrainingRecordHandler {
	return &TrainingRecordHandler{svc: svc}
}

func (h *TrainingRecordHandler) Create(c echo.Context) error {
	userID, ok := c.Get("userID").(string)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "unauthorized: userID not found")
	}

	requestTime, ok := c.Get("requestTime").(time.Time)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "requestTime not found")
	}

	var b models.TrainingRecordRequest
	if err := c.Bind(&b); err != nil {
		return echo.NewHTTPError(http.StatusBadRequest, "invalid json: "+err.Error())
	}

	out, err := h.svc.Create(c.Request().Context(), userID, requestTime, b)
	if err != nil {
		return echo.NewHTTPError(http.StatusInternalServerError, err.Error())
	}
	return c.JSON(http.StatusCreated, out)
}
