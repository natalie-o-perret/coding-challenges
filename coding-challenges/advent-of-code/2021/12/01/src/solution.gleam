import aoc
import aoc2021/day12
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day12.solve(input, 1)
}

pub fn main() {
  day12.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
