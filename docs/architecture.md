# Architecture

このプロジェクトのポイントは、Claude Code や VS Code を直接 Bedrock に接続しているのではなく、間に「設定のレイヤー」を置いていることです。  
そのおかげで、起動コマンドは同じまま、profile や model の切り替えを設定ファイル側で管理できます。

## このページでわかること

- どのコンポーネントがどうつながっているか
- なぜ設定ファイル駆動にしているか

![architecture overview](../assets/diagrams/architecture-overview.svg)

この図の見方:

- `Start-Claude` / `Start-VSCode` が入口です
- 途中で `config/` 配下の JSON を読み、環境変数へ変換します
- VS Code 向けには `Update-VSCodeSettings` が User Settings へ必要キーだけ反映します
- その設定を使って AWS profile と Bedrock モデルへつなぎます

## どう流れるか

1. ユーザーが `Start-Claude` または `Start-VSCode` を実行する
2. PowerShell モジュールが `config/` 配下の JSON を読む
3. VS Code 向けなら `Update-VSCodeSettings` が User Settings を同期する
4. profile、region、model に対応する環境変数をセットする
5. AWS CLI profile と AssumeRole を通じて Bedrock へ接続する
6. Claude Code が Bedrock 上の Claude モデルを使って動作する

## Mermaid 版

```mermaid
flowchart TD
    User[User]
    Command[Start-Claude / Start-VSCode]
    Defaults[defaults.json]
    Profiles[profiles/aws.json]
    Models[models/*.json]
    VSCodeTemplate[vscode-settings.json]
    VSCodeSync[Update-VSCodeSettings]
    UserSettings[VS Code User Settings]
    Env[Environment Variables]
    Aws[AWS CLI Profile]
    Role[AssumeRole]
    Bedrock[Amazon Bedrock]
    Claude[Claude Model]

    User --> Command
    Command --> Defaults
    Defaults --> Profiles
    Defaults --> Models
    Defaults --> VSCodeTemplate
    Profiles --> VSCodeSync
    Models --> VSCodeSync
    VSCodeTemplate --> VSCodeSync
    VSCodeSync --> UserSettings
    Profiles --> Env
    Models --> Env
    Env --> Aws
    Aws --> Role
    Role --> Bedrock
    Bedrock --> Claude
```

## なぜこの構成にしているか

- profile 名変更の影響を設定ファイル中心に閉じ込めやすい
- Bedrock 以外の provider を追加するときも公開コマンドを保ちやすい
- チームメンバーが起動手順を共通化しやすい

## 次に読むページ

- 実際の設定を見る: [configuration.md](configuration.md)
- 実際のコマンドを見る: [commands.md](commands.md)
