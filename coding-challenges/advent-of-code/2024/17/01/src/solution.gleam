import aoc
import day17
import gleam/io

pub fn main() {
  let assert Ok([4, 6, 3, 5, 6, 3, 5, 2, 1, 0]) =
    day17.run([0, 1, 5, 4, 3, 0], 729, 0, 0, 20)
  let assert Ok([4]) =
    day17.run([6, 1, 7, 2, 4, 0, 1, 3, 2, 5, 5, 5], 20, 0, 0, 20)
  let assert Error(Nil) = day17.run([3, 0], 1, 0, 0, 20)
  let assert Ok([1]) = day17.run([3, 3, 0, 5, 4, 3, 6, 0], 1, 0, 0, 20)
  io.println("Gleam: " <> day17.solve(aoc.read_input(), 1))
}
