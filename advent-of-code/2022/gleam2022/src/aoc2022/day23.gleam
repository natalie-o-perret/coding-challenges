import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Point =
  #(Int, Int)

fn add(a: Point, b: Point) -> Point {
  #(a.0 + b.0, a.1 + b.1)
}

fn checks(n: Int) -> List(Point) {
  case n % 4 {
    0 -> [#(0, -1), #(-1, -1), #(1, -1)]
    1 -> [#(0, 1), #(-1, 1), #(1, 1)]
    2 -> [#(-1, 0), #(-1, -1), #(-1, 1)]
    _ -> [#(1, 0), #(1, -1), #(1, 1)]
  }
}

fn simulate(elves: dict.Dict(Point, Nil), round: Int, part: Int) -> Int {
  case part == 1 && round == 10 {
    True -> {
      let xs = dict.keys(elves) |> list.map(fn(p) { p.0 })
      let ys = dict.keys(elves) |> list.map(fn(p) { p.1 })
      { u.maximum(xs) - u.minimum(xs) + 1 }
      * { u.maximum(ys) - u.minimum(ys) + 1 }
      - dict.size(elves)
    }
    False -> {
      let proposals =
        dict.keys(elves)
        |> list.map(fn(elf) {
          let adjacent =
            list.flat_map([-1, 0, 1], fn(x) {
              list.map([-1, 0, 1], fn(y) { #(x, y) })
            })
            |> list.filter(fn(p) { p != #(0, 0) })
          let target = case
            list.any(adjacent, fn(delta) {
              dict.has_key(elves, add(elf, delta))
            })
          {
            False -> elf
            True ->
              case
                u.range(0, 3)
                |> list.map(fn(i) { checks(round + i) })
                |> list.find(fn(check) {
                  list.all(check, fn(delta) {
                    !dict.has_key(elves, add(elf, delta))
                  })
                })
              {
                Ok([delta, ..]) -> add(elf, delta)
                _ -> elf
              }
          }
          #(elf, target)
        })
      let counts =
        list.fold(proposals, dict.new(), fn(counts, pair) {
          dict.insert(
            counts,
            pair.1,
            result.unwrap(dict.get(counts, pair.1), 0) + 1,
          )
        })
      let next =
        list.map(proposals, fn(pair) {
          let p = case dict.get(counts, pair.1) {
            Ok(1) -> pair.1
            _ -> pair.0
          }
          #(p, Nil)
        })
        |> dict.from_list
      case part == 2 && next == elves {
        True -> round + 1
        False -> simulate(next, round + 1, part)
      }
    }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let elves =
    u.lines(s)
    |> list.index_map(fn(row, y) {
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) { #(#(x, y), c) })
      |> list.filter(fn(p) { p.1 == "#" })
      |> list.map(fn(p) { #(p.0, Nil) })
    })
    |> list.flatten
    |> dict.from_list
  simulate(elves, 0, part) |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("#", part)
    == case part {
      1 -> "0"
      _ -> "1"
    }
  Nil
}
