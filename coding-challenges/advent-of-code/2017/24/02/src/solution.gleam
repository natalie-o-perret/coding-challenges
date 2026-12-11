import aoc
import day24
import gleam/int
import gleam/io

pub fn main() {
  let assert #(4, 4) = day24.bridges("0/1\n0/1\n1/1")
  let assert #(9, 3) = day24.bridges("0/9\n0/1\n1/1")
  io.println("Gleam: " <> int.to_string(day24.bridges(aoc.read_input()).1))
}
