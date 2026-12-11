import aoc
import aoc2022/day21
import gleam/io

pub fn main() {
  day21.self_test(1)
  io.println("Gleam: " <> day21.solve(aoc.read_input(), 1))
}
