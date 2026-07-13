# Configuration

このプロジェクトでは、PowerShell スクリプト本体に環境固有値をできるだけ持たせず、`config/` 配下の JSON を読み込んで動くようにしています。  
そのため、挙動を変えたいときは「コードを触る前に設定ファイルを見る」のが基本です。

## このページでわかること

- どの設定ファイルが何を担当しているか
- どの変更をどの JSON で行うべきか

## 設定ファイルの全体像

![configuration map](../assets/diagrams/configuration-map.svg)

この図の見方:

- 左から右へ、既定値、profile、model、provider 設定が並びます
- 最終的に PowerShell モジュールがそれらを読み、環境変数へ反映します

## defaults.json

役割:

- 引数なしコマンドや汎用 `.bat` が使う provider、profile、model alias を決める

影響:

- 引数なしの `Start-Claude`
- 引数なしの `Start-VSCode`
- 引数なしの `Set-Environment`

現状の例:

- provider: `bedrock`
- profile: `prod2-BA`
- model: `sonnet5`

## providers/*.json

役割:

- provider ごとの表示名
- 固定で入れたい環境変数

今の実装例:

- `bedrock.json`
- `openai.json`

## profiles/aws.json

役割:

- PowerShell 内で使う alias と、実際の AWS CLI profile 名の対応付け
- region の管理
- 認証方式ごとの差分管理

意味:

- alias を変えたいときはここを見る
- 実 profile 名が変わったときもここを直す
- API キー方式の環境では CSV の配置先もここで管理する

## models/*.json

役割:

- provider ごとの model alias と model ID の対応付け

意味:

- `sonnet5` のような短い名前で扱いながら、実際には長い model ID を利用できる
- 既定値にしている model と、明示的に切り替える model を同じ粒度で扱える
- 必要なら CLI 用の `model` と VS Code 用の `claudeCodeModel` を分けて持てる

現状の Bedrock models:

- `sonnet5`: 現在の既定 model。明示指定でも引数なしでも使える
- `sonnet46`: 既存運用との互換確認向け
- `haiku45`: 軽量な試行や高速応答向け

## provider ごとの考え方

今は Bedrock を実装済みで、他 provider は拡張スロットとして先に分離しています。

### Bedrock

役割:

- AWS CLI profile と Bedrock model ID を使って Claude Code の実行環境を整える

主な環境変数:

- `AWS_PROFILE`
- `AWS_REGION`
- `AWS_BEARER_TOKEN_BEDROCK`
- `CLAUDE_CODE_USE_BEDROCK=1`
- `ANTHROPIC_MODEL`

運用メモ:

- `Login-AWS` で事前に認証状態を確認する
- `Start-Claude` と `Start-VSCode` は Bedrock 用環境変数を自動反映する
- `Home-ADP-API` のような API キー環境では、`.state/` 配下の CSV から `AWS_BEARER_TOKEN_BEDROCK` を読み込む
- `Home-ADP-IAM` のような IAM アクセスキー環境では、`authMode: "direct"` として通常の `AWS_PROFILE` をそのまま使う
- VS Code 向け `claudeCodeModel` が別定義されていても、`authMode: "direct"` と `bedrock-api-key` では通常の `model` を優先する

### OpenAI

状態:

- 将来拡張用の予約領域

想定している違い:

- API キー認証
- Bedrock とは異なる model ID 管理
- provider 固有のサンプルと疎通テスト

## vscode-settings.json

役割:

- Claude Code for VS Code 向け設定のテンプレート

意味:

- `User/settings.json` へ必要なキーだけマージするための正本
- VS Code 設定をツールキット管理下へ寄せつつ、他のユーザー設定は保持できる

## 変更時の考え方

- 既定値を変えたい: `defaults.json`
- AWS profile 名が変わった: `profiles/aws.json`
- 利用モデルを増やしたい: `models/<provider>.json`
- provider 固有の環境変数を増やしたい: `providers/<provider>.json`
- Claude Code for VS Code に渡す値を変えたい: `vscode-settings.json`

## FAQ

### Claude 専用ですか

いいえ。生成 AI 開発環境をまとめて扱うための共通基盤です。

### provider 追加時はどこを触りますか

`config/providers/`、`config/models/`、必要なら `powershell/private/providers/` を追加します。

### 既定値はどこで変えますか

`Set-Default` か `config/defaults.json` を使います。

現在の既定値は `prod2-BA` / `sonnet5` ですが、ドキュメント上の例では必要に応じて明示指定も併記します。

### VS Code の `settings.json` は直接編集しますか

Claude Code 関連のキーは、基本的に `config/vscode-settings.json` と `Update-VSCodeSettings` で管理します。  
User Settings 全体を直接上書きしないため、他の VS Code 設定はそのまま残ります。

## 次に読むページ

- 実際のコマンドを見る: [commands.md](commands.md)
- VS Code 設定反映を見る: [vscode.md](vscode.md)
- 仕組みを知る: [architecture.md](architecture.md)
