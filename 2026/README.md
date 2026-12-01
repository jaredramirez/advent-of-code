# Advent of Code 2026

Written in [Roc](https://roc-lang.org) 0.1.0.

With [devenv](https://devenv.sh) installed, run `devenv shell` (or allow the
`.envrc` with direnv) to get `roc`, `just`, and `watchexec`.

```
just run day1    # run a day once
just dev day1    # re-run on save
just check       # type-check every day
just             # list all commands
```

Each day lives in `src/dayN/main.roc`, next to its puzzle inputs
(`part1_sample.txt`, `part1_full.txt`). Inputs are imported with
`import "part1_sample.txt" as part1_sample : Str`, so they're compiled into
the binary.
