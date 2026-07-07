# Batch Files

このページは、PowerShell コマンドを直接打たずに `.bat` だけで使い始めたい人向けのページです。  
`AiDevToolkit` を `.bat` から使うための建て付けと、用意しているショートカットを説明します。

## このページでわかること

- `.bat` で始めるときに最初に何を実行すればよいか
- なぜ `.bat` を用意するのか
- どの `.bat` をどんな用途で使うのか
- どのコマンドは `.bat` に向いていて、どれは向いていないのか

## `.bat` で始める最短コース

初回セットアップから Claude Code 起動までを `.bat` だけで進める場合は、次の順で実行します。

```bat
bin\setup\install-toolkit.bat
bin\check\get-environment.bat
bin\auth\login-aws-profile-prod2-ba.bat
bin\launch\start-claude-profile-prod2-ba.bat
```

作業の意味:

- `install-toolkit.bat`: 初回導入を行う
- `get-environment.bat`: 現在の既定 profile と model を確認する
- `login-aws-profile-prod2-ba.bat`: `prod2-BA` で AWS 認証を確認する
- `start-claude-profile-prod2-ba.bat`: `prod2-BA` で Claude Code を起動する

既定値をそのまま使う汎用ショートカット:

- `bin\auth\login-aws.bat`
- `bin\launch\start-claude.bat`
- `bin\launch\start-vscode.bat`

別環境で確認したい場合:

- `bin\auth\login-aws-profile-man17.bat`
- `bin\launch\start-claude-profile-man17.bat`
- `bin\auth\login-aws-profile-home-adp-api.bat`
- `bin\launch\start-claude-profile-home-adp-api.bat`
- `bin\auth\login-aws-profile-home-adp-iam.bat`
- `bin\launch\start-claude-profile-home-adp-iam.bat`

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

- `login-aws.bat`
- `login-aws-profile-prod2-ba.bat`
- `login-aws-profile-man17.bat`
- `login-aws-profile-home-adp-api.bat`
- `login-aws-profile-home-adp-iam.bat`

用途:

- AWS 認証確認
- MFA を伴うログイン確認

### `launch/`

- `start-claude.bat`
- `start-claude-profile-prod2-ba.bat`
- `start-claude-profile-home-adp-api.bat`
- `start-claude-profile-home-adp-iam.bat`
- `start-claude-profile-man17.bat`
- `start-claude-model-sonnet5.bat`
- `start-claude-model-sonnet46.bat`
- `start-vscode.bat`
- `start-vscode-profile-prod2-ba.bat`
- `start-vscode-profile-home-adp-api.bat`
- `start-vscode-profile-home-adp-iam.bat`
- `start-vscode-profile-man17.bat`

用途:

- Claude Code 起動
- VS Code 起動
- よく使う環境切り替え込みの起動

命名ルール:

- 既定値を使うものは `start-<tool>.bat` / `login-aws.bat`
- profile を固定するものは `start-<tool>-profile-<alias>.bat`
- model を固定するものは `start-<tool>-model-<alias>.bat`
- AWS 認証を profile 固定で行うものは `login-aws-profile-<alias>.bat`
- `Home-ADP-API` は `.state/bedrock/Home-ADP-API/bedrock-long-term-api-key.csv` を読んで Bedrock API キーを検証します
- `Home-ADP-IAM` は `~/.aws/credentials` の `home-adp-dev` profile（IAM アクセスキー直接方式）で認証します

補足:

- `login-prod2-ba.bat` と `login-man17.bat` は互換用に残しています
- `start-claude-man17.bat` と `start-claude-sonnet46.bat` は互換用に残しています
- 今後は軸が分かる新しい命名を正本として扱います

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

最初の 1 回だけでなく、日常運用でも次のショートカットをよく使います。

```bat
bin\setup\install-toolkit.bat
bin\auth\login-aws-profile-prod2-ba.bat
bin\check\get-environment.bat
bin\launch\start-claude-profile-prod2-ba.bat
bin\launch\start-vscode-profile-prod2-ba.bat
```

## 運用上のおすすめ

- 初回導入は `install-toolkit.bat`
- 作業開始前の認証確認は `login-aws-profile-prod2-ba.bat`
- 状態確認は `get-environment.bat`
- 通常作業開始は `start-claude-profile-prod2-ba.bat` または `start-vscode-profile-prod2-ba.bat`

## 次に読むページ

- コマンド本体の説明: [commands.md](commands.md)
- PowerShell 手順の最短版: [quickstart.md](quickstart.md)
- 初回セットアップの詳細版: [getting-started.md](getting-started.md)
- 日常運用: [commands.md](commands.md)
