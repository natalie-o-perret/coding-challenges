import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

type Cart {
  Cart(x: Int, y: Int, direction: Int, turn: Int)
}

type Tick {
  Crash(Int, Int)
  Moved(Dict(Int, Cart))
}

fn parse(source: String) {
  source
  |> string.replace("\r", "")
  |> string.split("\n")
  |> list.index_map(fn(line, y) {
    line |> string.to_graphemes |> list.index_map(fn(ch, x) { #(x, y, ch) })
  })
  |> list.flatten
  |> list.fold(#(dict.new(), dict.new(), 0), fn(state, cell) {
    let #(tracks, carts, id) = state
    let #(x, y, ch) = cell
    let d = case ch {
      "^" -> 0
      ">" -> 1
      "v" -> 2
      "<" -> 3
      _ -> -1
    }
    let track = case d {
      0 | 2 -> "|"
      1 | 3 -> "-"
      _ -> ch
    }
    let assert True = list.contains([" ", "-", "|", "/", "\\", "+"], track)
    let tracks = case track {
      " " -> tracks
      _ -> dict.insert(tracks, #(x, y), track)
    }
    case d >= 0 {
      True -> #(tracks, dict.insert(carts, id, Cart(x, y, d, 0)), id + 1)
      False -> #(tracks, carts, id)
    }
  })
}

fn compare(a: #(Int, Cart), b: #(Int, Cart)) {
  case int.compare(a.1.y, b.1.y) {
    order.Eq -> int.compare(a.1.x, b.1.x)
    other -> other
  }
}

fn tick(
  ids: List(Int),
  carts: Dict(Int, Cart),
  occupied: Dict(#(Int, Int), Int),
  tracks: Dict(#(Int, Int), String),
  last: Bool,
) -> Tick {
  case ids {
    [] -> Moved(carts)
    [id, ..rest] ->
      case dict.get(carts, id) {
        Error(_) -> tick(rest, carts, occupied, tracks, last)
        Ok(c) -> {
          let occupied = dict.delete(occupied, #(c.x, c.y))
          let #(dx, dy) = case c.direction {
            0 -> #(0, -1)
            1 -> #(1, 0)
            2 -> #(0, 1)
            _ -> #(-1, 0)
          }
          let x = c.x + dx
          let y = c.y + dy
          let assert Ok(track) = dict.get(tracks, #(x, y))
          case dict.get(occupied, #(x, y)) {
            Ok(other) ->
              case last {
                False -> Crash(x, y)
                True ->
                  tick(
                    rest,
                    carts |> dict.delete(id) |> dict.delete(other),
                    dict.delete(occupied, #(x, y)),
                    tracks,
                    last,
                  )
              }
            Error(_) -> {
              let #(d, turn) = case track {
                "/" -> #(
                  case c.direction < 2 {
                    True -> 1 - c.direction
                    False -> 5 - c.direction
                  },
                  c.turn,
                )
                "\\" -> #(3 - c.direction, c.turn)
                "+" -> #({ c.direction + c.turn + 3 } % 4, { c.turn + 1 } % 3)
                _ -> #(c.direction, c.turn)
              }
              tick(
                rest,
                dict.insert(carts, id, Cart(x, y, d, turn)),
                dict.insert(occupied, #(x, y), id),
                tracks,
                last,
              )
            }
          }
        }
      }
  }
}

fn coordinate(x: Int, y: Int) -> String {
  int.to_string(x) <> "," <> int.to_string(y)
}

fn run(
  tracks: Dict(#(Int, Int), String),
  carts: Dict(Int, Cart),
  last: Bool,
  seen: Dict(List(Cart), Nil),
) -> String {
  let ordered = carts |> dict.to_list |> list.sort(compare)
  case ordered, last {
    [#(_, c)], True -> coordinate(c.x, c.y)
    _, _ -> {
      let assert True = !list.is_empty(ordered)
      let state = list.map(ordered, fn(pair) { pair.1 })
      let assert False = dict.has_key(seen, state)
      let occupied =
        ordered
        |> list.map(fn(pair) { #(#(pair.1.x, pair.1.y), pair.0) })
        |> dict.from_list
      case
        tick(
          list.map(ordered, fn(pair) { pair.0 }),
          carts,
          occupied,
          tracks,
          last,
        )
      {
        Crash(x, y) -> coordinate(x, y)
        Moved(next) -> run(tracks, next, last, dict.insert(seen, state, Nil))
      }
    }
  }
}

fn solve(source: String, last: Bool) -> String {
  let #(tracks, carts, _) = parse(source)
  run(tracks, carts, last, dict.new())
}

pub fn main() {
  let sample = "/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/"
  let assert "2,0" = solve(sample, False)
  let assert "6,4" = solve(sample, True)
  let assert "1,0" = solve("><", False)
  let assert "1,0" = solve(">><", True)
  io.println("Gleam: " <> solve(aoc.read_input(), False))
}
