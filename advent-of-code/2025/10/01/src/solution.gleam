import aoc
import factory
import gleam/int
import gleam/io

pub fn main() {
  factory.self_test()
  io.println("Gleam: " <> int.to_string(factory.solve(aoc.read_input(), False)))
}
