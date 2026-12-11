# Day 20: Particle Swarm

[Official puzzle](https://adventofcode.com/2017/day/20).

Part 1 compares the exact eventual Manhattan-distance polynomials.
Part 2 solves integer collision times and removes simultaneous collisions together, including time zero.

Python, F#, C#, Clojure, Go and Gleam use arbitrary-precision integers.
Rust and Zig accept signed 64-bit coordinates and use checked signed 128-bit collision arithmetic.
They fail visibly if a discriminant exceeds that width.
