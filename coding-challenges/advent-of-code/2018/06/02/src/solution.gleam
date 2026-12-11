import aoc
import coordinates
import gleam/int
import gleam/io

pub fn main() {
  let assert 16 = coordinates.solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 2, 32)
  let assert 13 = coordinates.solve("0,0", 2, 3)
  let assert 0 = coordinates.solve("0,0\n100,100", 2, 10)
  io.println(
    "Gleam: " <> int.to_string(coordinates.solve(aoc.read_input(), 2, 10_000)),
  )
}
