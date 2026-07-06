# Architecture

```mermaid
flowchart TD
    VSCode[VS Code]
    Claude[Claude Code]
    Env[Environment Variables]
    Profile[AWS CLI Profile]
    Role[AssumeRole]
    Bedrock[Amazon Bedrock]
    Model[Claude]

    VSCode --> Claude
    Claude --> Env
    Env --> Profile
    Profile --> Role
    Role --> Bedrock
    Bedrock --> Model
```
