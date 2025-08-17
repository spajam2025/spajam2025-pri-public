package handler

import (
	"net/http"
	"strconv"
	"time"

	"github.com/labstack/echo/v4"
	"github.com/spajam2025/spajam2025-pri/internal/models"
	"github.com/spajam2025/spajam2025-pri/internal/service"
	"github.com/spajam2025/spajam2025-pri/pkg/id"
)

type RecruitHandler struct {
	svc service.RecruitService
}

func NewRecruitHandler(svc service.RecruitService) *RecruitHandler {
	return &RecruitHandler{svc: svc}
}

type createRecruitReq struct {
	Title       string   `json:"title"`
	Description string   `json:"description"`
	Dates       []string `json:"dates"`
	Lat         float64  `json:"lat"`
	Long        float64  `json:"long"`
}

func (h *RecruitHandler) CreateRecruit(c echo.Context) error {
	userID, ok := c.Get("userID").(string)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "userID not	found")
	}

	requestTime, ok := c.Get("requestTime").(time.Time)
	if !ok {
		return echo.NewHTTPError(http.StatusUnauthorized, "requestTime not found")
	}

	var req createRecruitReq
	if err := c.Bind(&req); err != nil {
		return echo.NewHTTPError(http.StatusBadRequest, "invalid json: "+err.Error())
	}
	if req.Title == "" || req.Description == "" || len(req.Dates) == 0 {
		return echo.NewHTTPError(http.StatusBadRequest, "missing required fields")
	}

	parsed := make([]time.Time, 0, len(req.Dates))
	for _, s := range req.Dates {
		t, err := time.Parse(time.RFC3339, s)
		if err != nil {
			return echo.NewHTTPError(http.StatusBadRequest, "invalid date format (RFC3339 required)")
		}
		parsed = append(parsed, t)
	}

	rec := models.Recruit{
		ID:          id.NewUlid(requestTime),
		Title:       req.Title,
		Description: req.Description,
		Dates:       parsed,
		Lat:         req.Lat,
		Long:        req.Long,
		UserID:      userID,
		CreatedAt:   requestTime,
	}

	out, err := h.svc.Create(c.Request().Context(), rec)
	if err != nil {
		return echo.NewHTTPError(http.StatusInternalServerError, err.Error())
	}
	return c.JSON(http.StatusCreated, out)
}

func (h *RecruitHandler) ListRecruits(c echo.Context) error {
	limitStr := c.QueryParam("limit")
	limit := 20 // default limit
	if limitStr != "" {
		if l, err := strconv.Atoi(limitStr); err == nil && l > 0 && l <= 100 {
			limit = l
		}
	}

	recruits, err := h.svc.List(c.Request().Context(), limit)
	if err != nil {
		return echo.NewHTTPError(http.StatusInternalServerError, err.Error())
	}

	return c.JSON(http.StatusOK, map[string]interface{}{
		"recruits": recruits,
		"total":    len(recruits),
	})
}

type searchRecruitReq struct {
	Keyword   string  `query:"keyword"`
	Lat       float64 `query:"lat"`
	Long      float64 `query:"long"`
	Radius    float64 `query:"radius"`
	StartDate string  `query:"start_date"`
	EndDate   string  `query:"end_date"`
	Limit     int     `query:"limit"`
}

func (h *RecruitHandler) SearchRecruits(c echo.Context) error {
	var req searchRecruitReq
	if err := c.Bind(&req); err != nil {
		return echo.NewHTTPError(http.StatusBadRequest, "invalid query parameters: "+err.Error())
	}

	// デフォルト値設定
	if req.Limit <= 0 || req.Limit > 100 {
		req.Limit = 20
	}

	// 位置情報の処理
	var lat, long, radius *float64
	if req.Lat != 0 && req.Long != 0 {
		lat = &req.Lat
		long = &req.Long
		if req.Radius > 0 {
			radius = &req.Radius
		} else {
			defaultRadius := 10.0 // 10km default
			radius = &defaultRadius
		}
	}

	// 日付の処理
	var startDate, endDate *time.Time
	if req.StartDate != "" {
		if sd, err := time.Parse("2006-01-02", req.StartDate); err == nil {
			startDate = &sd
		}
	}
	if req.EndDate != "" {
		if ed, err := time.Parse("2006-01-02", req.EndDate); err == nil {
			// 終了日は23:59:59まで含めるため、次の日の0:00から1秒引く
			endOfDay := ed.Add(24*time.Hour - time.Second)
			endDate = &endOfDay
		}
	}

	recruits, err := h.svc.Search(c.Request().Context(), req.Keyword, lat, long, radius, startDate, endDate, req.Limit)
	if err != nil {
		return echo.NewHTTPError(http.StatusInternalServerError, err.Error())
	}

	return c.JSON(http.StatusOK, map[string]interface{}{
		"recruits": recruits,
		"total":    len(recruits),
		"filters": map[string]interface{}{
			"keyword":    req.Keyword,
			"location":   lat != nil && long != nil,
			"radius_km":  radius,
			"start_date": req.StartDate,
			"end_date":   req.EndDate,
		},
	})
}
