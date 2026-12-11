import aoc
import day05
import gleam/int
import gleam/io

pub fn main() {
  let assert 12 = day05.solve("FFFFFFBLRL\nFFFFFFBLRR\nFFFFFFBRLR", 2)
  io.println("Gleam: " <> int.to_string(day05.solve(aoc.read_input(), 2)))
}
