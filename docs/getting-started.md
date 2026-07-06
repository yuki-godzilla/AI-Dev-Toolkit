# Getting Started

初回セットアップでは、「必要なツールを入れる」「このリポジトリを配置する」「PowerShell モジュールを有効化する」の 3 つを順番に進めます。  
焦って全部を理解しなくても大丈夫で、まずは `Start-Claude` か `Start-VSCode` が動くところまで持っていけば十分です。

![setup journey](../assets/diagrams/setup-journey.svg)

## このページを読み終えるとできること

- `AiDevToolkit` を PowerShell から呼び出せる
- `Login-AWS` で認証状態を確認できる
- `Start-Claude` で Bedrock 用の Claude Code を起動できる
- `Start-VSCode` で開発を始められる

## 前提ツール

- Windows
- PowerShell 7
- AWS CLI
- VS Code
- Claude Code CLI

## ステップ 1: AWS profile を確認する

このリポジトリの既定値は `prod2-BA` です。  
環境切り替え用として `man17` も利用できます。

まず AWS CLI 側で profile が使えることを確認してください。

```powershell
aws configure list-profiles
```

## ステップ 2: リポジトリを配置する

このリポジトリを任意の作業フォルダへ配置します。  
PowerShell から実行するので、パスが長すぎず扱いやすい場所がおすすめです。

## ステップ 3: インストールを実行する

```powershell
pwsh -File .\powershell\Install.ps1
```

この処理では次の準備が入ります。

- モジュール `AiDevToolkit` の配置
- PowerShell Profile への `Import-Module` 追加
- ユーザー環境変数の既定値設定
- `.vscode/settings.json` の生成

## ステップ 4: モジュールを読み込む

新しい PowerShell セッションを開いて、必要なら明示的に読み込みます。

```powershell
Import-Module AiDevToolkit
```

## ステップ 5: 現在の設定を確認する

```powershell
Get-Environment
```

ここで、Provider、AWS Profile、Region、Model が期待どおりかを見ます。

## ステップ 6: AWS 認証を確認する

```powershell
Login-AWS prod2-BA
```

MFA や AssumeRole を含む AWS 側の状態確認として最初に実行しておくと安心です。

## ステップ 7: 開発を始める

Claude Code から始める場合:

```powershell
Start-Claude
```

VS Code から始める場合:

```powershell
Start-VSCode
```

## 困ったとき

- コマンドが見つからない: `Import-Module AiDevToolkit` を再実行
- Bedrock へつながらない: `Test-Bedrock` を実行
- 設定の意味を知りたい: [configuration.md](configuration.md)
- 日常運用を見たい: [runbook.md](runbook.md)
