# ai-dev-toolkit

Windows で Claude Code、Amazon Bedrock、AWS CLI、VS Code をつなぎ、AI 開発を始めるまでの手順をそろえるための設定駆動型ツールキットです。

このプロジェクトが目指しているのは、単に Claude を起動することではありません。  
「どの AWS profile を使うか」「どのモデルで作業するか」「VS Code と Claude Code にどの環境変数を渡すか」を毎回手で調整しなくても、同じ手順で迷わず開発を始められる状態を作ることです。

![ai-dev-toolkit overview](assets/images/toolkit-overview.svg)

## この README でわかること

- このツールで何を達成したいのか
- どの入口から始めればよいか
- どのドキュメントに何を任せているか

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

## 入口ガイド

最初に読むページを、目的ごとに分けています。

- 5分で最短起動したい: [docs/quickstart.md](docs/quickstart.md)
- 初回導入を手順どおり確実に進めたい: [docs/getting-started.md](docs/getting-started.md)
- `.bat` だけで始めたい: [docs/batch-files.md](docs/batch-files.md)
- 設定値を変えたい: [docs/configuration.md](docs/configuration.md)
- VS Code 設定の流れを知りたい: [docs/vscode.md](docs/vscode.md)
- 使えるコマンドを見たい: [docs/commands.md](docs/commands.md)
- 問題が起きたときに切り分けたい: [docs/troubleshooting.md](docs/troubleshooting.md)

## 最初のおすすめ

初回は、まず [docs/quickstart.md](docs/quickstart.md) から始めるのがおすすめです。  
途中で意味や確認ポイントも知りたくなったら、詳細版の [docs/getting-started.md](docs/getting-started.md) を見てください。

補足:

- このリポジトリの現在の既定値は `prod2-BA` と `sonnet5` です
- ただし、どの profile と model を使うかは手順やショートカット名でできるだけ明示しています
- 引数なしコマンドや汎用 `.bat` は `config/defaults.json` の値を使います

## まず何が起きるのか

`Install.ps1` を実行すると、次の準備をまとめて行います。

1. PowerShell モジュール `AiDevToolkit` を使えるようにする
2. 既定の環境変数をユーザー環境へ登録する
3. VS Code User Settings へ Claude Code 用設定をマージする
4. 新しい PowerShell セッションからコマンドをそのまま使えるようにする

`prod2-BA` と `man17` は踏み台前提の特殊環境なので、下流ツールへ元の AWS profile をそのまま渡しません。  
先に `Login-AWS` で toolkit 管理の一時セッションへ変換し、その後 `Start-Claude` または `Start-VSCode` を実行します。

`Home-ADP-API` と `Home-ADP-IAM` は、どちらもローカル PC 上の個人検証環境ですが認証方式が異なります。

- `Home-ADP-API`: Bedrock API キー方式。API キー CSV を `.state/bedrock/Home-ADP-API/bedrock-long-term-api-key.csv` に置き、`Login-AWS Home-ADP-API` で検証してから起動します。
- `Home-ADP-IAM`: AWS IAM クレデンシャル直接方式。`~/.aws/config` と `~/.aws/credentials` の `home-adp-dev` profile（access key を直接設定、MFA/AssumeRole なし）を使い、`Login-AWS Home-ADP-IAM` で認証確認してから起動します。

## 既定値

- Provider: `bedrock`
- AWS profile: `prod2-BA` (`config/defaults.json` で変更可能)
- Region: `ap-northeast-1`
- Model alias: `sonnet5` (`config/defaults.json` で変更可能)
- Model ID: `global.anthropic.claude-sonnet-5`

## よく使うコマンド

```powershell
Get-Profiles
Get-Models
Get-Environment
Login-AWS prod2-BA
Login-AWS Home-ADP-API
Login-AWS Home-ADP-IAM
Start-Claude -Profile prod2-BA -Model sonnet5
Start-Claude -Profile Home-ADP-API -Model sonnet5
Start-Claude -Profile Home-ADP-IAM -Model sonnet5
Start-Claude -Profile man17 -Model sonnet46
Start-VSCode -Profile prod2-BA
Test-Bedrock
```

それぞれの使いどころは [docs/commands.md](docs/commands.md) に整理しています。

## ドキュメントの役割

- [docs/quickstart.md](docs/quickstart.md): 最短手順の正本
- [docs/getting-started.md](docs/getting-started.md): 初回導入の詳細ガイド
- [docs/batch-files.md](docs/batch-files.md): `.bat` 利用者向けの入口
- [docs/commands.md](docs/commands.md): 日常運用コマンドのリファレンス
- [docs/configuration.md](docs/configuration.md): どの設定をどの JSON で変えるか
- [docs/vscode.md](docs/vscode.md): VS Code User Settings への反映方法
- [docs/environments.md](docs/environments.md): 利用可能な profile の使い分け
- [docs/troubleshooting.md](docs/troubleshooting.md): 問題発生時の切り分け
- [docs/architecture.md](docs/architecture.md): 内部構造の理解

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
