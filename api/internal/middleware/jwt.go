package middleware

import (
	"errors"
	"strings"
	"time"

	"firebase.google.com/go/v4/auth"
	"github.com/labstack/echo/v4"
)

func JWT(client *auth.Client) echo.MiddlewareFunc {
	return func(next echo.HandlerFunc) echo.HandlerFunc {
		return func(c echo.Context) error {
			authHeader := c.Request().Header.Get("Authorization")
			if authHeader == "" {
				return errors.New("missing auth header")
			}

			idToken := strings.TrimPrefix(authHeader, "Bearer ")
			if idToken == authHeader {
				return errors.New("invalid auth format")
			}

			token, err := client.VerifyIDToken(c.Request().Context(), idToken)
			if err != nil {
				return errors.New("invalid token: " + err.Error())
			}
			c.Set("userID", token.UID)
			c.Set("requestTime", time.Now())
			return next(c)
		}
	}
}
