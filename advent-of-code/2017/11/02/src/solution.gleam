import aoc
import day11
import gleam/int
import gleam/io

pub fn main() {
  let assert 2 = day11.solve("ne,ne,sw,sw", 2)
  let assert 3 = day11.solve("ne,ne,ne", 2)
  io.println("Gleam: " <> int.to_string(day11.solve(aoc.read_input(), 2)))
}
