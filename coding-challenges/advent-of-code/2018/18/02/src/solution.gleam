import aoc
import gleam/int
import gleam/io
import puzzle

pub fn solve(source: String) -> Int {
  puzzle.solve(source, 1_000_000_000)
}

pub fn main() {
  puzzle.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
