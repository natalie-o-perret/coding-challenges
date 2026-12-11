import aoc
import day19
import gleam/int
import gleam/io

pub fn main() {
  let assert 3 = day19.solve("a, aa\n\naaa\nb", 2)
  io.println("Gleam: " <> int.to_string(day19.solve(aoc.read_input(), 2)))
}
