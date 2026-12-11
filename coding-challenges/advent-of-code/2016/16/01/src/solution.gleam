import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

fn parity(seed: List(Int), length: Int, count: Int) -> Int {
  case length == list.length(seed) {
    True -> list.take(seed, count) |> list.fold(0, fn(p, b) { { p + b } % 2 })
    False -> {
      let n = { length - 1 } / 2
      case count <= n {
        True -> parity(seed, n, count)
        False -> {
          let rest = count - n - 1
          { parity(seed, n, n - rest) + rest } % 2
        }
      }
    }
  }
}

fn expanded(length: Int, size: Int) -> Int {
  case length >= size {
    True -> length
    False -> expanded(2 * length + 1, size)
  }
}

fn block(size: Int, n: Int) -> Int {
  case size % 2 {
    1 -> n
    _ -> block(size / 2, n * 2)
  }
}

fn solve(text: String, size: Int) -> String {
  let seed =
    string.trim(text)
    |> string.to_graphemes
    |> list.map(fn(c) {
      let assert True = c == "0" || c == "1"
      let assert Ok(n) = int.parse(c)
      n
    })
  let assert True = list.length(seed) > 0 && size > 0
  let length = expanded(list.length(seed), size)
  let b = block(size, 1)
  int.range(0, size / b, "", fn(answer, i) {
    let p =
      { parity(seed, length, i * b) + parity(seed, length, { i + 1 } * b) } % 2
    answer
    <> int.to_string(case b > 1 {
      True -> 1 - p
      False -> p
    })
  })
}

pub fn main() {
  let assert "01100" = solve("10000", 20)
  let assert "100" = solve("1", 3)
  let assert Ok(path) = cwd()
  let size = case list.reverse(path) {
    [50, 48, 47, ..] -> 35_651_584
    _ -> 272
  }
  io.println("Gleam: " <> solve(aoc.read_input(), size))
}
