import aoc
import aoc2021/day17
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day17.solve(input, 1)
}

pub fn main() {
  day17.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
