help: ## ヘルプを表示する
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

run_local: ## go run を行いAPIを起動する
	go run .

run_docker: ## docker-compose up を行いAPIを起動する
	docker-compose down && docker-compose build --no-cache && docker-compose up

lint: ## コードフォーマットと静的解析を行う。
	go fmt ./...
	go mod tidy
