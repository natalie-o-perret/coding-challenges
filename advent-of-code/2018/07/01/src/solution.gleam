import aoc
import gleam/io
import steps

pub fn main() {
  steps.checks()
  let assert Ok(#(answer, _)) = steps.solve(aoc.read_input(), 1, 0)
  io.println("Gleam: " <> answer)
}
