import aoc
import aoc2022/day23
import gleam/io

pub fn main() {
  day23.self_test(1)
  io.println("Gleam: " <> day23.solve(aoc.read_input(), 1))
}
