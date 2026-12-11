import aoc
import day01
import gleam/int
import gleam/io

pub fn main() {
  let assert 1_020_100 = day01.solve("1010\n1010\n1000\n500\n520", 1)
  let assert 260_000_000 = day01.solve("1010\n1010\n1000\n500\n520", 2)
  io.println("Gleam: " <> int.to_string(day01.solve(aoc.read_input(), 2)))
}
