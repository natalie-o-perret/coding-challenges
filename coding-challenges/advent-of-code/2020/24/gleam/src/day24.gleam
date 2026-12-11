import gleam/dict
import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

const directions = [#(1, 0), #(-1, 0), #(1, -1), #(0, -1), #(0, 1), #(-1, 1)]

fn path(chars: List(String), x: Int, y: Int) -> #(Int, Int) {
  case chars {
    [] -> #(x, y)
    ["e", ..rest] -> path(rest, x + 1, y)
    ["w", ..rest] -> path(rest, x - 1, y)
    ["n", "e", ..rest] -> path(rest, x + 1, y - 1)
    ["n", "w", ..rest] -> path(rest, x, y - 1)
    ["s", "e", ..rest] -> path(rest, x, y + 1)
    ["s", "w", ..rest] -> path(rest, x - 1, y + 1)
    _ -> panic as "Invalid hex direction"
  }
}

fn generations(black: Set(#(Int, Int)), days: Int) -> Int {
  case days {
    0 -> set.size(black)
    _ -> {
      let counts =
        black
        |> set.to_list
        |> list.fold(dict.new(), fn(counts, tile) {
          list.fold(directions, counts, fn(counts, d) {
            let tile = #(tile.0 + d.0, tile.1 + d.1)
            let n = case dict.get(counts, tile) {
              Ok(n) -> n
              Error(_) -> 0
            }
            dict.insert(counts, tile, n + 1)
          })
        })
      let next =
        counts
        |> dict.to_list
        |> list.filter_map(fn(pair) {
          case pair.1 == 2 || { pair.1 == 1 && set.contains(black, pair.0) } {
            True -> Ok(pair.0)
            False -> Error(Nil)
          }
        })
        |> set.from_list
      generations(next, days - 1)
    }
  }
}

fn tiles(source: String, days: Int) -> Int {
  let assert True = days >= 0
  let black =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim_end
    |> string.split("\n")
    |> list.fold(set.new(), fn(black, line) {
      let assert True = line != ""
      let tile = path(string.to_graphemes(line), 0, 0)
      case set.contains(black, tile) {
        True -> set.delete(black, tile)
        False -> set.insert(black, tile)
      }
    })
  generations(black, days)
}

pub fn solve(source: String, part: Int) -> String {
  tiles(source, case part {
    2 -> 100
    _ -> 0
  })
  |> int.to_string
}

pub fn check() {
  let assert 2 = tiles("esew\nnwwswee", 0)
  let assert 0 = tiles("e\ne", 0)
  let assert 1 = tiles("e\nw", 1)
  let assert 0 = tiles("e", 1)
}
