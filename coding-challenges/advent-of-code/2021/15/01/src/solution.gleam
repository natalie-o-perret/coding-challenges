import aoc
import aoc2021/day15
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day15.solve(input, 1)
}

pub fn main() {
  day15.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
