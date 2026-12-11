import aoc
import aoc2021/day18
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day18.solve(input, 1)
}

pub fn main() {
  day18.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
