import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 2 = puzzle.solve("1000", 1)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), 25)))
}
