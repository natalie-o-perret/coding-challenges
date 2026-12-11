import aoc
import day08
import gleam/int
import gleam/io

pub fn main() {
  let assert 0 = day08.solve("jmp +0\nacc +4", 1)
  io.println("Gleam: " <> int.to_string(day08.solve(aoc.read_input(), 1)))
}
