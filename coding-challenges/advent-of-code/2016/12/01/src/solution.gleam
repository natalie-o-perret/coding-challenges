import aoc
import aoc2016/assembunny
import gleam/int
import gleam/io
import gleam/list

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

pub fn main() {
  let assert 42 =
    assembunny.solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0)
  let assert 1 = assembunny.solve("cpy c a", 1)
  let assert Ok(path) = cwd()
  let c = case list.reverse(path) {
    [50, 48, 47, ..] -> 1
    _ -> 0
  }
  io.println("Gleam: " <> int.to_string(assembunny.solve(aoc.read_input(), c)))
}
