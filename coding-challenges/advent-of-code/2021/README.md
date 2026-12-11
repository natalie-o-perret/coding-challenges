# Advent of Code 2021

[Official calendar](https://adventofcode.com/2021).

Days 1-24 have both parts in Python, F#, C#, Clojure, Rust, Zig, Go and Gleam. Day 25 has its computational part 1 only: 49 parts and 392 native entrypoints.

Put your input in `DD/input.txt`, then run `DD/PP/run_all.sh`. Pass language names to select a subset, for example `01/01/run_all.sh python go`. Inputs are not included.

The two parts share native, year-local algorithms. Python helpers are in `python/`, Go in `golang/`, F# in `fsharp/`, C# in `csharp/`, Clojure in `clojure/`, and Gleam in `gleam/`. Rust uses `rust.rs` and Zig uses `common.zig`. No solver calls another language.

`examples.json` covers every computational part. Every entrypoint also runs small assertions before reading its input. Python and Go have additional oracle tests for scanner rotations, trajectories, image backgrounds and signed cuboids.

## Explicit guards and limits

- Day 12 rejects productive big-cave cycles, which give infinitely many paths. Dead-end cycles do not affect the finite result.
- Day 17 supports all target quadrants. It rejects targets with infinitely many hitting velocities and unbounded height, rather than applying a guessed search cap.
- Day 20 tracks the infinite background explicitly and rejects an infinite final lit-pixel count.
- Day 24 checks MONAD block structure before deriving digit constraints and verifies the result with the ALU. Other programs use exact register-state search, which can need exponential time and memory.
- Day 25 rejects repeating moving states instead of waiting forever.
- Rust and Zig parse 64-bit coordinates and use checked 128-bit totals and ALU registers. Their binary reports are limited to 63 bits, cave masks to 128 small caves, and snailfish depth to `u16`.
- F# and C# accept signed 32-bit target coordinates for day 17, with checked 64-bit motion and arbitrary-precision height arithmetic.
- Other fixed-width bounds fail visibly rather than wrapping. Very large coordinate ranges or arbitrary non-MONAD ALU programs can exceed practical runtime or memory.
