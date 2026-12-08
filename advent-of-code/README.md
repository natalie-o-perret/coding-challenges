# Advent of Code

Small, standalone solutions with example assertions, organised as `year/day/part`.
Each part reads `../input.txt` and prints its language and answer.

## Coverage

The target is every puzzle from 2015 through 2025 in all eight languages.
Work is being added in tested batches, not placeholder files.

| Puzzles | Status |
| --- | --- |
| 2015 days 1-25 | Implemented: 49 computational parts, all eight languages |
| 2016-2024 | Pending |
| 2025 days 1-12 | Pending |

## Run

Put your input in the day's `input.txt`, then run from the repository root:

```sh
bash advent-of-code/2015/01/01/run_all.sh
```

Or pick languages:

```sh
bash advent-of-code/2015/01/01/run_all.sh python gleam
```

Available names: `fsharp`, `csharp`, `python`, `clojure`, `rust`, `zig`, `go`, `gleam`.
Missing tools and failed assertions stop the runner rather than being silently skipped.
F# scripts run with `DEBUG` defined so their `assert` checks actually execute.

Toolchains used here: .NET 10, Python 3, Clojure 1.12, Rust, Zig 0.16, Go 1.27,
Gleam 1.18 and Erlang/OTP. C# uses .NET's file-based apps, not `dotnet-script`.
Rust's MD5 and JSON solutions use Cargo. JSON dependencies for Clojure and Gleam
are declared beside their solutions.
Gleam uses a small local package for file IO and Erlang's MD5 implementation.
Puzzle algorithms stay in Gleam.

Day 25 has one computational part. Its final star doesn't need another solver.

Go's shared input parser uses Go 1.27 generic methods. Older compilers fail rather
than automatically downloading another toolchain. On Nix:

```sh
nix shell nixpkgs#go_1_27 --command bash advent-of-code/2015/01/01/run_all.sh go
```

## Check

The shared examples run every native implementation in a temporary copy.
They never overwrite personal inputs, and a missing implementation is a failure.

```sh
python3 -m unittest discover -s advent-of-code -p test_runner.py
python3 advent-of-code/test_solutions.py
python3 advent-of-code/test_solutions.py --language go gleam --day 1 2 3
python3 advent-of-code/test_solutions.py --slow
```

The default includes a cheap MD5 example. `--slow` also mines the full day 4 example.
Run the checks inside `nix shell nixpkgs#go_1_27` if your normal Go is older.

New personal inputs are ignored by Git. Puzzle descriptions and new puzzle inputs
aren't redistributed. Follow the links on [Advent of Code](https://adventofcode.com/events)
for the puzzles.
