import aoc
import device
import gleam/int
import gleam/io

pub fn solve(source: String) -> Int {
  device.solve(source, 16, 1)
}

pub fn main() {
  device.self_test()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
