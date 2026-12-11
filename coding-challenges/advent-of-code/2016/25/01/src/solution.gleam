import aoc
import aoc2016/assembunny
import gleam/int
import gleam/io

fn solve(text: String) -> Int {
  assembunny.clock_seed(text)
}

pub fn main() {
  assembunny.self_test()
  let assert 1 = solve("dec a\nout a\ninc a\nout a\njnz 1 -4")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
