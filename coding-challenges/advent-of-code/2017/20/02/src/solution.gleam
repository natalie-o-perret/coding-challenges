import aoc
import day20
import gleam/int
import gleam/io

pub fn main() {
  let assert 1 =
    day20.closest(
      "p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>",
    )
  let assert 0 =
    day20.survivors(
      "p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>",
    )
  io.println("Gleam: " <> int.to_string(day20.survivors(aoc.read_input())))
}
