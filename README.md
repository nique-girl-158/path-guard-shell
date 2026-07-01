# path-guard-shell

A small PATH cleanup helper for a personal shell profile. I wrote it while learning how duplicated PATH entries pile up after nested shells and how hard it is to spot missing directories.

## What it does

- Splits PATH on `:` and removes repeated directories while keeping the first occurrence.
- Warns when a directory in PATH does not exist, without deleting it automatically.
- Prints a clean `export PATH=...` line so the change is visible before you apply it.
- Reads defaults from `config/path_guard.json`.
- Leaves the current shell untouched unless you source the profile snippet.

## Usage

Run the guard against the current PATH:

```sh
./path_guard.sh
```

Apply the cleaned value in the current shell:

```sh
eval "$(./path_guard.sh --export)"
```

Use a different PATH during a test:

```sh
PATH="/usr/bin:/usr/bin:/missing" ./path_guard.sh --check
```

## Profile snippet

The `profile_snippet.sh` file shows the smallest useful integration. Source it from `.profile` after adjusting the path to this repository.

## Edge cases

- Empty PATH segments are ignored.
- Relative directories are kept but not checked.
- Missing directories produce warnings on stderr and a non-zero exit code in `--check` mode.
- Duplicate entries are compared as exact strings, so trailing slashes matter.

## Tests

```sh
bash tests/run_tests.sh
```

The tests use temporary directories and do not modify your login environment.

## Limits

This is a learning project, not a full shell configuration framework. It does not rewrite `.profile` for you.
