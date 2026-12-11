import aoc
import day23
import gleam/io

pub fn main() {
  let assert "1" = day23.solve("ta-a\na-b\nb-ta", 1)
  io.println("Gleam: " <> day23.solve(aoc.read_input(), 1))
}
