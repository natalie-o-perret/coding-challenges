import aoc
import day18
import gleam/io

pub fn main() {
  let assert "1,2" = day18.solve("1,0\n1,1\n1,2", 2, 3, 0)
  let assert "0,0" = day18.solve("0,0", 2, 3, 0)
  io.println("Gleam: " <> day18.solve(aoc.read_input(), 2, 71, 1024))
}
