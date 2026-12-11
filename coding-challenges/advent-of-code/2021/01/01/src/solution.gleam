import aoc
import aoc2021/day01
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day01.solve(input, 1)
}

pub fn main() {
  day01.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
