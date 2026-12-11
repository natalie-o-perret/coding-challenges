import aoc
import day03
import gleam/int
import gleam/io

pub fn main() {
  let assert 512 = day03.solve("#..\n###\n###\n###\n###", 2)
  io.println("Gleam: " <> int.to_string(day03.solve(aoc.read_input(), 2)))
}
