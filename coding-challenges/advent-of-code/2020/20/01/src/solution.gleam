import aoc
import gleam/int
import gleam/io
import jigsaw

fn corner_product(source: String) -> Int {
  jigsaw.solve(source, 1)
}

pub fn main() {
  jigsaw.check()
  io.println("Gleam: " <> int.to_string(corner_product(aoc.read_input())))
}
