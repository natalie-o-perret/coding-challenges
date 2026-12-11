import aoc
import gleam/io
import wires

fn solve(source: String) -> String {
  let #(values, gates) = wires.parse(source)
  wires.repair(values, gates, 4)
}

pub fn main() {
  wires.self_test()
  io.println("Gleam: " <> solve(aoc.read_input()))
}
