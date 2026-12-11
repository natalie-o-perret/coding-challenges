import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 3 = puzzle.solve("#####\n#S.E#\n#####", True)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), True)))
}
