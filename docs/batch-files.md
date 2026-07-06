# Batch Files

このページでは、`AiDevToolkit` を `.bat` から使うための建て付けと、用意しているショートカットを説明します。

## このページでわかること

- なぜ `.bat` を用意するのか
- どの `.bat` をどんな用途で使うのか
- どのコマンドは `.bat` に向いていて、どれは向いていないのか

## 方針

このプロジェクトでは、PowerShell モジュールを本体とし、`.bat` はその薄いランチャーとして扱います。

つまり:

- ロジックは `AiDevToolkit` モジュールに集約する
- `.bat` は `pwsh` を起動して公開コマンドを呼ぶだけにする
- profile や model の定義は引き続き `config/` の JSON で管理する

この構成にすると、PowerShell 実装と `.bat` 実装で処理が二重化しません。

## ディレクトリ構成

```text
bin/
├── _run_pwsh.bat
├── setup/
├── auth/
├── launch/
└── check/
```

## 共通ランナー

`bin/_run_pwsh.bat`

役割:

- `pwsh` の存在確認
- `AiDevToolkit` モジュールの読み込み
- 指定した PowerShell コマンドの実行

## 役割別バッチ

### `setup/`

- `install-toolkit.bat`
- `uninstall-toolkit.bat`

用途:

- 初回導入
- アンインストール

### `auth/`

- `login-prod2-ba.bat`
- `login-man17.bat`

用途:

- AWS 認証確認
- MFA を伴うログイン確認

### `launch/`

- `start-claude.bat`
- `start-claude-man17.bat`
- `start-claude-sonnet46.bat`
- `start-vscode.bat`

用途:

- Claude Code 起動
- VS Code 起動
- よく使う環境切り替え込みの起動

### `check/`

- `get-environment.bat`
- `get-profiles.bat`
- `get-models.bat`
- `test-bedrock.bat`

用途:

- 現在値確認
- 利用可能な profile / model の確認
- Bedrock 接続確認

## どのコマンドを `.bat` にしていないか

次のコマンドは、今回は `.bat` の主役にはしていません。

- `Use-AwsProfile`
- `Use-Model`
- `Set-Environment`

理由:

- これらは「現在の PowerShell セッションの状態を変える」コマンドです
- `.bat` から起動した別プロセスの PowerShell で実行しても、親のシェル状態には戻りません

そのため、`.bat` にするなら「状態を変えるだけ」ではなく、「その状態でそのまま起動する」形に寄せるほうが実用的です。

例:

- `Use-Model haiku45` より `Start-Claude -Model haiku45`

## 使い方

例:

```bat
bin\setup\install-toolkit.bat
bin\auth\login-prod2-ba.bat
bin\check\get-environment.bat
bin\launch\start-claude.bat
bin\launch\start-vscode.bat
```

## 運用上のおすすめ

- 初回導入は `install-toolkit.bat`
- 作業開始前の認証確認は `login-prod2-ba.bat`
- 状態確認は `get-environment.bat`
- 通常作業開始は `start-claude.bat` または `start-vscode.bat`

## 次に読むページ

- コマンド本体の説明: [commands.md](commands.md)
- 初回セットアップ: [getting-started.md](getting-started.md)
- 日常運用: [runbook.md](runbook.md)
