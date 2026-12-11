# Donut Maze

[Official puzzle](https://adventofcode.com/2019/day/20)

Exterior whitespace identifies outer portals. Corridors stop at portal endpoints so outer entrances can become walls at level 0. AA and ZZ are walls below level 0. Part 2 computes a fixed point of balanced portal excursions, so it has no arbitrary depth limit and also terminates for unreachable exits, returning -1.

Self-checks include the official 23/26 example, a two-level route costing 9 steps and an unreachable route blocked by an outer portal at level 0.
