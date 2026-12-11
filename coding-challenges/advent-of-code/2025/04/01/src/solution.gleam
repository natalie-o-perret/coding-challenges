import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string

fn trim_newlines(source: String) -> String {
  case string.ends_with(source, "\n") || string.ends_with(source, "\r") {
    True -> trim_newlines(string.drop_end(source, 1))
    False -> source
  }
}

fn neighbours(point: #(Int, Int)) -> List(#(Int, Int)) {
  let #(x, y) = point
  [
    #(x - 1, y - 1),
    #(x, y - 1),
    #(x + 1, y - 1),
    #(x - 1, y),
    #(x + 1, y),
    #(x - 1, y + 1),
    #(x, y + 1),
    #(x + 1, y + 1),
  ]
}

fn accessible(rolls: Set(#(Int, Int)), point: #(Int, Int)) -> Bool {
  list.length(list.filter(neighbours(point), fn(n) { set.contains(rolls, n) }))
  < 4
}

fn remove(
  rolls: Set(#(Int, Int)),
  pending: List(#(Int, Int)),
  total: Int,
) -> Int {
  case pending {
    [] -> total
    [point, ..rest] ->
      case set.contains(rolls, point) {
        False -> remove(rolls, rest, total)
        True -> {
          let rolls = set.delete(rolls, point)
          let ready =
            neighbours(point)
            |> list.filter(fn(n) {
              set.contains(rolls, n) && accessible(rolls, n)
            })
          remove(rolls, list.append(ready, rest), total + 1)
        }
      }
  }
}

fn accessible_rolls(source: String, repeat: Bool) -> Int {
  let rows =
    source |> trim_newlines |> string.split("\n") |> list.map(trim_newlines)
  let assert [first, ..] = rows
  let width = string.length(first)
  let assert True =
    width > 0
    && list.all(rows, fn(row) {
      string.length(row) == width
      && list.all(string.to_graphemes(row), fn(c) { c == "." || c == "@" })
    })
  let rolls =
    list.index_fold(rows, set.new(), fn(rolls, row, y) {
      list.index_fold(string.to_graphemes(row), rolls, fn(rolls, cell, x) {
        case cell {
          "@" -> set.insert(rolls, #(x, y))
          _ -> rolls
        }
      })
    })
  let initial =
    set.to_list(rolls) |> list.filter(fn(point) { accessible(rolls, point) })
  case repeat {
    False -> list.length(initial)
    True -> remove(rolls, initial, 0)
  }
}

pub fn main() {
  let assert 4 = accessible_rolls("@@@\n@@@\n@@@", False)
  let assert 9 = accessible_rolls("@@@\n@@@\n@@@", True)
  let assert 4 = accessible_rolls("@@@@\n@@@@\n@@@@\n@@@@", True)
  let assert 3 = accessible_rolls("@..\n.@.\n..@", True)
  let assert 0 = accessible_rolls(".", True)
  let assert 1 = accessible_rolls("@", False)
  io.println(
    "Gleam: " <> int.to_string(accessible_rolls(aoc.read_input(), False)),
  )
}
