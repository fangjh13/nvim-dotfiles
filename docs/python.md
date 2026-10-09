# Python Project Setup

## Venv

If the project has a virtual environment, use `,vs` or `:VenvSelect` from a
Python buffer to select it

## Customize one project

Put tool settings in the project's `pyproject.toml`, for example:

```toml
[tool.pyright]
typeCheckingMode = "basic"

[tool.ruff]
line-length = 100

[tool.ruff.lint]
extend-select = ["B"]
ignore = ["E402"]
```

This enables basic Pyright type checking for the project, sets Ruff's target
line length to 100, enables Bugbear rules, and ignores `E402` for project Ruff
checks. Pyright also supports `pyrightconfig.json`; Ruff also supports
`ruff.toml` and `.ruff.toml`.
