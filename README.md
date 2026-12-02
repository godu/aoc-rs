# Advent of Code

Solutions in Rust for every year from 2015 to 2026.

## Structure

```
├── common/                  # Shared utilities (read_input)
├── y2015/ … y2024/          # One crate per year, days 01–25
│   └── src/bin/dayNN.rs
├── y2025/, y2026/           # Days 01–12
│   └── src/bin/dayNN.rs
└── inputs/<year>/dayNN.txt  # Puzzle inputs (gitignored)
```

Every day already has a template in `y<year>/src/bin/dayNN.rs`. To start a day:

1. Fetch your input with `scripts/aoc.sh fetch <year> <day>` (see [Inputs](#inputs)).
2. Fill in `parse`, `part1`, `part2` and the example in `tests`, and remove `#[ignore]`.
3. If the year needs `nom` or `alga`, add `nom.workspace = true` / `alga.workspace = true` to `y<year>/Cargo.toml`.

## Inputs

Inputs are downloaded with [aoc-cli](https://github.com/scarvalhojr/aoc-cli) using your adventofcode.com session cookie.

```bash
cargo install aoc-cli
```

Log in to adventofcode.com, copy the `session` cookie value from the browser's DevTools
(Application → Cookies), and save it to `~/.adventofcode.session`. The cookie lasts about a month.
Never commit it.

```bash
scripts/aoc.sh fetch 2025 2   # -> inputs/2025/day02.txt (skipped if it already exists)
scripts/aoc.sh read 2025 2    # print the puzzle description
```

Inputs are gitignored. Advent of Code asks that they not be redistributed.

## Usage

```bash
# Run a day's solution
cargo run -p y2025 --bin day01

# Test one day / one year / everything
cargo test -p y2025 --bin day01
cargo test -p y2025
cargo test --workspace

# Format and lint
cargo fmt --all
cargo clippy --workspace --all-targets -- -D warnings

# Watch mode (requires: cargo install cargo-watch)
cargo watch -c -x 'test -p y2025 --bin day01'
```

## Zed

`.zed/tasks.json` provides tasks that act on the day file currently open. Open them with
`task: spawn` from the command palette; `task: rerun` repeats the last one.

| Task | Command |
| --- | --- |
| `day: run` | `cargo run --bin dayNN` for the open file |
| `day: run (release)` | same, with `--release` |
| `day: test` | `cargo test --bin dayNN` |
| `day: test (incl. ignored)` | same, with `-- --include-ignored` |
| `day: watch tests` | `cargo watch` on the day's tests (requires cargo-watch) |
| `day: fetch input` | `scripts/aoc.sh fetch` for the open file |
| `day: read puzzle` | `scripts/aoc.sh read` for the open file |
| `workspace: clippy` | `cargo clippy --workspace --all-targets -- -D warnings` |

The ▶ gutter buttons on `main` and `#[test]` functions also work.
