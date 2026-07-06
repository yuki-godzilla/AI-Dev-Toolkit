# Configuration

このプロジェクトでは、PowerShell スクリプト本体に環境固有値をできるだけ持たせず、`config/` 配下の JSON を読み込んで動くようにしています。  
そのため、挙動を変えたいときは「コードを触る前に設定ファイルを見る」のが基本です。

## このページでわかること

- どの設定ファイルが何を担当しているか
- どの変更をどの JSON で行うべきか

## 設定ファイルの全体像

![configuration map](../assets/diagrams/configuration-map.svg)

この図の見方:

- 左から右へ、既定値、profile、model、provider 設定が並びます
- 最終的に PowerShell モジュールがそれらを読み、環境変数へ反映します

## defaults.json

役割:

- 既定の provider、profile、model alias を決める

影響:

- 引数なしの `Start-Claude`
- 引数なしの `Start-VSCode`
- 引数なしの `Set-Environment`

## providers/*.json

役割:

- provider ごとの表示名
- 固定で入れたい環境変数

今の実装例:

- `bedrock.json`
- `openai.json`

## profiles/aws.json

役割:

- PowerShell 内で使う alias と、実際の AWS CLI profile 名の対応付け
- region の管理

意味:

- alias を変えたいときはここを見る
- 実 profile 名が変わったときもここを直す

## models/*.json

役割:

- provider ごとの model alias と model ID の対応付け

意味:

- `sonnet5` のような短い名前で扱いながら、実際には長い model ID を利用できる

## vscode-settings.json

役割:

- `.vscode/settings.json` を生成するときのテンプレート

意味:

- VS Code 側にも同じ AWS profile や model を渡しやすくする

## 変更時の考え方

- 既定値を変えたい: `defaults.json`
- AWS profile 名が変わった: `profiles/aws.json`
- 利用モデルを増やしたい: `models/<provider>.json`
- provider 固有の環境変数を増やしたい: `providers/<provider>.json`

## 次に読むページ

- 実際のコマンドを見る: [commands.md](commands.md)
- 仕組みを知る: [architecture.md](architecture.md)
