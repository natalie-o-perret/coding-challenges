import aoc
import aoc2021/day21
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day21.solve(input, 2)
}

pub fn main() {
  day21.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
