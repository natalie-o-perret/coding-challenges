import aoc
import aoc2021/day24
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day24.solve(input, 1)
}

pub fn main() {
  day24.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
