# Quickstart

このページは、5 分で最短起動したい人向けのページです。  
初回セットアップ手順の正本として、このページだけ読めば最初の起動まで進められるようにしています。  
詳細な説明や確認ポイントまで見たい場合は `getting-started.md` を参照してください。

## このページでわかること

- 最短のセットアップ手順
- すぐ次に打つコマンド
- よくある切り替え例

## まずやること

PowerShell で始める場合は、まず次の 5 行を順に実行します。  
この例では、現在の既定値である `prod2-BA` と `sonnet5` を明示しています。

## 最短コース

```powershell
pwsh -File .\powershell\Install.ps1
Import-Module AiDevToolkit
Get-Environment
Login-AWS prod2-BA
Start-Claude -Profile prod2-BA -Model sonnet5
```

ここで確認すること:

- `Get-Environment` に `prod2-BA` と `sonnet5` が表示される
- `Login-AWS prod2-BA` が成功する
- `Start-Claude -Profile prod2-BA -Model sonnet5` で Claude Code が起動する

補足:

- `Import-Module AiDevToolkit` 時の unapproved verbs warning は失敗ではありません
- 引数なしの `Login-AWS` や `Start-Claude` は `config/defaults.json` の値を使います
- VS Code から始めたい場合は `Start-Claude` の代わりに `Start-VSCode -Profile prod2-BA` を使います

## `.bat` で始める場合

PowerShell コマンドではなくショートカットで始めたい場合は、次の順で実行します。

```bat
bin\setup\install-toolkit.bat
bin\check\get-environment.bat
bin\auth\login-aws-profile-prod2-ba.bat
bin\launch\start-claude-profile-prod2-ba.bat
```

`.bat` の使い分けをまとめて見たい場合は `batch-files.md` を参照してください。

## VS Code から始める場合

```powershell
Start-VSCode -Profile prod2-BA
```

このコマンドでできること:

- AWS profile と model 設定が入った状態で VS Code を開ける
- Claude Code と同じ前提設定で作業を始めやすくなる

## よくある次の一手

別環境へ切り替えるコマンド:

```powershell
Start-Claude -Profile man17
```

モデルを切り替えるコマンド:

```powershell
Start-Claude -Profile prod2-BA -Model sonnet5
Start-Claude -Model sonnet46
Start-Claude -Model haiku45
```

今の状態を確認するコマンド:

```powershell
Get-Environment
```

## 次に読むページ

- 詳細手順を見る: [getting-started.md](getting-started.md)
- コマンド一覧を見る: [commands.md](commands.md)
- `.bat` の入口を見る: [batch-files.md](batch-files.md)
- 問題が起きたとき: [troubleshooting.md](troubleshooting.md)
