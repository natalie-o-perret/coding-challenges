import aoc
import day14
import gleam/int
import gleam/io

pub fn main() {
  let assert 2 = day14.region_count([0, 1, 129, 258])
  let assert 2 = day14.region_count([127, 128])
  let assert 1242 = day14.solve("flqrgnkx", 2)
  io.println("Gleam: " <> int.to_string(day14.solve(aoc.read_input(), 2)))
}
