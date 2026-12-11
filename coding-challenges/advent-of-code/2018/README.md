# Advent of Code 2018

[Official puzzles](https://adventofcode.com/2018).
Days 01-24 have two computational parts each.
Day 25 has one.

Each part reads `../input.txt` from its own directory.
Its `run_all.sh` uses the shared native runner.
`examples.json` contains public examples and synthetic regression cases, not personal inputs.

## Exactness notes

- Day 10 checks all position-line crossings, chooses the earliest minimum bounding-box area, and renders the occupied cells as `#`.
  It does not stop at the first local minimum or impose a simulation cutoff.
- Day 12 skips only after an exact translated shape repeats.
  Day 18 uses the complete grid state.
- Day 15 breaks movement, attack and turn ties in reading order.
  Its no-casualty search includes the original attack power of 3.
- Days 16, 19 and 21 share the native device helpers.
  Day 16 requires a unique opcode bijection.
  VM accelerators match complete instruction blocks, register roles and jumps before replacing a loop.
  Other blocks are interpreted normally.
- Day 21 validates an isolated register-zero `eqrr` halt check and its unconditional true exit.
  Its false continuation must repeat a complete VM checkpoint state.
  Both answers wait for that cycle proof.
  Repeated comparison values alone are not a cycle proof.
  Other VM goal programs are unsupported.
- Day 20 retains every branch endpoint.
  Day 22 searches the unbounded non-negative cave in position/tool states.
- Day 23 uses exact cube branch-and-bound, ordered by coverage before distance from the origin.
- Day 24 detects stalemates and checks boosts in increasing order.
  Winning is not assumed to be monotonic in the boost.

The examples include translated and non-trivial cycles, late and non-convex alignments,
VM loop mutations, repeated halt candidates, cave detours, and non-monotonic battle boosts.
