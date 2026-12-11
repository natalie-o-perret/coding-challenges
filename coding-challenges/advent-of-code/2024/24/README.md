# Day 24: Crossed Wires

[Official puzzle](https://adventofcode.com/2024/day/24)

Part 1 evaluates the circuit in dependency order and rejects unresolved cycles.

Part 2 indexes gates by operation and unordered inputs. It reconstructs the ripple recurrence, backtracking over possible output-label swaps when a sum or carry does not match. Earlier matching stages remain alternatives, so two wrong labels that happen to name another gate do not make a greedy repair permanent. Each label can be swapped only once, and the CLI requires exactly four pairs.

A completed trace checks every sum bit and the final carry against the full-adder recurrence. This proves addition for every combination of input bits, rather than only testing a few input values. The code validates contiguous, equally padded `x`, `y` and `z` names and unique gate expressions. It reports an error if no ripple-adder repair exists.

The embedded tests construct a four-bit adder, repair four synthetic disjoint pairs, and check all 256 input combinations. The extra Python regression test checks every single-pair corruption and a case where two swapped inputs initially resemble a different stage.

Rust and Zig part 1 use checked 128-bit outputs and reject larger circuits. Other native versions use their platform's arbitrary-precision integers.

Repair is exhaustive and can take longer on ambiguous or adversarial circuits. A reversed-order 45-bit synthetic adder with four distant swaps repairs in about three seconds in Python on the validation host.
