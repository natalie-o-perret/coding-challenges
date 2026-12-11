import aoc
import day22
import gleam/int
import gleam/io

pub fn main() {
  let assert 23 = day22.solve("1\n2\n3\n2024", 2)
  io.println("Gleam: " <> int.to_string(day22.solve(aoc.read_input(), 2)))
}
