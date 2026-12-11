import aoc
import day20
import gleam/int
import gleam/io

pub fn main() {
  let assert 1 = day20.solve("S#E.\n....\n....", 20, 2)
  io.println("Gleam: " <> int.to_string(day20.solve(aoc.read_input(), 20, 100)))
}
