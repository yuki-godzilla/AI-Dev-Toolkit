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

## Home-ADP

向いている場面:

- AWS profile ではなく Bedrock API キーで Claude を使いたいとき
- ローカル PC 上の個人用検証環境として始めたいとき

設定:

- 認証方式: `bedrock-api-key`
- Region: `ap-northeast-1`
- API キー CSV: `.state/bedrock/Home-ADP/bedrock-long-term-api-key.csv`

よく使う例:

```powershell
Login-AWS Home-ADP
Start-Claude -Profile Home-ADP
```

## 迷ったときの見分け方

- 現在の既定値どおりに進めるなら `prod2-BA`
- 別環境で確認したいなら `man17`
- API キーで始めたいなら `Home-ADP`
- 今どちらが有効か忘れたら `Get-Environment`

## 次に読むページ

- セットアップ全体を見る: [getting-started.md](getting-started.md)
- コマンド一覧を見る: [commands.md](commands.md)
