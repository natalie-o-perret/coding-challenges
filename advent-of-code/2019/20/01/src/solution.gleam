import aoc
import donut2019
import gleam/int
import gleam/io

pub fn main() {
  donut2019.checks()
  io.println(
    "Gleam: " <> int.to_string(donut2019.answer(aoc.read_input(), False)),
  )
}
