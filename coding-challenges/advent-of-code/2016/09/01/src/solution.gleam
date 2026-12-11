import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

fn length(chars: List(String), recursive: Bool) -> Int {
  case chars {
    [] -> 0
    ["(", ..rest] -> {
      let #(marker, tail) = list.split_while(rest, fn(c) { c != ")" })
      let assert [")", ..tail] = tail
      let assert [a, b] = string.split(string.join(marker, ""), "x")
      let assert Ok(size) = int.parse(a)
      let assert Ok(count) = int.parse(b)
      let assert True = size >= 0 && count >= 0 && size <= list.length(tail)
      let #(chunk, tail) = list.split(tail, size)
      count
      * {
        case recursive {
          True -> length(chunk, True)
          False -> size
        }
      }
      + length(tail, recursive)
    }
    [_, ..rest] -> 1 + length(rest, recursive)
  }
}

fn solve(text: String, recursive: Bool) -> Int {
  length(
    string.to_graphemes(text) |> list.filter(fn(c) { string.trim(c) != "" }),
    recursive,
  )
}

pub fn main() {
  let assert 18 = solve("X(8x2)(3x3)ABCY", False)
  let assert 20 = solve("X(8x2)(3x3)ABCY", True)
  let assert Ok(path) = cwd()
  let recursive = case list.reverse(path) {
    [50, 48, 47, ..] -> True
    _ -> False
  }
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), recursive)))
}
