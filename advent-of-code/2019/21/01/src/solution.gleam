import aoc
import day
import gleam/int
import gleam/io

pub fn main() {
  day.checks()
  io.println("Gleam: " <> int.to_string(day.answer(aoc.read_input(), False)))
}
