import aoc
import day02
import gleam/int
import gleam/io

pub fn main() {
  let assert 2 = day02.solve("1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc", 1)
  io.println("Gleam: " <> int.to_string(day02.solve(aoc.read_input(), 1)))
}
