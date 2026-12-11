import aoc
import aoc2021/day02
import gleam/int
import gleam/io

pub fn solve(input: String) -> Int {
  day02.solve(input, 1)
}

pub fn main() {
  day02.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
