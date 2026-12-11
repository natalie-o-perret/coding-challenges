import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 0 = puzzle.cost(#(2, 2, 4, 4, 3, 3), -1)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), False)))
}
