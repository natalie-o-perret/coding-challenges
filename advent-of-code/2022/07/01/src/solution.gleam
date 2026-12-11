import aoc
import aoc2022/day07
import gleam/io

pub fn main() {
  day07.self_test(1)
  io.println("Gleam: " <> day07.solve(aoc.read_input(), 1))
}
