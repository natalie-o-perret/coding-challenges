import aoc
import aoc2021/day19
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day19.solve(input, 1)
}

pub fn main() {
  day19.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
