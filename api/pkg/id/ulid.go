package id

import (
	"github.com/oklog/ulid/v2"
	"math/rand"
	"time"
)

func NewUlid(t time.Time) string {
	entropy := ulid.Monotonic(rand.New(rand.NewSource(t.UnixNano())), 0)
	return ulid.MustNew(ulid.Timestamp(t), entropy).String()
}
