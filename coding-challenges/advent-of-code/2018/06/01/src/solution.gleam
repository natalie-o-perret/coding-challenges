import aoc
import coordinates
import gleam/int
import gleam/io

pub fn main() {
  let assert 17 =
    coordinates.solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 1, 10_000)
  let assert 0 = coordinates.solve("0,0", 1, 10_000)
  io.println(
    "Gleam: " <> int.to_string(coordinates.solve(aoc.read_input(), 1, 10_000)),
  )
}
