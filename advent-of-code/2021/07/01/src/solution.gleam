import aoc
import aoc2021/day07
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day07.solve(input, 1)
}

pub fn main() {
  day07.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
