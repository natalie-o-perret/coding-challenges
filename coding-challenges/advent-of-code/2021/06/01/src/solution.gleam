import aoc
import aoc2021/day06
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day06.solve(input, 80)
}

pub fn main() {
  day06.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
