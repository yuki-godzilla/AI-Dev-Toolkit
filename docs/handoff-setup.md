# Claude Code 環境の引き継ぎ手順

このツールキットは、Claude Code を Amazon Bedrock 経由で起動するための共通基盤です。
AWSアカウント、AWS profile、リージョン、認証方式は利用者ごとに異なるため、配布時に個人の認証情報や `.state/` は含めません。

## 1. 配布するファイル

リポジトリ全体を配布します。特に次のファイル・フォルダが必要です。

- `config/`: provider、AWS profile、モデル、既定値
- `powershell/`: PowerShellモジュール本体
- `bin/`: `.bat` 形式の起動ショートカット
- `docs/`: 手順書
- `examples/`: サンプル

次のものは配布しないでください。

- `.state/`（AWSセッション、APIキーなど）
- 個人の `~/.aws/credentials`
- 個人の環境変数、ログ、トークン

## 2. 前提ソフトウェア

- Windows 10/11
- PowerShell 7 推奨
- AWS CLI
- Claude Code CLI (`claude` コマンド)
- VS Code（VS Code版Claude Codeを使う場合）

AWS CLI と Claude Code CLI は、各利用者の会社環境の手順でインストールしてください。

## 3. AWS設定を利用者環境に合わせる

編集対象は `config/profiles/aws.json` です。以下は記入例です。値は各利用者のAWS環境に置き換えます。

```json
{
  "YOUR-AWS-PROFILE": {
    "profile": "YOUR-AWS-PROFILE",
    "region": "YOUR-AWS-REGION",
    "authMode": "direct"
  }
}
```

認証方式は次のいずれかを選びます。

- `direct`: `~/.aws/config` / `~/.aws/credentials` のAWS profileを直接使用
- `managed-session`: MFA、SSO、AssumeRoleなどで `Login-AWS` が管理セッションを作成
- `bedrock-api-key`: Bedrock APIキーを `.state/bedrock/` 配下に配置

既定値は `config/defaults.json` で変更できます。

```json
{
  "provider": "bedrock",
  "profile": "YOUR-AWS-PROFILE",
  "model": "sonnet5"
}
```

## 4. モデルを選ぶ

モデル別名は `config/models/bedrock.json` に定義されています。

- `sonnet5`: 通常の開発、設計、レビュー
- `sonnet46`: 既存運用との互換確認
- `haiku45`: 軽量・高速な処理

AWSアカウントで利用可能なBedrockモデルIDが異なる場合は、利用者側でこのファイルの `model` と `claudeCodeModel` を変更します。

## 5. 初回インストール

リポジトリのルートでPowerShellを開き、実行します。

```powershell
pwsh -File .\powershell\Install.ps1
Import-Module AiDevToolkit
```

`Install.ps1` は、PowerShellモジュールの登録、ユーザー環境変数の初期設定、VS Code User SettingsへのClaude Code設定のマージを行います。

## 6. 認証と起動

まず設定を確認します。

```powershell
Get-Environment
Get-Profiles
Get-Models
```

AWS認証を確認します。

```powershell
Login-AWS YOUR-AWS-PROFILE
```

Claude Code CLIを起動します。

```powershell
Start-Claude -Profile YOUR-AWS-PROFILE -Model sonnet5
```

VS Code版Claude Codeを使う場合は、次を実行します。

```powershell
Start-VSCode -Profile YOUR-AWS-PROFILE -Model sonnet5
```

## 7. 起動時に設定される主な環境変数

```text
CLAUDE_CODE_USE_BEDROCK=1
AWS_PROFILE
AWS_DEFAULT_PROFILE
AWS_REGION
AWS_DEFAULT_REGION
AWS_CONFIG_FILE
AWS_SHARED_CREDENTIALS_FILE
AWS_BEARER_TOKEN_BEDROCK
ANTHROPIC_MODEL
```

`Start-Claude` は現在のPowerShellセッションへ環境変数を設定してから `claude` を起動します。`Start-VSCode` は同じ値をVS Code User Settingsへ反映してからVS Codeを起動します。

## 8. トラブル時の確認

```powershell
Get-Environment
Login-AWS YOUR-AWS-PROFILE
Test-Bedrock
```

- AWS profileが見つからない: `~/.aws/config` と `config/profiles/aws.json` を確認
- MFA/SSOエラー: `authMode` と `Login-AWS` の結果を確認
- モデルエラー: `config/models/bedrock.json` のモデルIDとBedrock利用リージョンを確認
- VS Codeへ反映されない: VS Codeを終了して `Start-VSCode` を再実行

## 9. 引き継ぎ時の注意

- AWS profile名、リージョン、認証方式は利用者ごとに記入する
- APIキーやAWSアクセスキーをGitへコミットしない
- `.state/` は共有しない
- モデル利用権限とBedrockリージョンを事前に確認する
