import aoc
import aoc2021/day25
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day25.solve(input)
}

pub fn main() {
  day25.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
