import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/set
import gleam/string

type Claim {
  Claim(id: Int, x: Int, y: Int, right: Int, bottom: Int)
}

fn natural(source: String) -> Int {
  let assert False = string.is_empty(source)
  let assert True =
    list.all(string.to_utf_codepoints(source), fn(cp) {
      let c = string.utf_codepoint_to_int(cp)
      c >= 48 && c <= 57
    })
  let assert Ok(n) = int.parse(source)
  n
}

fn parse(line: String) -> Claim {
  let assert [id, rest] = string.split(line, " @ ")
  let assert Ok(#("#", id)) = string.pop_grapheme(id)
  let assert [position, size] = string.split(rest, ": ")
  let assert [x, y] = string.split(position, ",")
  let assert [width, height] = string.split(size, "x")
  let x = natural(x)
  let y = natural(y)
  let width = natural(width)
  let height = natural(height)
  let assert True = width > 0 && height > 0
  Claim(natural(id), x, y, x + width, y + height)
}

fn covered(
  events: List(#(Int, Int)),
  previous: Int,
  count: Int,
  length: Int,
) -> Int {
  case events {
    [] -> length
    [#(y, delta), ..rest] -> {
      let extra = case count > 1 {
        True -> y - previous
        False -> 0
      }
      covered(rest, y, count + delta, length + extra)
    }
  }
}

fn slabs(xs: List(Int), claims: List(Claim), area: Int) -> Int {
  case xs {
    [x, right, ..rest] -> {
      let events =
        claims
        |> list.filter(fn(c) { c.x <= x && c.right > x })
        |> list.flat_map(fn(c) { [#(c.y, 1), #(c.bottom, -1)] })
        |> list.sort(fn(a, b) {
          case int.compare(a.0, b.0) {
            order.Eq -> int.compare(a.1, b.1)
            other -> other
          }
        })
      slabs(
        [right, ..rest],
        claims,
        area + { right - x } * covered(events, 0, 0, 0),
      )
    }
    _ -> area
  }
}

pub fn solve(source: String) -> Int {
  let claims =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.map(parse)
  let ids = claims |> list.map(fn(c) { c.id }) |> set.from_list
  let assert True = set.size(ids) == list.length(claims)
  let xs =
    claims
    |> list.flat_map(fn(c) { [c.x, c.right] })
    |> set.from_list
    |> set.to_list
    |> list.sort(int.compare)
  slabs(xs, claims, 0)
}

pub fn main() {
  let assert 4 = solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2")
  let assert 0 = solve("#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2")
  let assert 2_000_000_000 =
    solve("#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
