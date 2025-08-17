package models

type MilestoneMaster struct {
	ID           string       `json:"id" firestore:"id"`
	CategoryName CategoryName `json:"category_name" firestore:"category_name"`
	Title        string       `json:"title" firestore:"title"`
	Description  string       `json:"description" firestore:"description"`
	Condition    string       `json:"condition" firestore:"condition"`
	Weight       int          `json:"weight" firestore:"weight"`
}

type UserMilestone struct {
	ID           string       `json:"id" firestore:"id"`
	CategoryName CategoryName `json:"category_name" firestore:"category_name"`
	Title        string       `json:"title" firestore:"title"`
	Description  string       `json:"description" firestore:"description"`
	Condition    string       `json:"condition" firestore:"condition"`
	Weight       int          `json:"weight" firestore:"weight"`
}
