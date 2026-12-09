import aoc
import aoc2021/day16
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day16.solve(input, 1)
}

pub fn main() {
  day16.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
