import aoc
import aoc2021/day08
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day08.solve(input, 1)
}

pub fn main() {
  day08.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
