# Day 21: Chronal Conversion

[Puzzle](https://adventofcode.com/2018/day/21)

The device interpreter validates the halting-check family: one `eqrr` reads
register zero, its result controls the next instruction-pointer branch, and
the true branch halts directly or through unconditional `seti` jumps.
No other instruction may read or write register zero. The false continuation
must run forever and revisit a complete comparison state. Both parts verify this
input-family condition by running to the cycle, retaining the first candidate
for part 1 and the last first-seen candidate for part 2.
Both reject a finite false continuation. This is not a solver for arbitrary
programs whose halting behaviour also depends on other exits.

Part 2 tracks complete register states at the comparison, not repeated candidate
values. Only nonnegative candidates count. A matched division loop is replaced
with its exact register transition. All other code runs through the interpreter.
Time and memory depend on the complete-state period. An unbounded nonrepeating
program has no finite cycle-detection guarantee.
