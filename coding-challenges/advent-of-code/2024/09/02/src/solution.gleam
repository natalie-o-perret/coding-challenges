import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 2858 = puzzle.solve("2333133121414131402", True)
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), True)))
}
