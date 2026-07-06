# Bedrock Provider

## Purpose

AWS CLI profile と Bedrock model ID を使って Claude Code の実行環境を整えます。

## Required Environment Variables

- `AWS_PROFILE`
- `AWS_REGION`
- `CLAUDE_CODE_USE_BEDROCK=1`
- `ANTHROPIC_MODEL`

## Operational Notes

- `Login-AWS` で事前に認証状態を確認します。
- `Start-Claude` と `Start-VSCode` は Bedrock 用環境変数を自動反映します。
