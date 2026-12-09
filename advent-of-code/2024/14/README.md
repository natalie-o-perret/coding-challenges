# Restroom Redoubt

[Puzzle](https://adventofcode.com/2024/day/14)

Part 2 searches the full 10,403-second torus period for picture alignment.
The score is the number of orthogonally adjacent occupied pairs, minus four
for each overlapping robot. More distinct occupied cells break ties, then
the earliest time wins. Neighbours do not wrap across the picture edges.
This detects the coherent tree rather than letting background robots
determine its bounding box. The puzzle does not define a mathematical tree
predicate, so this is an explicit picture criterion, not a proof for every
arbitrary robot arrangement.

The fixture forms this picture at time 7, with stationary background robots
at opposite edges of the grid:

```text
  #
 ###
#####
  #
```
