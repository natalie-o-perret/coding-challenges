# Day 16: Chronal Classification

[Puzzle](https://adventofcode.com/2018/day/16)

Part 1 counts samples matching at least three device operations.
Part 2 intersects each numeric opcode's candidate operations, then searches for
exactly one complete bijection. Inconsistent and ambiguous mappings are errors,
including when ambiguity concerns an opcode not used by the final program.
The official single-sample example is sufficient for part 1, not part 2.
