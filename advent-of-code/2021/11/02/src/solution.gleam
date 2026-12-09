import aoc
import aoc2021/day11
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day11.solve(input, 2)
}

pub fn main() {
  day11.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
