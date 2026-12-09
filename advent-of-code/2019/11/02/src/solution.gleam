import aoc
import gleam/io
import solver

pub fn main() {
  solver.self_test()
  io.println("Gleam: " <> solver.solve(aoc.read_input(), 2))
}
