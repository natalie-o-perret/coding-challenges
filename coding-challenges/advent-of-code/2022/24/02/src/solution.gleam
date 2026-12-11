import aoc
import aoc2022/day24
import gleam/io

pub fn main() {
  day24.self_test(2)
  io.println("Gleam: " <> day24.solve(aoc.read_input(), 2))
}
