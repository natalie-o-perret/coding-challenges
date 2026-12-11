import aoc
import aoc2022/day23
import gleam/io

pub fn main() {
  day23.self_test(2)
  io.println("Gleam: " <> day23.solve(aoc.read_input(), 2))
}
