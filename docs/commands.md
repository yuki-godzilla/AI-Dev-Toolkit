# Commands

このページは、日常運用で使う PowerShell コマンドのリファレンスです。  
単に構文を並べるのではなく、「いつ使うか」「どう打つか」「次に何を見るか」がわかる形で整理しています。

![command guide](../assets/diagrams/command-guide.svg)

## このページでわかること

- 各コマンドの用途
- よく使う構文
- 失敗時に次に見るべきページ

## 一覧

- `Get-Profiles`: 利用可能な AWS profile alias を確認する
- `Get-Models`: 利用可能な model alias を確認する
- `Get-Environment`: 現在の有効設定を確認する
- `Login-AWS`: AWS 認証状態を確認する
- `Start-Claude`: Claude Code を起動する
- `Start-VSCode`: VS Code を起動する
- `Update-VSCodeSettings`: Claude Code 用の VS Code User Settings を同期する
- `Use-AwsProfile`: セッション内の AWS profile を切り替える
- `Use-Model`: セッション内の model を切り替える
- `Set-Environment`: profile と model をまとめて反映する
- `Set-Default`: 既定値を変更する
- `Test-Bedrock`: Bedrock 接続を確認する

## バッチファイルとの関係

- 起動、認証、確認系のコマンドには `bin/` 配下の `.bat` を用意しています
- セッション状態だけを変えるコマンドは `.bat` より PowerShell 直実行が向いています

詳しくは [batch-files.md](batch-files.md) を参照してください。

## `Get-Profiles`

概要:

- 使える AWS profile alias を確認したいときに使います

構文:

```powershell
Get-Profiles
```

よく使う場面:

- `Start-Claude -Profile ...` に何を渡せるか見たいとき

対応する `.bat`:

- `bin\check\get-profiles.bat`

## `Get-Models`

概要:

- Bedrock でどの model alias を使えるか確認したいときに使います

構文:

```powershell
Get-Models
```

よく使う場面:

- `sonnet46` や `haiku45` へ切り替える前

対応する `.bat`:

- `bin\check\get-models.bat`

## `Get-Environment`

概要:

- 今どの profile と model で動く状態か確認したいときに使います

構文:

```powershell
Get-Environment
Get-Environment -Source Auto
Get-Environment -Source Process
Get-Environment -Source User
Get-Environment -Source Default
```

確認したい項目:

- `Provider`
- `AWSProfile`
- `Region`
- `ModelAlias`

補足:

- 既定の `-Source Auto` は、現在の PowerShell セッションと User Environment のうち、より新しく更新された側を採用します
- `.bat` で `Login-AWS` や `Start-VSCode` を実行したあとに古いターミナルで `Get-Environment` を打っても、User Environment 側が新しければそちらへ自動で寄せます
- どちらを見ているかは `EnvironmentSource` で確認できます

対応する `.bat`:

- `bin\check\get-environment.bat`

## `Login-AWS`

概要:

- AWS 認証が通るか確認したいときに使います

構文:

```powershell
Login-AWS
Login-AWS <ProfileAlias>
```

例:

```powershell
Login-AWS
Login-AWS prod2-BA
Login-AWS man17
Login-AWS Home-ADP-API
Login-AWS Home-ADP-IAM
```

補足:

- 引数なしの `Login-AWS` は `config/defaults.json` の profile を使います
- MFA や AssumeRole 周りの問題切り分けに向いています
- `Home-ADP-API` のような API キー環境では、`.state/` 配下の CSV を読み込んで Bedrock API キーを検証します
- `Home-ADP-IAM` のような IAM アクセスキー環境では、`~/.aws/credentials` の該当 profile（`home-adp-dev`）で `sts get-caller-identity` を確認します
- 成功時は User Environment と VS Code User Settings も切り替え先に合わせて更新します
- 失敗したら [troubleshooting.md](troubleshooting.md) を参照してください

対応する `.bat`:

- `bin\auth\login-aws.bat`
- `bin\auth\login-aws-profile-prod2-ba.bat`
- `bin\auth\login-aws-profile-man17.bat`
- `bin\auth\login-aws-profile-home-adp-api.bat`
- `bin\auth\login-aws-profile-home-adp-iam.bat`

## `Start-Claude`

概要:

- Claude Code を既定設定または指定設定で起動したいときに使います

構文:

```powershell
Start-Claude
Start-Claude -Profile <ProfileAlias>
Start-Claude -Model <ModelAlias>
Start-Claude -Profile <ProfileAlias> -Model <ModelAlias>
```

例:

```powershell
Start-Claude
Start-Claude -Profile prod2-BA
Start-Claude -Profile prod2-BA -Model sonnet5
Start-Claude -Profile Home-ADP-API
Start-Claude -Profile Home-ADP-IAM
Start-Claude -Profile man17
Start-Claude -Profile man17 -Model sonnet46
Start-Claude -Model haiku45
```

補足:

- 引数なしの `Start-Claude` は `config/defaults.json` の profile と model を使います

対応する `.bat`:

- `bin\launch\start-claude.bat`
- `bin\launch\start-claude-profile-prod2-ba.bat`
- `bin\launch\start-claude-profile-home-adp-api.bat`
- `bin\launch\start-claude-profile-home-adp-iam.bat`
- `bin\launch\start-claude-profile-man17.bat`
- `bin\launch\start-claude-model-sonnet5.bat`
- `bin\launch\start-claude-model-sonnet46.bat`

## `Start-VSCode`

概要:

- VS Code を AI 開発向けの環境変数付きで開きたいときに使います

構文:

```powershell
Start-VSCode
Start-VSCode -Profile <ProfileAlias>
```

例:

```powershell
Start-VSCode
Start-VSCode -Profile prod2-BA
Start-VSCode -Profile Home-ADP-API
Start-VSCode -Profile Home-ADP-IAM
Start-VSCode -Profile man17
```

補足:

- 引数なしの `Start-VSCode` は `config/defaults.json` の profile を使います
- 起動前に `Update-VSCodeSettings` を実行し、Claude Code 用の User Settings を同期します

対応する `.bat`:

- `bin\launch\start-vscode.bat`
- `bin\launch\start-vscode-profile-prod2-ba.bat`
- `bin\launch\start-vscode-profile-home-adp-api.bat`
- `bin\launch\start-vscode-profile-home-adp-iam.bat`
- `bin\launch\start-vscode-profile-man17.bat`

## `Update-VSCodeSettings`

概要:

- Claude Code for VS Code に必要な設定を User Settings へ同期したいときに使います

構文:

```powershell
Update-VSCodeSettings
Update-VSCodeSettings -Profile <ProfileAlias>
Update-VSCodeSettings -Profile <ProfileAlias> -Model <ModelAlias>
```

例:

```powershell
Update-VSCodeSettings
Update-VSCodeSettings -Profile prod2-BA
Update-VSCodeSettings -Profile man17 -Model sonnet46
```

補足:

- `config/vscode-settings.json` を正本として使います
- 更新するのは `claudeCode.*` の対象キーだけです
- User Settings 全体は上書きしません

## `Use-AwsProfile`

概要:

- その PowerShell セッションだけ AWS profile を切り替えたいときに使います

構文:

```powershell
Use-AwsProfile <ProfileAlias>
```

例:

```powershell
Use-AwsProfile man17
```

補足:

- このコマンドは現在のシェル状態を変えるため、`.bat` ショートカットより PowerShell 直実行が向いています

## `Use-Model`

概要:

- その PowerShell セッションだけ model を切り替えたいときに使います

構文:

```powershell
Use-Model <ModelAlias>
```

例:

```powershell
Use-Model sonnet46
Use-Model haiku45
```

補足:

- このコマンドは現在のシェル状態を変えるため、`.bat` ショートカットより PowerShell 直実行が向いています

## `Set-Environment`

概要:

- profile と model をまとめて一度に反映したいときに使います

構文:

```powershell
Set-Environment
Set-Environment -Profile <ProfileAlias> -Model <ModelAlias>
```

例:

```powershell
Set-Environment
Set-Environment -Profile man17 -Model sonnet46
```

補足:

- このコマンドは現在のシェル状態を変えるため、`.bat` ショートカットより PowerShell 直実行が向いています

## `Set-Default`

概要:

- 既定の profile や model を今後の標準値として変えたいときに使います

構文:

```powershell
Set-Default -Profile <ProfileAlias> -Model <ModelAlias>
```

例:

```powershell
Set-Default -Profile man17 -Model haiku45
```

補足:

- `defaults.json` 更新後に `Update-VSCodeSettings` と User Environment 更新も行います

## `Test-Bedrock`

概要:

- Bedrock 接続確認をしたいときに使います

構文:

```powershell
Test-Bedrock
Test-Bedrock -Profile <ProfileAlias> -Model <ModelAlias>
```

例:

```powershell
Test-Bedrock
Test-Bedrock -Profile man17 -Model sonnet46
```

補足:

- AWS 認証は通るのにモデル利用が不安なときに有効です
- 失敗したら [troubleshooting.md](troubleshooting.md) を参照してください

対応する `.bat`:

- `bin\check\test-bedrock.bat`

## よくある運用パターン

日常的には、コマンド単体より次の組み合わせで使うことが多いです。

### 毎日の作業開始

```powershell
Login-AWS prod2-BA
Start-VSCode -Profile prod2-BA
Start-Claude -Profile prod2-BA -Model sonnet5
```

### AWS 環境を切り替える

```powershell
Use-AwsProfile man17
Start-Claude -Profile man17
```

### model を切り替える

```powershell
Use-Model haiku45
Start-Claude -Profile prod2-BA -Model haiku45
```

## 次に読むページ

- 設定ファイルを知りたい: [configuration.md](configuration.md)
- VS Code 反映を知りたい: [vscode.md](vscode.md)
- 利用環境を見たい: [environments.md](environments.md)
- 問題を切り分けたい: [troubleshooting.md](troubleshooting.md)
