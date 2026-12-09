import aoc
import gleam/int
import gleam/io
import jigsaw

fn water_roughness(source: String) -> Int {
  jigsaw.solve(source, 2)
}

pub fn main() {
  jigsaw.check()
  io.println("Gleam: " <> int.to_string(water_roughness(aoc.read_input())))
}
