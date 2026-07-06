# Commands

このページでは、各コマンドが「何のためにあるか」を先に説明します。  
構文だけ覚えるより、「どの場面で使うか」がわかるほうが日常運用しやすいためです。

![command guide](../assets/diagrams/command-guide.svg)

## Get-Profiles

使いどころ:

- 使える AWS profile alias を確認したいとき
- `Start-Claude -Profile ...` に何を渡せるか見たいとき

```powershell
Get-Profiles
```

## Get-Models

使いどころ:

- Bedrock でどの model alias を使えるか知りたいとき
- `sonnet46` や `haiku45` へ切り替える前に一覧を見たいとき

```powershell
Get-Models
```

## Get-Environment

使いどころ:

- 今どの profile と model で動く状態か確認したいとき
- VS Code や Claude Code が想定どおりの環境変数を受け取っているか見たいとき

```powershell
Get-Environment
```

## Login-AWS

使いどころ:

- 作業を始める前に AWS 認証が通るか確認したいとき
- MFA や AssumeRole 周りの問題を早めに切り分けたいとき

```powershell
Login-AWS prod2-BA
Login-AWS man17
```

## Start-Claude

使いどころ:

- Claude Code を既定設定で起動したいとき
- profile や model を一時的に切り替えて作業したいとき

```powershell
Start-Claude
Start-Claude -Profile man17
Start-Claude -Profile man17 -Model sonnet46
Start-Claude -Model haiku45
```

## Start-VSCode

使いどころ:

- VS Code を AI 開発向けの環境変数付きで開きたいとき
- Claude Code と同じ profile / model 前提でエディタ側もそろえたいとき

```powershell
Start-VSCode
Start-VSCode -Profile man17
```

## Use-AwsProfile

使いどころ:

- その PowerShell セッションだけ AWS profile を切り替えたいとき
- 起動前に手元の状態を明示的に変えたいとき

```powershell
Use-AwsProfile man17
```

## Use-Model

使いどころ:

- その PowerShell セッションだけ model を切り替えたいとき
- 軽い確認は `haiku45`、通常作業は `sonnet5` のように使い分けたいとき

```powershell
Use-Model sonnet46
Use-Model haiku45
```

## Set-Environment

使いどころ:

- profile と model をまとめて一度に反映したいとき
- `Start-Claude` の前に明示的に環境を整えたいとき

```powershell
Set-Environment
Set-Environment -Profile man17 -Model sonnet46
```

## Set-Default

使いどころ:

- 既定の profile や model を今後の標準値として変えたいとき

```powershell
Set-Default -Profile man17 -Model haiku45
```

## Test-Bedrock

使いどころ:

- Bedrock 接続確認をしたいとき
- AWS 認証は通るのにモデル利用で不安があるとき

```powershell
Test-Bedrock
Test-Bedrock -Profile man17 -Model sonnet46
```
