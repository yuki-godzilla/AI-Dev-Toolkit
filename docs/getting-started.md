# Getting Started

このページは、初回セットアップを失敗しにくい順番で進めるための詳細ガイドです。  
最短で動かすだけなら `quickstart.md` を先に読むのがおすすめです。  
このページでは、その最短手順に確認ポイントと補足説明を足しています。

![setup journey](../assets/diagrams/setup-journey.svg)

## このページでわかること

- 初回セットアップの流れ
- 各ステップで何を確認すればよいか
- つまずいたときに次にどこを見るべきか

## このページを読むべき人

- 初回導入を手順どおり確実に進めたい人
- コマンドを打つだけでなく、各ステップの意味も把握したい人
- `quickstart.md` だけでは少し不安な人

## 前提ツール

- Windows
- PowerShell 7
- AWS CLI
- VS Code
- Claude Code CLI

## セットアップ全体の流れ

先に最短手順だけ見たい場合は `quickstart.md`、`.bat` で始めたい場合は `batch-files.md` を参照してください。

1. AWS CLI 側で profile を確認する
2. リポジトリを配置する
3. `Install.ps1` を実行する
4. 新しい PowerShell セッションでモジュールを読み込む
5. `Get-Environment` で現在値を確認する
6. `Login-AWS` で AWS 認証を確認する
7. `Start-Claude` または `Start-VSCode` を実行する

## ステップ 1: AWS profile を確認する

このリポジトリの現在の既定 profile は `prod2-BA` です。  
ただし、どの profile を使うかは手順の中で明示して進めます。  
環境切り替え用として `man17` も利用できます。

実行するコマンド:

```powershell
aws configure list-profiles
```

確認したいこと:

- `prod2-BA` が存在する
- 必要なら `man17` も存在する

## ステップ 2: リポジトリを配置する

このリポジトリを任意の作業フォルダへ配置します。  
PowerShell から実行するので、パスが長すぎず扱いやすい場所がおすすめです。

## ステップ 3: インストールを実行する

実行するコマンド:

```powershell
pwsh -File .\powershell\Install.ps1
```

この処理で行うこと:

- モジュール `AiDevToolkit` の配置
- PowerShell Profile への `Import-Module` 追加
- ユーザー環境変数の既定値設定
- VS Code User Settings への Claude Code 設定マージ

確認したいこと:

- `AiDevToolkit installed to ...` が表示される

バッチファイルで実行する場合:

```bat
bin\setup\install-toolkit.bat
```

## ステップ 4: モジュールを読み込む

新しい PowerShell セッションを開いて、必要なら明示的に読み込みます。

実行するコマンド:

```powershell
Import-Module AiDevToolkit
```

確認したいこと:

- エラーにならない
- unapproved verbs の warning だけなら問題ない

## ステップ 5: 現在の設定を確認する

実行するコマンド:

```powershell
Get-Environment
```

確認したいこと:

- Provider が `bedrock`
- AWS profile が `prod2-BA`
- Region が `ap-northeast-1`
- Model alias が `sonnet5`

## ステップ 6: AWS 認証を確認する

実行コマンド:

```powershell
Login-AWS prod2-BA
```

確認したいこと:

- MFA 入力後に `Account` と `Arn` が返る

補足:

- MFA や AssumeRole を含む AWS 側の状態確認として、最初に実行しておくと安心です

## ステップ 7: 開発を始める

`Claude Code` から始める場合:

```powershell
Start-Claude -Profile prod2-BA -Model sonnet5
```

`VS Code` から始める場合:

```powershell
Start-VSCode -Profile prod2-BA
```

バッチファイルで起動する場合:

```bat
bin\launch\start-claude-profile-prod2-ba.bat
bin\launch\start-vscode-profile-prod2-ba.bat
```

確認したいこと:

- 明示した profile / model で起動できる
- 引数なしコマンドや汎用 `.bat` は `config/defaults.json` の値を使う

## 困ったとき

- コマンドが見つからない: `Import-Module AiDevToolkit` を再実行
- Bedrock へつながらない: `Test-Bedrock` を実行
- 設定の意味を知りたい: [configuration.md](configuration.md)
- 日常運用を見たい: [commands.md](commands.md)
- エラーを切り分けたい: [troubleshooting.md](troubleshooting.md)

## 次に読むページ

- 最短手順だけ見たい: [quickstart.md](quickstart.md)
- `.bat` で始めたい: [batch-files.md](batch-files.md)
- コマンドを使い分けたい: [commands.md](commands.md)
- 仕組みを知りたい: [architecture.md](architecture.md)
