import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]


def load_json(relative_path: str):
    return json.loads((ROOT / relative_path).read_text(encoding="utf-8"))


def test_defaults_exist():
    defaults = load_json("config/defaults.json")
    assert defaults["provider"] == "bedrock"
    assert defaults["profile"] == "prod2-BA"
    assert defaults["model"] == "sonnet5"


def test_profile_aliases_exist():
    profiles = load_json("config/profiles/aws.json")
    for alias in ("prod2-BA", "man17", "Home-ADP-API", "Home-ADP-IAM"):
        assert alias in profiles
        assert profiles[alias]["region"] == "ap-northeast-1"
    assert profiles["Home-ADP-API"]["authMode"] == "bedrock-api-key"
    assert profiles["Home-ADP-API"]["apiKeyCsvPath"].endswith("bedrock-long-term-api-key.csv")
    assert profiles["Home-ADP-IAM"]["authMode"] == "direct"
    assert profiles["Home-ADP-IAM"]["profile"] == "home-adp-dev"


def test_default_model_alias_resolves():
    defaults = load_json("config/defaults.json")
    models = load_json(f"config/models/{defaults['provider']}.json")
    assert defaults["model"] in models


if __name__ == "__main__":
    test_defaults_exist()
    test_profile_aliases_exist()
    test_default_model_alias_resolves()
    print("Python config tests passed.")
