# Quickstart

このページは、とにかく最短で使い始めたい人向けの手順だけをまとめたものです。  
詳細な説明や確認ポイントまで見たい場合は `getting-started.md` を参照してください。

## このページでわかること

- 最短のセットアップ手順
- すぐ次に打つコマンド
- よくある切り替え例

## 最短コース

```powershell
pwsh -File .\powershell\Install.ps1
Import-Module AiDevToolkit
Get-Environment
Login-AWS prod2-BA
Start-Claude
```

ここで確認すること:

- `Get-Environment` に `prod2-BA` と `sonnet5` が表示される
- `Login-AWS prod2-BA` が成功する
- `Start-Claude` で Claude Code が起動する

## VS Code から始める場合

```powershell
Start-VSCode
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
- 問題が起きたとき: [troubleshooting.md](troubleshooting.md)
