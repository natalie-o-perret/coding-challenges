import aoc
import aoc2021/day20
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day20.solve(input, 50)
}

pub fn main() {
  day20.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
