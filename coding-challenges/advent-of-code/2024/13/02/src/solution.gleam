import aoc
import gleam/int
import gleam/io
import puzzle

pub fn main() {
  puzzle.check()
  let assert 40_000_000_000_009 =
    puzzle.solve(
      "Button A: X+1, Y+0\nButton B: X+0, Y+1\nPrize: X=2, Y=3",
      True,
    )
  io.println("Gleam: " <> int.to_string(puzzle.solve(aoc.read_input(), True)))
}
