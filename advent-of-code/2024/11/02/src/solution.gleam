import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 65_601_038_650_482 = puzzle.solve("125 17", 75)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), 75)))
}
