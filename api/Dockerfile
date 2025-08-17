FROM golang:1.23

WORKDIR /go/src/github.com/go-api

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN go build -v -o /usr/local/bin/app .

CMD ["app"]
