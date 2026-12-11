import aoc
import day15
import gleam/int
import gleam/io

pub fn main() {
  let assert 1 = day15.judge(65, 8921, 5, 1, 1)
  let assert 1 = day15.judge(65, 8921, 1056, 4, 8)
  io.println("Gleam: " <> int.to_string(day15.solve(aoc.read_input(), 2)))
}
