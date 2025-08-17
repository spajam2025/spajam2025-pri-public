package utils

import "time"

func CalculateGiraScore(isTrainingDone bool, isRecordBroken bool, isGroupTraining bool, weight float64, previousRecordPeriod time.Time, currentRecordPeriod time.Time) int {
	score := 0

	if isTrainingDone {
		score += 10
	}
	if isRecordBroken {
		score += 20
	}
	if isGroupTraining {
		score += 10
	}

	if previousRecordPeriod.Before(currentRecordPeriod) {
		score += int(300 * weight * 1 / abs(currentRecordPeriod.Sub(previousRecordPeriod).Hours()/24))

	} else {
		score += int(300 * weight * 1 / abs(previousRecordPeriod.Sub(currentRecordPeriod).Hours()/24))
	}

	return score
}

func abs(value float64) float64 {
	if value < 0 {
		return -value
	}
	return value
}
