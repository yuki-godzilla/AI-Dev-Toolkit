# ai-dev-toolkit

Windows で Claude Code、Amazon Bedrock、AWS CLI、VS Code をつなぎ、AI 開発を始めるまでの手順をそろえるための設定駆動型ツールキットです。

このプロジェクトが目指しているのは、単に Claude を起動することではありません。  
「どの AWS profile を使うか」「どのモデルで作業するか」「VS Code と Claude Code にどの環境変数を渡すか」を毎回手で調整しなくても、同じ手順で迷わず開発を始められる状態を作ることです。

![ai-dev-toolkit overview](assets/images/toolkit-overview.svg)

## この README でわかること

- このツールで何を達成したいのか
- 最短で動かすための入口
- どのドキュメントから読めばよいか

## このツールでできること

- Bedrock 用の AWS profile とモデル設定をまとめて切り替える
- Claude Code 起動前の環境変数設定を自動化する
- VS Code を AI 開発向けの設定で起動する
- 設定値を JSON で管理し、将来 provider を増やしやすくする
- 運用手順をドキュメント化し、チームで同じ流れを再現しやすくする

## こんなときに役立ちます

- `AWS_PROFILE` や `ANTHROPIC_MODEL` を毎回手で設定している
- 環境を切り替えるたびに、どの profile を使うべきか迷う
- Bedrock を使う人と、将来 OpenAI などを使う人で共通の土台を持ちたい
- README だけでなく、運用ドキュメントとして残せる形にしたい

## 最初にやること

```powershell
pwsh -File .\powershell\Install.ps1
Import-Module AiDevToolkit
Get-Environment
Login-AWS prod2-BA
Start-Claude
```

成功確認の目安:

- `Import-Module AiDevToolkit` がエラーにならない
- `Get-Environment` に `prod2-BA` と `sonnet5` が表示される
- `Login-AWS prod2-BA` で AWS アカウント情報が返る

補足:

- `Import-Module` 時の unapproved verbs warning は失敗ではありません
- VS Code から始めたい場合は `Start-Claude` の代わりに `Start-VSCode` を使います

バッチファイルから始めたい場合:

```bat
bin\setup\install-toolkit.bat
bin\check\get-environment.bat
bin\auth\login-prod2-ba.bat
bin\launch\start-claude.bat
```

## まず何が起きるのか

`Install.ps1` を実行すると、次の準備をまとめて行います。

1. PowerShell モジュール `AiDevToolkit` を使えるようにする
2. 既定の環境変数をユーザー環境へ登録する
3. VS Code 用のサンプル設定を生成する
4. 新しい PowerShell セッションからコマンドをそのまま使えるようにする

そのあと `Login-AWS` で認証状態を確認し、`Start-Claude` または `Start-VSCode` を実行すれば、AI 開発を始めるところまで進めます。

## 既定値

- Provider: `bedrock`
- AWS profile: `prod2-BA`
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

それぞれの使いどころは [docs/commands.md](docs/commands.md) に整理しています。

## どこから読むか

初めて使う人向け:

- [docs/getting-started.md](docs/getting-started.md)
- [docs/quickstart.md](docs/quickstart.md)
- [docs/batch-files.md](docs/batch-files.md)

設定を変えたい人向け:

- [docs/configuration.md](docs/configuration.md)
- [docs/environments.md](docs/environments.md)
- [docs/commands.md](docs/commands.md)

仕組みを理解したい人向け:

- [docs/architecture.md](docs/architecture.md)
- [docs/providers.md](docs/providers.md)
- [docs/runbook.md](docs/runbook.md)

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
