import aoc
import gleam/int
import gleam/io
import wires

fn solve(source: String) -> Int {
  let #(values, gates) = wires.parse(source)
  wires.evaluate(values, gates)
}

pub fn main() {
  wires.self_test()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
