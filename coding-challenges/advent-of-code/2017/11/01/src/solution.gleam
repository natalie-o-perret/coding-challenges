import aoc
import day11
import gleam/int
import gleam/io

pub fn main() {
  let assert 0 = day11.solve("ne,ne,sw,sw", 1)
  let assert 3 = day11.solve("se,sw,se,sw,sw", 1)
  io.println("Gleam: " <> int.to_string(day11.solve(aoc.read_input(), 1)))
}
