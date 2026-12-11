# Advent of Code 2025

Status: complete, including the day 9 exterior-neck containment regression fix.

12 days, 23 computational parts, eight native languages per part.
The final star is ceremonial, so day 12 has no part 2 solver.
Personal inputs and puzzle descriptions are not included.

## Specification sources

The official pages define each puzzle's input and part 1 rules:

| Day | Official puzzle |
| --- | --- |
| 01 | [Secret Entrance](https://adventofcode.com/2025/day/1) |
| 02 | [Gift Shop](https://adventofcode.com/2025/day/2) |
| 03 | [Lobby](https://adventofcode.com/2025/day/3) |
| 04 | [Printing Department](https://adventofcode.com/2025/day/4) |
| 05 | [Cafeteria](https://adventofcode.com/2025/day/5) |
| 06 | [Trash Compactor](https://adventofcode.com/2025/day/6) |
| 07 | [Laboratories](https://adventofcode.com/2025/day/7) |
| 08 | [Playground](https://adventofcode.com/2025/day/8) |
| 09 | [Movie Theater](https://adventofcode.com/2025/day/9) |
| 10 | [Factory](https://adventofcode.com/2025/day/10) |
| 11 | [Reactor](https://adventofcode.com/2025/day/11) |
| 12 | [Christmas Tree Farm](https://adventofcode.com/2025/day/12) |

Public explanations were used to confirm part 2 semantics hidden by login:

- [Notes on Advent of Code 2025](https://vladris.com/blog/2026/01/02/notes-on-advent-of-code-2025.html)
- [Advent of Code 2025](https://mmapped.blog/posts/46-aoc-2025)
- [Day 8 explanation](https://notes.hamatti.org/Technology/Advent-of-Code/2025/Day-8)

These are specification references, not sources of copied solver code.

## Important distinctions

- Day 1 part 2 counts zero visits during rotations, including complete turns.
- Day 2 part 2 accepts any repeating digit block used at least twice.
- Day 3 part 2 selects exactly 12 digits without changing their order.
- Day 4 part 2 continues removals until no more rolls are accessible.
- Day 5 part 2 counts the inclusive union of the fresh ranges.
- Day 6 part 2 preserves spaces and reads numbers down digit columns.
- Day 7 part 2 counts timelines, not just distinct beam positions.
- Day 8 part 1 considers 1000 pairs, including pairs already in a circuit.
  Part 2 uses the x coordinates of the edge that first connects everything.
- Day 9 counts tiles inclusively and part 2 restricts rectangles to the filled polygon.
- Day 10 minimises button presses with parity for lights and nonnegative integers for counters.
- Day 11 part 2 requires both `dac` and `fft`, in either order.
- Day 12 permits rotations and reflections, and only occupied shape cells block other presents.

## Exact rectangle containment

Day 9 marks boundary tiles explicitly, then fills compressed rows by scanline parity.
Vertical crossings include their lower endpoint and exclude their upper endpoint.
This keeps exterior pockets outside even when their continuous exit lies between adjacent integer columns.
Prefix sums count outside tile classes, not reachability through neighbouring integer tiles.

## Exact button minima

For day 10, every nonnegative press vector has the form `x = s + 2y`, where `s` is a button subset.
Part 2 considers every subset with the target's parity and no excess in any counter.
It minimises `presses(s) + 2 * minimum((target - sum(s)) / 2)` with memoisation.
No floating-point rounding is involved.

## Exact packing

Day 12 rejects excess occupied area and accepts a construction using disjoint bounding squares.
All remaining regions use exhaustive packing with memoisation.
At the first undecided cell, the search either places a present covering it or leaves it empty.
This covers every arrangement without treating area as sufficient.
The region is rotated to put the shorter side across the search frontier.
The fallback is exponential in the worst case, as expected for general polyomino packing.

## Checked bounds

- Day 1 distances are nonnegative signed-64-bit values. Fixed-width totals are checked.
- Day 2 IDs are positive, have no leading zeroes and contain at most 18 digits.
- Day 3 fixed-width totals use checked signed-64-bit arithmetic.
- Day 5 Rust and Zig accept u64 IDs and use u128 range lengths.
- Days 6, 7 and 11 Rust and Zig use checked u128 answers. Other languages use arbitrary-precision integers.
- Day 8 accepts 2..3000 boxes with coordinates in `[-10^9, 10^9]` and uses quadratic edge storage.
  Part 1 requires at least 1000 available pairs, rather than silently using sample rules.
- Day 9 accepts 2..2000 distinct red points with coordinates in `[0, 10^9]`.
  Part 2 requires a simple orthogonal polygon and at most 4,000,000 compressed cells.
- Day 10 accepts up to 10000 machines, 60 counters, 20 buttons per machine and targets up to `10^9`.
  Subset preprocessing is exponential in the number of buttons.

Native allocation and recursion limits still apply.
Zig file-size limits are 1 MiB for day 9 and 16 MiB for days 5-8 and 10.
Day 12 has no fixed 64-cell board limit, but difficult fallback searches can be expensive.
