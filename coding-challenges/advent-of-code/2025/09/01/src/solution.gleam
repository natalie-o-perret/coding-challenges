import aoc
import gleam/int
import gleam/io
import movie_theater

pub fn main() {
  movie_theater.self_test()
  io.println(
    "Gleam: " <> int.to_string(movie_theater.solve(aoc.read_input(), False)),
  )
}
