import aoc
import gleam/io
import sky

pub fn main() {
  sky.checks()
  let points = sky.parse(aoc.read_input())
  io.println("Gleam: " <> sky.render(points, sky.alignment(points)))
}
