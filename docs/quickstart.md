# Quickstart

とにかく最短で使い始めたいときの手順です。  
細かい設計を読む前に、まず動く状態を作りたい人向けにまとめています。

## 最短コース

```powershell
pwsh -File .\powershell\Install.ps1
Import-Module AiDevToolkit
Login-AWS prod2-BA
Start-Claude
```

これでできること:

- AWS 認証が通るか確認できる
- Bedrock 用のモデル設定が環境変数へ反映される
- Claude Code を既定構成で起動できる

## VS Code から始める場合

```powershell
Start-VSCode
```

これでできること:

- AWS profile と model 設定が入った状態で VS Code を開ける
- Claude Code と同じ前提設定で作業を始めやすくなる

## よくある次の一手

別環境へ切り替える:

```powershell
Start-Claude -Profile man17
```

モデルを切り替える:

```powershell
Start-Claude -Model sonnet46
Start-Claude -Model haiku45
```

今の状態を見る:

```powershell
Get-Environment
```
