# simple-bash-prompt

A small two-line Bash prompt that shows the current time and working
directory, with an optional git branch and colors loaded from a TOML file.

Copy `.bashrc` and `prompt.sh` into place, then source the entry file:

```bash
. ./.bashrc
```

Defaults live in `config.toml`; set `SIMPLE_PROMPT_CONFIG` to use another file.
