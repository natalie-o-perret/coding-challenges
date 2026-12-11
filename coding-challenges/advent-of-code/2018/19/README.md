# Day 19: Go With The Flow

[Puzzle](https://adventofcode.com/2018/day/19)

Both parts execute the parsed program, with register zero initially 0 or 1.
The shared device matches all 15 instructions of a divisor loop, including
register separation and exact jumps, before replacing it with a divisor sum.
The replacement preserves every register and resumes the remaining program.
Unmatched or modified loops use ordinary instruction execution.

The exact fallback can be slow for large unrecognised loops. Fixed-width
implementations use checked signed 64-bit arithmetic and reject overflow.
