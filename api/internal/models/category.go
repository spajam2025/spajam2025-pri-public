package models

type CategoryName string

const (
	CategoryBenchPress    CategoryName = "benchPress"
	CategorySquat         CategoryName = "squat"
	CategoryDeadlift      CategoryName = "deadlift"
	CategoryOverheadPress CategoryName = "overheadPress"
	CategoryPullUp        CategoryName = "pullUp"
	CategoryPushUp        CategoryName = "pushUp"
	CategorySitUp         CategoryName = "sitUp"
	CategoryOther         CategoryName = "other"
)

func (c CategoryName) String() string {
	return string(c)
}
