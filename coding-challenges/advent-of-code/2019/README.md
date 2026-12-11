# Advent of Code 2019

[Official calendar](https://adventofcode.com/2019)

Each computational part has native Python, F#, C#, Clojure, Rust, Zig, Go and Gleam entrypoints. `examples.json` contains synthetic inputs and public examples, not personal puzzle inputs.

The year-local Intcode helpers share sparse memory, queued input and resumable output, blocked and halted events. Copying a VM also copies its pending input. Invalid instructions, write modes and negative addresses fail visibly. The bounded runner additionally returns `Running`, which lets day 25 reject non-terminating item traps in disposable snapshots.

Fixed-width VM variants use signed 64-bit words and checked arithmetic. Sparse memory has no fixed allocation or puzzle-specific address limit.

The VM self-checks cover relative addressing, sparse addresses, a quine, large multiplication, blocking, resuming, independent copies and repeated halts. Run the F# entrypoints with `dotnet fsi --define:DEBUG solution.fsx` to enable their assertions. Zig uses the year module supplied by the shared runner and `ReleaseSafe` for both modules.

Day 25 automatically explores rooms, tests item safety and searches inventory subsets. It caps silent computation and response size for trap detection. These limits can be raised for a larger adventure. The final part 2 is ceremonial and has no solver.

The general FFT path and exact full-cell tractor-beam search can be slow on large inputs. The beam search makes a quadratic number of probes in the search radius, without assuming convexity or monotonicity. Real-input runtimes have not been benchmarked.
