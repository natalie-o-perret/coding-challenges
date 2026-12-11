import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 103 = puzzle.solve("#####\n#@O.#\n#####\n\n>", False)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), False)))
}
