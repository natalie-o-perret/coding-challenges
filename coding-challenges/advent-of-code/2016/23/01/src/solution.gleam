import aoc
import aoc2016/assembunny
import gleam/int
import gleam/io

fn solve(text: String) -> Int {
  assembunny.run(text, 7, 0)
}

pub fn main() {
  assembunny.self_test()
  let assert 8 = solve("inc a")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
