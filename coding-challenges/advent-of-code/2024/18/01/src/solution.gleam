import aoc
import day18
import gleam/io

pub fn main() {
  let assert "4" = day18.solve("1,0\n1,1\n1,2", 1, 3, 2)
  let assert "-1" = day18.solve("0,0", 1, 3, 1)
  io.println("Gleam: " <> day18.solve(aoc.read_input(), 1, 71, 1024))
}
