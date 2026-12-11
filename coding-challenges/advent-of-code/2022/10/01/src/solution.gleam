import aoc
import aoc2022/day10
import gleam/io

pub fn main() {
  day10.self_test(1)
  io.println("Gleam: " <> day10.solve(aoc.read_input(), 1))
}
