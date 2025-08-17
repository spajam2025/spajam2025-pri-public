help: ## ヘルプを表示する
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

run: ## flutter run を行う
	if command -v fvm >/dev/null 2>&1; then \
		echo "[🐦] run: fvm"; \
		fvm flutter pub get; \
		fvm flutter run; \
	else \
		echo "[🐦] run: global"; \
		flutter pub get; \
		flutter run; \
	fi

gen: ## コード生成を行う
	if command -v fvm >/dev/null 2>&1; then \
		echo "[🐦] gen: fvm"; \
		fvm dart run build_runner build --delete-conflicting-outputs; \
	else \
		echo "[🐦] gen: global"; \
		dart run build_runner build --delete-conflicting-outputs; \
	fi

watch: ## コード生成を監視する
	if command -v fvm >/dev/null 2>&1; then \
		echo "[🐦] watch: fvm"; \
		fvm dart run build_runner watch --delete-conflicting-outputs; \
	else \
		echo "[🐦] watch: global"; \
		dart run build_runner watch --delete-conflicting-outputs; \
	fi

lint: ## コードフォーマットと静的解析を行う。
	if command -v fvm >/dev/null 2>&1; then \
		echo "[🐦] lint: fvm"; \
		fvm flutter analyze; \
		fvm dart format ./lib; \
	else \
		echo "[🐦] lint: global"; \
		flutter analyze; \
		dart format ./lib; \
	fi
