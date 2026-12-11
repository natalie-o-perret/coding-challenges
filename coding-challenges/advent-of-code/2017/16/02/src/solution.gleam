import aoc
import day16
import gleam/io

pub fn main() {
  let assert "baedc" = day16.dance("s1,x3/4,pe/b", 5, 1)
  let assert "ceadb" = day16.dance("s1,x3/4,pe/b", 5, 2)
  let assert "abcde" = day16.dance("s1,x3/4,pe/b", 5, 1_000_000_000)
  io.println("Gleam: " <> day16.solve(aoc.read_input(), 2))
}
