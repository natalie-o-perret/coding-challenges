import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

type Point =
  #(Int, Int)

type Valley {
  Valley(
    width: Int,
    height: Int,
    start: Point,
    end: Point,
    blocked: List(dict.Dict(Point, Nil)),
    period: Int,
  )
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn search(
  frontier: List(Point),
  seen: dict.Dict(#(Point, Int), Nil),
  destination: Point,
  time: Int,
  valley: Valley,
) -> Int {
  let assert True = !list.is_empty(frontier)
  case list.contains(frontier, destination) {
    True -> time
    False -> {
      let time = time + 1
      let phase = time % valley.period
      let blocked = u.at(valley.blocked, phase)
      let next =
        frontier
        |> list.flat_map(fn(p) {
          [
            p,
            #(p.0 + 1, p.1),
            #(p.0 - 1, p.1),
            #(p.0, p.1 + 1),
            #(p.0, p.1 - 1),
          ]
        })
        |> u.unique
        |> list.filter(fn(p) {
          {
            p == valley.start
            || p == valley.end
            || {
              p.0 >= 0 && p.0 < valley.width && p.1 >= 0 && p.1 < valley.height
            }
          }
          && !dict.has_key(blocked, p)
          && !dict.has_key(seen, #(p, phase))
        })
      search(
        next,
        list.fold(next, seen, fn(seen, p) {
          dict.insert(seen, #(p, phase), Nil)
        }),
        destination,
        time,
        valley,
      )
    }
  }
}

fn trip(from: Point, to: Point, time: Int, valley: Valley) -> Int {
  search(
    [from],
    dict.from_list([#(#(from, time % valley.period), Nil)]),
    to,
    time,
    valley,
  )
}

pub fn solve(s: String, part: Int) -> String {
  let rows = u.lines(s) |> list.map(string.to_graphemes)
  let h = list.length(rows) - 2
  let w = list.length(u.at(rows, 0)) - 2
  let assert Ok(sx) = u.find_index(u.at(rows, 0), fn(c) { c == "." })
  let assert Ok(ex) = u.find_index(u.at(rows, h + 1), fn(c) { c == "." })
  let start = #(sx - 1, -1)
  let end = #(ex - 1, h)
  let period = w * h / gcd(w, h)
  let blizzards =
    rows
    |> list.index_map(fn(row, y) {
      row
      |> list.index_map(fn(c, x) { #(#(x - 1, y - 1), c) })
      |> list.filter_map(fn(p) {
        case p.1 {
          ">" -> Ok(#(p.0, #(1, 0)))
          "<" -> Ok(#(p.0, #(-1, 0)))
          "^" -> Ok(#(p.0, #(0, -1)))
          "v" -> Ok(#(p.0, #(0, 1)))
          _ -> Error(Nil)
        }
      })
    })
    |> list.flatten
  let blocked =
    u.range(0, period - 1)
    |> list.map(fn(t) {
      list.map(blizzards, fn(b) {
        #(
          #(u.modulo(b.0.0 + b.1.0 * t, w), u.modulo(b.0.1 + b.1.1 * t, h)),
          Nil,
        )
      })
      |> dict.from_list
    })
  let valley = Valley(w, h, start, end, blocked, period)
  let first = trip(start, end, 0, valley)
  case part {
    1 -> first
    _ -> trip(start, end, trip(end, start, first, valley), valley)
  }
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("#.##\n#..#\n##.#", part)
    == case part {
      1 -> "3"
      _ -> "9"
    }
  Nil
}
