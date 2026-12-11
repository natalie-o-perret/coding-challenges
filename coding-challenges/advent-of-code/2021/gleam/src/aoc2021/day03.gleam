import aoc2021/util as u
import gleam/int
import gleam/list
import gleam/string

fn binary(bits: List(String)) -> Int {
  list.fold(bits, 0, fn(n, b) { n * 2 + u.number(b) })
}

fn rating(rows: List(List(String)), index: Int, oxygen: Bool) -> Int {
  case list.length(rows) == 1 || index == list.length(u.at(rows, 0)) {
    True -> binary(u.at(rows, 0))
    False -> {
      let ones =
        list.filter(rows, fn(r) { u.at(r, index) == "1" }) |> list.length
      let zeros = list.length(rows) - ones
      let bit = case ones, zeros, oxygen {
        0, _, _ -> "0"
        _, 0, _ -> "1"
        _, _, True if ones >= zeros -> "1"
        _, _, True -> "0"
        _, _, False if zeros <= ones -> "0"
        _, _, False -> "1"
      }
      rating(
        list.filter(rows, fn(r) { u.at(r, index) == bit }),
        index + 1,
        oxygen,
      )
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let #(w, h, _) = u.grid(text, "01")
  let rows = u.lines(text) |> list.map(string.to_graphemes)
  case part {
    2 -> rating(rows, 0, True) * rating(rows, 0, False)
    _ -> {
      let bits =
        list.map(u.range(0, w - 1), fn(i) {
          let ones =
            list.filter(rows, fn(r) { u.at(r, i) == "1" }) |> list.length
          case 2 * ones >= h {
            True -> "1"
            False -> "0"
          }
        })
      binary(bits)
      * binary(list.map(bits, fn(b) { int.to_string(1 - u.number(b)) }))
    }
  }
}

pub fn check() {
  let assert 0 = solve("01\n11\n10", 1)
  let assert 3 = solve("01\n11\n10", 2)
  let assert 9 = solve("11\n11", 2)
}
