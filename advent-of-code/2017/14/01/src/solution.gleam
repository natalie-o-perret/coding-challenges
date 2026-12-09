import aoc
import day14
import gleam/int
import gleam/io

pub fn main() {
  let assert 8108 = day14.solve("flqrgnkx", 1)
  io.println("Gleam: " <> int.to_string(day14.solve(aoc.read_input(), 1)))
}
