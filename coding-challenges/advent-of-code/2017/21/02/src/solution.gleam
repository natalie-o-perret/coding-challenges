import aoc
import day21
import gleam/int
import gleam/io

pub fn main() {
  let assert 12 =
    day21.count_pixels(
      "../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#",
      2,
    )
  io.println(
    "Gleam: " <> int.to_string(day21.count_pixels(aoc.read_input(), 18)),
  )
}
