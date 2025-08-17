# ARCHITECTURE.md
このドキュメントではFlutterアプリの実装方針を説明する。

# ライブラリ関係
- 状態管理
  - appState: riverpod
  - ephemeralState: hooks_riverpod, flutter_hooks
- 画面遷移
  - go_router
- アセット
  - flutter_gen
- 認証
  - firebase

# ディレクトリ構成
- lib/components/
  - アプリグローバルで使用されるUIコンポーネント。外部の状態と依存せずに使用できる必要がある。
- lib/notifiers/
  - アプリグローバルで使用されるriverpodのprovider, notifierを定義する。
    - 例えば認証情報やテーマモード、言語設定など。
- lib/repositories/*/
  - 外部APIとの接続を行う実装。
  - APIのトピックグループごとに１つの.dartファイルを作成する。
- lib/router.dart
  - GoRouterを使用したアプリケーションの画面管理
- lib/pages/*
  - アプリケーションの画面を構成する。
  - lib/pages/hogeには `hoge_page.dart`, `hoge_page_controller.dart`のファイルと`widgets/`ディレクトリを作成することが許可される。
    - `hoge_page.dart`にはHookConsumerWidgetのサブクラスとしてUIを実装する。
    - `hoge_page_controller.dart`にはriverpodを利用したcontrollerを実装する。コントローラに全てのビジネスロジックを集約する。
      - `hoge_page_controller.dart`には `HogePageState`と`HogePageNotifier`の二つのクラスを定義する必要がある。
      - riverpod generatorを使用してはならず全てを手動実装する必要がある。
    - `widgets/`のディレクトリにはその画面でのみ使用するUIコンポーネントを定義する。ここで定義されるコンポーネントは`hoge_page.dart`および`hoge_page_controller.dart`に依存することが許される。
