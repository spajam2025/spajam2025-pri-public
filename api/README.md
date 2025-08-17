# SPAJAM 2025 API サーバー

Firebase 認証と連携する Go 言語製の REST API サーバーです。

## 技術スタック

- Go 1.23.1
- Echo v4 (Web フレームワーク)
- Firebase Admin SDK
- Cloud Firestore
- Docker 対応

## セットアップ

1. 環境変数の設定
   api/.env

```
PORT=8080

# firebase
GOOGLE_APPLICATION_CREDENTIALS=<serviceAccountKey.jsonのパス>
```

2. Firebase 認証情報の配置
   `serviceAccountKey.json`をプロジェクトルートに配置してください

3. サーバーの起動

```bash
# ローカルで実行
make run_local

# Dockerで実行
make run_docker
```

## プロジェクト構造

```
├── internal/
│   ├── di/          # 依存性の注入
│   ├── handler/     # HTTPハンドラー
│   ├── middleware/  # JWT認証など
│   ├── models/      # データモデル
│   ├── repository/  # データアクセス層
│   └── service/     # ビジネスロジック
├── routes/          # ルーティング定義
└── pkg/            # 共通ユーティリティ
```

## 依存関係の更新

```
go mod tidy
```

## 静的解析

```
make lint
```
