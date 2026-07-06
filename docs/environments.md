# Environments

このページでは、「どの AWS 環境に向けて作業しているのか」を把握しやすくするために、用意されている profile を整理しています。  
日々の運用では、環境名そのものよりも「この作業はどの profile で始めるべきか」がわかることが大切です。

## このページでわかること

- `prod2-BA` と `man17` の使い分け
- 迷ったときにどちらから始めるべきか

![environment choice](../assets/diagrams/environment-choice.svg)

この図の見方:

- 左が既定の標準ルートです
- 右は切り替え確認や比較用のルートです

## prod2-BA

向いている場面:

- 既定の Bedrock 開発環境として作業を始めたいとき
- README や Quickstart の手順どおりに最初の動作確認をしたいとき

設定:

- AWS profile: `prod2-BA`
- Region: `ap-northeast-1`

よく使う例:

```powershell
Login-AWS prod2-BA
Start-Claude
```

## man17

向いている場面:

- 既定環境とは別の AWS 環境で確認したいとき
- profile 切り替えの動作確認をしたいとき

設定:

- AWS profile: `man17`
- Region: `ap-northeast-1`

よく使う例:

```powershell
Login-AWS man17
Start-Claude -Profile man17
```

## 迷ったときの見分け方

- 普段の標準作業なら `prod2-BA`
- 別環境で確認したいなら `man17`
- 今どちらが有効か忘れたら `Get-Environment`

## 次に読むページ

- セットアップ全体を見る: [getting-started.md](getting-started.md)
- コマンド一覧を見る: [commands.md](commands.md)
