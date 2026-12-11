import aoc
import day22
import gleam/int
import gleam/io

pub fn main() {
  let assert 5 = day22.infect("..#\n#..\n...", 7, False)
  let assert 26 = day22.infect("..#\n#..\n...", 100, True)
  io.println(
    "Gleam: " <> int.to_string(day22.infect(aoc.read_input(), 10_000_000, True)),
  )
}
