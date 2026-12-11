import aoc
import aoc2021/day03
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day03.solve(input, 2)
}

pub fn main() {
  day03.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
