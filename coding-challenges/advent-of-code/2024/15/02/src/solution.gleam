import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 105 = puzzle.solve("#####\n#@O.#\n#####\n\n>>", True)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), True)))
}
