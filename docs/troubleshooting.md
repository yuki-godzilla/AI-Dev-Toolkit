# Troubleshooting

## MFA を毎回聞かれる

AWS CLI の profile 設定と認証キャッシュを確認してください。

## Welcome 画面が出る

`code` CLI が PATH 上にあるか確認してください。

## API Billing になる

`CLAUDE_CODE_USE_BEDROCK=1` と `ANTHROPIC_MODEL` の反映を確認してください。

## Bedrock 接続失敗

`Test-Bedrock` を実行し、profile と region、権限を確認してください。

## VS Code に反映されない

`.vscode/settings.json` が生成済みか確認してください。

## AWS_PROFILE が空

`Set-Environment` か `Use-AwsProfile` を再実行してください。

## Model Not Found

`config/models/bedrock.json` の alias と model ID の対応を確認してください。
