import aoc
import aoc2021/day13
import gleam/io

pub fn solve(input: String) -> String {
  day13.solve(input, 2)
}

pub fn main() {
  day13.check()
  io.println("Gleam: " <> solve(aoc.read_input()))
}
