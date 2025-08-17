package models

import "time"

type TrainingRecord struct {
	ID              string    `json:"id"`
	CategoryName    string    `json:"category_name"`
	TrainingContent string    `json:"training_content"`
	Weight          float64   `json:"weight"`
	IsJointTraining bool      `json:"is_joint_training"`
	ImageURLs       []string  `json:"image_urls"`
	TrainedAt       time.Time `json:"trained_at"`
	CreatedAt       time.Time `json:"created_at"`
}

type TrainingRecordRequest struct {
	CategoryName    string   `json:"category_name"`
	TrainingContent string   `json:"training_content"`
	Weight          float64  `json:"weight"`
	IsJointTraining bool     `json:"is_joint_training"`
	ImagesBase64    []string `json:"images_base64"`
	TrainedAt       string   `json:"trained_at"`
}
