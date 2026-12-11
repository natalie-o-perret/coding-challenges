import aoc
import day17
import gleam/io

pub fn main() {
  let assert 3 = day17.loop_shift([0, 3, 5, 4, 3, 0])
  let assert 0 = day17.loop_shift([1, 0, 0, 3, 5, 4, 3, 0])
  let assert 117_440 = day17.quine([0, 3, 5, 4, 3, 0], 0, 0)
  io.println("Gleam: " <> day17.solve(aoc.read_input(), 2))
}
