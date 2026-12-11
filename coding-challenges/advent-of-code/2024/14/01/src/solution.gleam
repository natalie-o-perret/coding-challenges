import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 0 = puzzle.solve("p=0,0 v=0,0", False, 101, 103)
  io.println(
    "Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), False, 101, 103)),
  )
}
