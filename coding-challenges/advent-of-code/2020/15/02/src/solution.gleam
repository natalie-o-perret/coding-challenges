import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  io.println(
    "Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), 30_000_000)),
  )
}
