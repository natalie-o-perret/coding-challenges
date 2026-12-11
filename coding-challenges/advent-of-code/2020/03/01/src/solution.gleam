import aoc
import day03
import gleam/int
import gleam/io

pub fn main() {
  let assert 4 = day03.solve("#..\n###\n###\n###\n###", 1)
  io.println("Gleam: " <> int.to_string(day03.solve(aoc.read_input(), 1)))
}
