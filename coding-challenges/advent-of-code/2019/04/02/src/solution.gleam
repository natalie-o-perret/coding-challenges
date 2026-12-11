import aoc
import gleam/io
import puzzle

pub fn main() {
  let assert True = puzzle.check()
  io.println("Gleam: " <> puzzle.solve(aoc.read_input(), 2))
}
