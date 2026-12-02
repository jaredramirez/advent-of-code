# Advent of Code 2026

Written in [Roc](https://roc-lang.org) 0.1.0.

With [devenv](https://devenv.sh) installed, run `devenv shell` (or allow the
`.envrc` with direnv) to get `roc`, `just`, and `watchexec`.

```
just test 1      # check a day's answers
just dev 1       # re-check on save
just test-all    # check (and type-check) every day
just             # list all commands
```

Each day is a plain file at `src/dayN.roc`, with its puzzle inputs in `src/dayN/`
(`sample.txt`, `full.txt`). Inputs are imported with
`import "./dayN/sample.txt" as sample : Str`, and the answers are asserted with
top-level `expect`s, run by `roc test`. There is no app or platform.

`roc check` doesn't work on these files (with no header and no type, Roc treats
them as apps missing `main!`), but `roc test` type-checks them anyway.

To start a new day, copy `src/day1.roc` to `src/dayN.roc`, point its two input
imports at `./dayN/`, and add `src/dayN/sample.txt` and `src/dayN/full.txt`.
