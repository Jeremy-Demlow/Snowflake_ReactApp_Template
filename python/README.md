# Python

Python code for this project.

## Setup
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Folder Convention
```
python/
├── src/              # Application source code
├── tests/            # pytest test files
├── requirements.txt  # Dependencies
└── config.py         # Configuration (no secrets!)
```

## Rules
- Use snake_case for files and functions
- Type hints on all public functions
- Snowflake connections: use `SNOWFLAKE_CONNECTION_NAME` env var
- No hardcoded credentials — ever
