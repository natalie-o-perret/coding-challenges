import aoc
import day13
import gleam/int
import gleam/io

pub fn main() {
  let assert 24 = day13.solve("0: 3\n1: 2\n4: 4\n6: 4", 1)
  let assert 1 = day13.solve("1: 1", 1)
  io.println("Gleam: " <> int.to_string(day13.solve(aoc.read_input(), 1)))
}
