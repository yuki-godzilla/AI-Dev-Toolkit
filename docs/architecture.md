# Architecture

このプロジェクトのポイントは、Claude Code や VS Code を直接 Bedrock に接続しているのではなく、間に「設定のレイヤー」を置いていることです。  
そのおかげで、起動コマンドは同じまま、profile や model の切り替えを設定ファイル側で管理できます。

![architecture overview](../assets/diagrams/architecture-overview.svg)

## どう流れるか

1. ユーザーが `Start-Claude` または `Start-VSCode` を実行する
2. PowerShell モジュールが `config/` 配下の JSON を読む
3. profile、region、model に対応する環境変数をセットする
4. AWS CLI profile と AssumeRole を通じて Bedrock へ接続する
5. Claude Code が Bedrock 上の Claude モデルを使って動作する

## Mermaid 版

```mermaid
flowchart TD
    User[User]
    Command[Start-Claude / Start-VSCode]
    Config[JSON Configuration]
    Env[Environment Variables]
    Aws[AWS CLI Profile]
    Role[AssumeRole]
    Bedrock[Amazon Bedrock]
    Claude[Claude Model]

    User --> Command
    Command --> Config
    Config --> Env
    Env --> Aws
    Aws --> Role
    Role --> Bedrock
    Bedrock --> Claude
```

## なぜこの構成にしているか

- profile 名変更の影響を設定ファイル中心に閉じ込めやすい
- Bedrock 以外の provider を追加するときも公開コマンドを保ちやすい
- チームメンバーが起動手順を共通化しやすい
