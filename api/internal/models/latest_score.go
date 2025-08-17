package models

type LatestScore struct {
	GiraScore int    `firestore:"gira_score" json:"gira_score"`
	UserID    string `firestore:"user_id" json:"user_id"`
}
