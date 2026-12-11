import aoc
import aoc2023
import gleam/int
import gleam/io

fn solve(source: String) -> Int {
  aoc2023.solve(15, 1, source)
}

pub fn main() {
  aoc2023.check(15, 1)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
