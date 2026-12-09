import aoc
import gleam/int
import gleam/io
import gleam/list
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

fn overlaps(claims: List(Claim), overlapping: set.Set(Int)) -> set.Set(Int) {
  case claims {
    [] -> overlapping
    [claim, ..rest] -> {
      let overlapping =
        list.fold(rest, overlapping, fn(seen, other) {
          case
            claim.x < other.right
            && other.x < claim.right
            && claim.y < other.bottom
            && other.y < claim.bottom
          {
            True -> seen |> set.insert(claim.id) |> set.insert(other.id)
            False -> seen
          }
        })
      overlaps(rest, overlapping)
    }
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
  let overlapping = overlaps(claims, set.new())
  let assert [intact] =
    list.filter(claims, fn(c) { !set.contains(overlapping, c.id) })
  intact.id
}

pub fn main() {
  let assert 3 = solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2")
  let assert 42 = solve("#42 @ 999999999,0: 2x2")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
