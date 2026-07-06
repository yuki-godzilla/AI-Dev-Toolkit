# FAQ

## Claude 専用ですか

いいえ。生成 AI 開発環境をまとめて扱うための共通基盤です。

## provider 追加時はどこを触りますか

`config/providers/`、`config/models/`、`docs/providers/`、必要なら `powershell/private/providers/` を追加します。

## 既定値はどこで変えますか

`Set-Default` か `config/defaults.json` を使います。
