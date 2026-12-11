# Advent of Code 2016

[Official puzzles](https://adventofcode.com/2016)

Days 01-25 have native Python, F#, C#, Clojure, Rust, Zig, Go and Gleam solvers.
Day 25 has one computational part. Its final star is ceremonial.
Each part reads `../input.txt` from its own directory. Personal inputs are not included.

`examples.json` supplies shared CLI fixtures for all 49 computational parts.
Day 05 password searches and day 14 stretched hashing are marked slow.
Day 08 part 2 renders the full display with `#` and `.`.

## Shared primitives

`common/` contains MD5 and the assembunny VM used by days 12, 23 and 25.
The Gleam VM lives in the year-local `gleam/` package.
Zig uses the shared runner's `year` module from `common.zig`.

Assembunny optimisations recognise the current instructions and validate positive, independent loop counters before skipping any work.
Clock detection accepts only a repeated full VM state with at least one intervening output.
It also tracks the next expected bit and rejects nonproductive cycles.
There is no finite-prefix acceptance or arbitrary instruction cutoff.
As with general program analysis, a candidate that runs forever without repeating its state can keep the clock search running.

Day 11 canonicalises element pairs during BFS.
Day 16 computes checksum block parity without materialising the large dragon disk.
Day 22 validates the capacity invariants before using a sliding-state search, with a full capacity-aware state search otherwise.

## Native checks

Run checks in a copied sandbox with synthetic parent inputs.
F# requires `dotnet fsi --define:DEBUG solution.fsx` to execute assertions.
Zig requires ReleaseSafe for both the root and shared year module.
Go requires the repository's Go 1.27 toolchain.
Use `ERL_FLAGS="+S 2:2"`, a private Zig cache, and the slot-0 lock when checking alongside other years.
