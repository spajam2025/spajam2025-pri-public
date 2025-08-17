package models

import "time"

type Score struct {
	ID           string       `json:"id" firestore:"id"`
	UserID       string       `json:"user_id" firestore:"user_id"`
	CategoryName CategoryName `json:"category_name" firestore:"category_name"`
	Value        int          `json:"value" firestore:"value"`
	Details      ScoreDetails `json:"details" firestore:"details"`
	CreatedAt    time.Time    `json:"created_at" firestore:"created_at"`
	UpdatedAt    time.Time    `json:"updated_at" firestore:"updated_at"`
}

type ScoreDetails struct {
	IsTrainingDone       bool    `json:"is_training_done" firestore:"is_training_done"`
	IsRecordBroken       bool    `json:"is_record_broken" firestore:"is_record_broken"`
	IsGroupTraining      bool    `json:"is_group_training" firestore:"is_group_training"`
	M                    float64 `json:"m" firestore:"m"`
	PreviousRecordPeriod float64 `json:"previous_record_period" firestore:"previous_record_period"`
	CurrentRecordPeriod  float64 `json:"current_record_period" firestore:"current_record_period"`
}

type ScoreRequest struct {
	CategoryName         string  `json:"category_name"`
	IsTrainingDone       bool    `json:"is_training_done"`
	IsRecordBroken       bool    `json:"is_record_broken"`
	IsGroupTraining      bool    `json:"is_group_training"`
	M                    float64 `json:"m"`
	PreviousRecordPeriod float64 `json:"previous_record_period"`
	CurrentRecordPeriod  float64 `json:"current_record_period"`
}
