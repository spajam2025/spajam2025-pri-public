# ギラトレ
<img src="./images/header.jpg">

## このリポジトリについて
Spajam2025第2回九州予選にてチーム「史上最強コミュニティ」が企画・開発したアプリケーション「ギラトレ」のソースコードを公開するリポジトリです。
ハッカソンの開発テーマは「ギラギラ」

## 資料

[当日発表スライド(GoogleSlide)](https://docs.google.com/presentation/d/1kntC_MPw_jW0ZrohiI6Q_bbox9jfePCJM90eYLqV6bU/edit?usp=sharing)

## 機能
### 機能概要
- 筋トレ記録機能
- ギラスコアリング機能
- ギラスコアランキング機能
- 合トレ募集掲示板機能

| ホーム画面(ヒートマップ) | ホーム画面(グラフ)       | ランキング画面           | 合トレ募集画面           |
| ------------------------ | ------------------------ | ------------------------ | ------------------------ |
| ![ss1](./images/ss1.PNG) | ![ss2](./images/ss2.PNG) | ![ss3](./images/ss3.PNG) | ![ss4](./images/ss4.PNG) |

### ギラスコア計算ロジック

<details><summary>latexソース</summary>

```latex
\[
\textbf{スコア}
= 10\cdot[\text{練習済}] \;+\; 20\cdot[\text{記録更新}] \;+\; 10\cdot[\text{グループ練習}]
\;+\; \operatorname{int}\!\left(\frac{300\times\text{重み}}{\text{日差}}\right)
\]

\[
\begin{aligned}
[\text{練習済}] &= \begin{cases}
1 & (\texttt{isTrainingDone}=\text{true})\\
0 & (\text{それ以外})
\end{cases},\\[6pt]
[\text{記録更新}] &= \begin{cases}
1 & (\texttt{isRecordBroken}=\text{true})\\
0 & (\text{それ以外})
\end{cases},\\[6pt]
[\text{グループ練習}] &= \begin{cases}
1 & (\texttt{isGroupTraining}=\text{true})\\
0 & (\text{それ以外})
\end{cases},\\[6pt]
\text{重み} &= w,\\[4pt]
\text{日差} &= \dfrac{\texttt{currentRecordPeriod}}{\texttt{previousRecordPeriod}}.
\end{aligned}
\]

```

</details>

<img src="./images/score_logic.png">

## 実行方法
### app
firebaseのプロジェクトをセットアップして、flutterのiOS向け設定を行なってください。
iOS実機またはシミュレータを接続した状態で以下の手順を行い、クライアントアプリを起動。
```
cd app
make run 
```

### api
`./api/.env`を作成してください。[`./api/.env.sample`](./api/.env.sample)にあるキーを設定してください。
以下の手順でバックエンドを起動。
```
cd api
make run_docker
```

