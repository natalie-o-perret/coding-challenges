import aoc
import aoc2022/day02
import gleam/io

pub fn main() {
  day02.self_test(1)
  io.println("Gleam: " <> day02.solve(aoc.read_input(), 1))
}
