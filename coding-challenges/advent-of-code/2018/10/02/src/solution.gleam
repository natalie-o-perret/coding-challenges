import aoc
import gleam/int
import gleam/io
import sky

pub fn main() {
  sky.checks()
  io.println(
    "Gleam: " <> int.to_string(sky.alignment(sky.parse(aoc.read_input()))),
  )
}
