# VS Code

このページでは、Claude Code for VS Code に渡す設定を `ai-dev-toolkit` がどう管理するかを説明します。

## このページでわかること

- VS Code 設定の正本がどこにあるか
- User Settings へどう反映するか
- 手で `settings.json` を触るべきかどうか

## 方針

VS Code 設定の正本は `config/vscode-settings.json` です。  
実際に Claude Code 拡張が読む `User/settings.json` には、`Update-VSCodeSettings` が必要なキーだけをマージします。

この構成にしている理由:

- User Settings 全体を上書きしない
- チームごとに同じテンプレートを共有しやすい
- profile / region / model の切り替えを `config/` 側で一元管理できる

## 反映されるキー

`Update-VSCodeSettings` が管理するのは次のキーだけです。

- `claudeCode.disableLoginPrompt`
- `claudeCode.preferredLocation`
- `claudeCode.environmentVariables`

他の VS Code 設定は変更しません。

## 設定値の流れ

1. `defaults.json` から既定の provider / profile / model を読む
2. `profiles/aws.json` から region を解決する
3. `models/<provider>.json` から VS Code 向け model 値を解決する
4. `config/vscode-settings.json` のテンプレートへ埋め込む
5. `User/settings.json` の対象キーだけ更新する

補足:

- `models/<provider>.json` に `claudeCodeModel` があれば VS Code 向けにはそちらを使います
- なければ通常の `model` をそのまま使います
- `prod2-BA` と `man17` のような特殊環境では、VS Code には toolkit 管理の `AWS_CONFIG_FILE` / `AWS_SHARED_CREDENTIALS_FILE` を渡します

## 特殊環境の扱い

`prod2-BA` と `man17` は MFA と踏み台前提のため、Claude Code 拡張へ元の AWS profile を直接渡すと MFA callback で失敗しやすくなります。

そのため toolkit は次の流れで扱います。

1. `Login-AWS` で AWS CLI から一時クレデンシャルを取得する
2. toolkit 配下の `.state/aws/` に managed session を保存する
3. `Update-VSCodeSettings` は managed profile 名と state file のパスを User Settings へ反映する
4. Claude Code 拡張はその managed session を使って Bedrock へ接続する

セッションが切れたら、再度 `Login-AWS` を実行してください。

## 使うコマンド

User Settings を同期したいとき:

```powershell
Update-VSCodeSettings
```

既定値を変えて VS Code 設定も追従させたいとき:

```powershell
Set-Default -Profile man17 -Model sonnet46
```

VS Code 起動前に同期もまとめて行いたいとき:

```powershell
Start-VSCode -Profile prod2-BA
```

## 運用メモ

- `settings.json` に Claude Code 関連の値を直接書き足す運用は推奨しません
- Claude Code 用の設定を変えたいときは、まず `config/vscode-settings.json` を見ます
- 値の解決ロジックは PowerShell、反映先は `Update-VSCodeSettings` に分離しています

## 次に読むページ

- 設定の全体像を見る: [configuration.md](configuration.md)
- 実行コマンドを見る: [commands.md](commands.md)
