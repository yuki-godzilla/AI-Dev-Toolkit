import json
import os

import boto3

DEFAULT_AWS_PROFILE = "prod2-BA"
DEFAULT_AWS_REGION = "ap-northeast-1"
DEFAULT_ANTHROPIC_MODEL = "global.anthropic.claude-sonnet-5"


def create_bedrock_runtime():
    session = boto3.Session(
        profile_name=os.getenv("AWS_PROFILE", DEFAULT_AWS_PROFILE),
        region_name=os.getenv("AWS_REGION", DEFAULT_AWS_REGION),
    )
    return session.client("bedrock-runtime")


def chat(prompt: str) -> str:
    client = create_bedrock_runtime()
    model_id = os.getenv("ANTHROPIC_MODEL", DEFAULT_ANTHROPIC_MODEL)
    response = client.converse(
        modelId=model_id,
        messages=[
            {
                "role": "user",
                "content": [{"text": prompt}],
            }
        ],
    )
    contents = response.get("output", {}).get("message", {}).get("content", [])
    texts = [item.get("text", "") for item in contents if isinstance(item, dict)]
    return "\n".join(texts) if texts else json.dumps(response, ensure_ascii=False, indent=2, default=str)
