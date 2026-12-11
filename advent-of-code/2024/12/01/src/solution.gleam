import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 4 = puzzle.solve("A", False)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), False)))
}
