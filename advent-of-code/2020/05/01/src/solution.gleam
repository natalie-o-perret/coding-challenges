import aoc
import day05
import gleam/int
import gleam/io

pub fn main() {
  let assert 820 = day05.solve("BFFFBBFRRR\nFFFBBBFRRR\nBBFFBBFRLL", 1)
  io.println("Gleam: " <> int.to_string(day05.solve(aoc.read_input(), 1)))
}
