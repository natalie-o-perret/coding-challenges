import aoc
import aoc2021/day22
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day22.solve(input, 2)
}

pub fn main() {
  day22.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
