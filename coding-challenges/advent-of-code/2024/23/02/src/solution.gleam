import aoc
import day23
import gleam/io

pub fn main() {
  let assert "a,b,c" = day23.solve("a-b\nb-c\nc-a\nc-d", 2)
  io.println("Gleam: " <> day23.solve(aoc.read_input(), 2))
}
