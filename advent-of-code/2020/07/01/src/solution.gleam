import aoc
import day07
import gleam/int
import gleam/io

pub fn main() {
  let assert 1 =
    day07.solve(
      "shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag.",
      1,
    )
  io.println("Gleam: " <> int.to_string(day07.solve(aoc.read_input(), 1)))
}
