import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 7 = puzzle.solve("p=0,0 v=1,0\np=15,0 v=-1,0", True, 101, 103)
  io.println(
    "Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), True, 101, 103)),
  )
}
