import aoc
import aoc2021/day14
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day14.solve(input, 10)
}

pub fn main() {
  day14.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
