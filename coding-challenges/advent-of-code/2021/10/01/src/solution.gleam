import aoc
import aoc2021/day10
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day10.solve(input, 1)
}

pub fn main() {
  day10.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
