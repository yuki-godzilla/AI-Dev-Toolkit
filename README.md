# ai-dev-toolkit

Windows で Claude Code、Amazon Bedrock、AWS CLI、VS Code を気持ちよくつなぐための、設定駆動型 AI 開発基盤です。

このプロジェクトが目指しているのは、単に Claude を起動することではありません。  
「どの AWS profile を使うか」「どのモデルで作業するか」「VS Code と Claude Code にどの環境変数を渡すか」を毎回手で整えなくても、迷わず同じ手順で開発を始められる状態を作ることです。

![ai-dev-toolkit overview](assets/images/toolkit-overview.svg)

## このツールでできること

- Bedrock 用の AWS profile とモデル設定をまとめて切り替える
- Claude Code 起動前の環境変数設定を自動化する
- VS Code を AI 開発向けの設定で起動する
- 設定値を JSON で管理し、将来 provider を増やしやすくする
- 運用手順をドキュメント化し、チームで同じ流れを再現しやすくする

## こんなときに役立ちます

- 「毎回 `AWS_PROFILE` や `ANTHROPIC_MODEL` を手で設定している」
- 「環境を切り替えるたびに、どの profile だったか思い出すのがつらい」
- 「Bedrock を使う人と、今後 OpenAI などを使う人で、同じ土台を持ちたい」
- 「セットアップ方法を README だけでなく運用ドキュメントとして残したい」

## まず何が起きるのか

`Install.ps1` を実行すると、次の準備をまとめて行います。

1. PowerShell モジュール `AiDevToolkit` を使えるようにする
2. 既定の環境変数をユーザー環境へ登録する
3. VS Code 用のサンプル設定を生成する
4. 新しい PowerShell セッションからコマンドをそのまま使えるようにする

そのあと `Login-AWS` で認証状態を確認し、`Start-Claude` または `Start-VSCode` を実行すれば、AI 開発を始めるところまで進めます。

## クイックスタート

```powershell
pwsh -File .\powershell\Install.ps1
Import-Module AiDevToolkit
Login-AWS prod2-BA
Start-Claude
```

VS Code から始めたい場合はこちらです。

```powershell
Start-VSCode
```

詳しい流れは [docs/getting-started.md](docs/getting-started.md) と [docs/quickstart.md](docs/quickstart.md) にまとめています。

## デフォルト設定

- Provider: `bedrock`
- AWS Profile: `prod2-BA`
- Region: `ap-northeast-1`
- Model alias: `sonnet5`
- Model ID: `global.anthropic.claude-sonnet-5`

## よく使うコマンド

```powershell
Get-Profiles
Get-Models
Get-Environment
Login-AWS prod2-BA
Start-Claude
Start-Claude -Profile man17 -Model sonnet46
Start-VSCode
Test-Bedrock
```

それぞれの使いどころは [docs/commands.md](docs/commands.md) に例付きで載せています。

## リポジトリの見方

- `config/`: provider、profile、model、既定値などの設定
- `powershell/`: モジュール本体、Install、Uninstall
- `docs/`: 初回セットアップ、日常運用、トラブルシュート
- `examples/`: サンプルコードとプロンプト例
- `tests/`: PowerShell と Python の最低限テスト
- `assets/`: 図や補助画像

## 設計の考え方

- PowerShell に環境固有値を直書きしない
- 設定はできるだけ `config/` の JSON で完結させる
- Bedrock を初期実装にしつつ、OpenAI などの追加余地を残す
- 個人の便利スクリプトではなく、チームで維持しやすい共通基盤にする

## 次に読むとわかりやすいページ

- [docs/getting-started.md](docs/getting-started.md): 初回セットアップ全体
- [docs/quickstart.md](docs/quickstart.md): 最短で使い始める手順
- [docs/architecture.md](docs/architecture.md): どうつながっているか
- [docs/configuration.md](docs/configuration.md): 設定ファイルの役割
- [docs/runbook.md](docs/runbook.md): 日常運用の流れ
