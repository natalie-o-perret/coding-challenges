import aoc
import day21
import gleam/int
import gleam/io

pub fn main() {
  let assert 2_379_451_789_590 = day21.solve("029A", 25)
  let assert 154_115_708_116_294 =
    day21.solve("029A\n980A\n179A\n456A\n379A", 25)
  io.println("Gleam: " <> int.to_string(day21.solve(aoc.read_input(), 25)))
}
