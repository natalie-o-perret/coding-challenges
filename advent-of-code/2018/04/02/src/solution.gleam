import aoc
import gleam/int
import gleam/io
import guards

pub fn main() {
  let assert 792 = guards.solve(guards.sample, 2)
  let assert 0 = guards.solve("[1518-01-01 00:00] Guard #1 begins shift", 2)
  io.println("Gleam: " <> int.to_string(guards.solve(aoc.read_input(), 2)))
}
