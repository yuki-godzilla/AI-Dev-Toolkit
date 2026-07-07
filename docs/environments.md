# Environments

このページでは、「どの AWS 環境に向けて作業しているのか」を把握しやすくするために、用意されている profile を整理しています。  
現在の既定値は `prod2-BA` ですが、このページではどの環境を使うときも profile を明示して扱います。

## このページでわかること

- `prod2-BA` と `man17` の使い分け
- profile を明示するときの考え方

![environment choice](../assets/diagrams/environment-choice.svg)

この図の見方:

- 左右とも明示的に profile を選ぶルートです
- `prod2-BA` は現在の既定値、`man17` は比較用の別 profile です

## prod2-BA

向いている場面:

- 現在の既定 profile を明示して作業を始めたいとき
- README や Quickstart の手順どおりに最初の動作確認をしたいとき

設定:

- AWS profile: `prod2-BA`
- Region: `ap-northeast-1`

よく使う例:

```powershell
Login-AWS prod2-BA
Start-Claude -Profile prod2-BA
```

## man17

向いている場面:

- 現在の既定 profile とは別の AWS 環境で確認したいとき
- profile 切り替えの動作確認をしたいとき

設定:

- AWS profile: `man17`
- Region: `ap-northeast-1`

よく使う例:

```powershell
Login-AWS man17
Start-Claude -Profile man17
```

## Home-ADP-API

向いている場面:

- AWS profile ではなく Bedrock API キーで Claude を使いたいとき
- ローカル PC 上の個人用検証環境として、AWS IAM の認証情報を一切使わずに始めたいとき

設定:

- 認証方式: `bedrock-api-key`
- Region: `ap-northeast-1`
- API キー CSV: `.state/bedrock/Home-ADP-API/bedrock-long-term-api-key.csv`

よく使う例:

```powershell
Login-AWS Home-ADP-API
Start-Claude -Profile Home-ADP-API
```

## Home-ADP-IAM

向いている場面:

- ローカル PC 上の個人用検証環境として、AWS IAM のアクセスキーで始めたいとき
- `prod2-BA` / `man17` のような踏み台 + MFA + AssumeRole を経由せず、IAM ユーザーのクレデンシャルをそのまま使いたいとき

設定:

- 認証方式: `direct`（`~/.aws/config` と `~/.aws/credentials` の `home-adp-dev` profile を直接使用。`role_arn` / `mfa_serial` なし）
- Region: `ap-northeast-1`

よく使う例:

```powershell
Login-AWS Home-ADP-IAM
Start-Claude -Profile Home-ADP-IAM
```

## Home-ADP-API と Home-ADP-IAM の違い

どちらもローカル PC 上の個人検証環境という位置づけは同じですが、Claude Code / Bedrock への認証方法が異なります。

| | Home-ADP-API | Home-ADP-IAM |
| --- | --- | --- |
| 認証方式 | Bedrock 長期 API キー | AWS IAM アクセスキー（`home-adp-dev` profile） |
| 認証情報の置き場所 | `.state/bedrock/Home-ADP-API/bedrock-long-term-api-key.csv` | `~/.aws/credentials` の `home-adp-dev` |
| Claude Code へ渡す値 | `AWS_BEARER_TOKEN_BEDROCK` | `AWS_PROFILE=home-adp-dev` |
| MFA / AssumeRole | なし | なし |
| `Login-AWS` 実行後の永続化 | あり（User 環境変数と VS Code 設定を更新） | なし（`sts get-caller-identity` による確認のみ） |
| 向いている場面 | AWS CLI 認証情報を分離したいとき | 通常の AWS CLI profile の流れで検証したいとき |

`Home-ADP-IAM` は `Login-AWS` を実行しても User 環境変数や VS Code 設定は更新されません。  
`Start-Claude -Profile Home-ADP-IAM` や `Start-VSCode -Profile Home-ADP-IAM` はその都度セッション環境を解決して起動するため、日常利用では `Login-AWS` を省略して `Start-Claude` / `Start-VSCode` を直接使う運用でも問題ありません。

## 迷ったときの見分け方

- 現在の既定値どおりに進めるなら `prod2-BA`
- 別環境で確認したいなら `man17`
- Bedrock API キーで始めたいなら `Home-ADP-API`
- AWS IAM アクセスキーで始めたいなら `Home-ADP-IAM`
- 今どちらが有効か忘れたら `Get-Environment`

## 次に読むページ

- セットアップ全体を見る: [getting-started.md](getting-started.md)
- コマンド一覧を見る: [commands.md](commands.md)
