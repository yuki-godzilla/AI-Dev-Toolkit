# Contributing

## Development Principles

- provider、profile、model の値は PowerShell へ直書きせず `config/*.json` で管理する
- 互換性は PowerShell 7 を基準に保つ
- 変更時は `tests/powershell` と `tests/python` のテストを更新する
- 将来 provider を追加しても公開コマンドのインターフェースを変えない

## Local Validation

```powershell
pwsh -File .\tests\powershell\smoke-tests.ps1
python .\tests\python\test_config.py
```
