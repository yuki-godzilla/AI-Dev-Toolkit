# ai-dev-toolkit

Windows で Claude Code、Amazon Bedrock、AWS CLI、VS Code を扱うための設定駆動型 AI 開発基盤です。Claude 専用ツールではなく、将来の OpenAI、Azure OpenAI、GitHub Models、Ollama 追加も見据えた共通基盤として構成しています。

## Features

- JSON 設定駆動で provider、profile、model を切り替え
- PowerShell 7 向けモジュール `AiDevToolkit`
- `Start-Claude` と `Start-VSCode` による起動支援
- VS Code サンプル設定と運用ドキュメントを同梱
- Bedrock を初期実装し、他 provider を拡張可能な構造で保持

## Repository Layout

- `config/`: defaults と provider 別、用途別の設定
- `powershell/`: モジュール本体、Install、Uninstall
- `docs/`: セットアップ、運用、トラブルシュート
- `examples/`: Python、Java、Bedrock、Prompt のサンプル
- `tests/`: PowerShell と Python の最低限テスト

## Quick Start

1. PowerShell 7 と AWS CLI、VS Code、Claude Code をインストールします。
2. `powershell/Install.ps1` を実行します。
3. `Login-AWS prod2-BA` を実行します。
4. `Start-Claude` または `Start-VSCode` を実行します。

詳しい手順は [docs/getting-started.md](docs/getting-started.md) と [docs/quickstart.md](docs/quickstart.md) を参照してください。

## Default Configuration

- Provider: `bedrock`
- AWS Profile: `prod2-BA`
- Region: `ap-northeast-1`
- Model alias: `sonnet5`
- Model ID: `global.anthropic.claude-sonnet-5`

## Install

```powershell
pwsh -File .\powershell\Install.ps1
Import-Module AiDevToolkit
```

## Core Commands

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

## Notes

- すべての既定値は `config/` 配下の JSON で管理します。
- PowerShell スクリプトへ profile や model をハードコードしません。
- `Install.ps1` はモジュール配置、PowerShell Profile 更新、ユーザー環境変数設定、VS Code サンプル生成を行います。
