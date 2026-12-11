import aoc
import day19
import gleam/int
import gleam/io

pub fn main() {
  let assert #("A", 2) = day19.trace(" |\n A\n")
  io.println("Gleam: " <> int.to_string(day19.trace(aoc.read_input()).1))
}
