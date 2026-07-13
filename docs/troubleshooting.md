# Troubleshooting

## MFA を毎回聞かれる

`prod2-BA` と `man17` は managed session 前提です。  
先に `Login-AWS <ProfileAlias>` を実行して `.state/aws/` のセッションを更新し、そのあと `Start-Claude` または `Start-VSCode` を実行してください。

## Welcome 画面が出る

`code` CLI が PATH 上にあるか確認してください。

## API Billing になる

`CLAUDE_CODE_USE_BEDROCK=1` と `ANTHROPIC_MODEL` の反映を確認してください。

## MFA code callback エラー

下流ツールが元の AWS profile を直接見ているときに起きやすい症状です。

確認ポイント:

- `Get-Environment` の `AWSProfile` が `toolkit-prod2-BA` のような managed profile 名になっているか
- `Get-Environment` の `AuthMode` が `managed-session` になっているか
- `Login-AWS prod2-BA` 実行後に `SessionExpiresAt` が入るか
- `Update-VSCodeSettings` 実行後に `AWS_CONFIG_FILE` と `AWS_SHARED_CREDENTIALS_FILE` が VS Code User Settings に入っているか

`claude` をターミナルから直接実行する場合は、現在の PowerShell セッションの環境変数も重要です。  
`.bat` で `Login-AWS` した場合、親の PowerShell セッションにある古い `AWS_PROFILE=prod2-BA` は書き換えられません。

同じターミナルで直接 `claude` を使いたい場合:

```powershell
Import-Module .\AiDevToolkit.psm1 -Force
Login-AWS prod2-BA
claude
```

`.bat` だけで起動する場合:

```powershell
.\bin\auth\login-prod2-ba.bat
.\bin\launch\start-claude-profile-prod2-ba.bat
```

`Login-AWS` は成功時に User Environment と VS Code User Settings も managed profile へ更新します。  
ただし、すでに開いているターミナルの環境変数は OS の仕様上その場では更新されないため、直打ちする場合は新しいターミナルを開くか、上記のように PowerShell 関数として `Login-AWS` を実行してください。

## Bedrock 接続失敗

`Test-Bedrock` を実行し、profile と region、権限を確認してください。

## VS Code に反映されない

`Update-VSCodeSettings` を実行し、VS Code User Settings に Claude Code 用のキーが入っているか確認してください。

`prod2-BA` から `Home-ADP-API` / `Home-ADP-IAM` のように認証方式ごと切り替えた直後は、すでに開いている VS Code window が前の Claude Code 状態を引きずることがあります。`code --new-window` は既存の `Code.exe` へ接続するだけで、親プロセスの環境変数を引き継がない場合があります。

確認ポイント:

- 既存の VS Code が起動中なら、`Start-VSCode -Restart -Profile Home-ADP-API` または `Start-VSCode -Restart -Profile Home-ADP-IAM` を使う
- それでも切り替わらない場合は VS Code で `Developer: Reload Window` を実行する
- `settings.json` の `claudeCode.environmentVariables` に、切り替え先に応じて `AWS_BEARER_TOKEN_BEDROCK` または `AWS_PROFILE=home-adp-dev` が入っているか確認する

`Get-Environment` が古い profile を返す場合は、次も確認してください。

- `Get-Environment` の `EnvironmentSource` が `User` か `Process` か
- `.bat` 実行後なら、`Get-Environment` はより新しい User Environment を見て自動で現在シェルへ寄せる
- それでも古いままなら `Get-Environment -Source User` で persisted 状態を直接確認する

## AWS_PROFILE が空

`Set-Environment` か `Use-AwsProfile` を再実行してください。

## Model Not Found

`config/models/bedrock.json` の alias と model ID の対応を確認してください。
