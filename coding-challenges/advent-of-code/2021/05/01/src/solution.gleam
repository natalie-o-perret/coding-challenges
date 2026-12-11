import aoc
import aoc2021/day05
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day05.solve(input, 1)
}

pub fn main() {
  day05.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
