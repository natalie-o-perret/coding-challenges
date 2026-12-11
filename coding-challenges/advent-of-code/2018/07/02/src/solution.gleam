import aoc
import gleam/int
import gleam/io
import steps

pub fn main() {
  steps.checks()
  let assert Ok(#(_, answer)) = steps.solve(aoc.read_input(), 5, 60)
  io.println("Gleam: " <> int.to_string(answer))
}
