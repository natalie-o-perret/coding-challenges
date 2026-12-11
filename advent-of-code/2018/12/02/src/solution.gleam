import aoc
import gleam/int
import gleam/io
import plants

pub fn main() {
  plants.checks()
  let #(state, rules) = plants.parse(aoc.read_input())
  io.println(
    "Gleam: " <> int.to_string(plants.grow(state, rules, 50_000_000_000)),
  )
}
