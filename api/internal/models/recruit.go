package models

import "time"

type Recruit struct {
	ID          string      `json:"id" firestore:"id"`
	Title       string      `json:"title" firestore:"title"`
	Description string      `json:"description" firestore:"description"`
	Dates       []time.Time `json:"dates" firestore:"dates"`
	Lat         float64     `json:"lat" firestore:"lat"`
	Long        float64     `json:"long" firestore:"long"`
	UserID      string      `json:"user_id" firestore:"user_id"`
	CreatedAt   time.Time   `json:"created_at" firestore:"created_at"`
}
