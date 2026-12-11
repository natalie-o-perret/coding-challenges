import aoc
import aoc2021/day04
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day04.solve(input, 1)
}

pub fn main() {
  day04.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
