import aoc
import aoc2021/day09
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day09.solve(input, 2)
}

pub fn main() {
  day09.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
