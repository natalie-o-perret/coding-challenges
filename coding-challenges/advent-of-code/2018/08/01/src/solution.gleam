import aoc
import gleam/int
import gleam/io
import tree

pub fn main() {
  tree.checks()
  let assert Ok(#(answer, _)) = tree.solve(aoc.read_input())
  io.println("Gleam: " <> int.to_string(answer))
}
