import aoc
import day22
import gleam/int
import gleam/io

pub fn main() {
  let assert 15_887_950 = day22.step(123)
  let assert 37_327_623 = day22.solve("1\n10\n100\n2024", 1)
  io.println("Gleam: " <> int.to_string(day22.solve(aoc.read_input(), 1)))
}
