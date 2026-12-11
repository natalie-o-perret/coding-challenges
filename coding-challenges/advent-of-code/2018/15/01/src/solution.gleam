import aoc
import combat
import gleam/int
import gleam/io

pub fn main() {
  combat.check()
  io.println("Gleam: " <> int.to_string(combat.solve(aoc.read_input(), False)))
}
