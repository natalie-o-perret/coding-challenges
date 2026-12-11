import aoc
import day08
import gleam/int
import gleam/io

pub fn main() {
  let assert 4 = day08.solve("jmp +0\nacc +4", 2)
  let assert 10 = day08.solve("nop +0\nacc +3\njmp -1\nacc +7", 2)
  io.println("Gleam: " <> int.to_string(day08.solve(aoc.read_input(), 2)))
}
