import aoc
import day12
import gleam/int
import gleam/io

pub fn main() {
  let assert 2 = day12.solve("0 <-> 2\n1 <-> 1\n2 <-> 0", 2)
  let assert 1 = day12.solve("0 <-> 0", 2)
  io.println("Gleam: " <> int.to_string(day12.solve(aoc.read_input(), 2)))
}
