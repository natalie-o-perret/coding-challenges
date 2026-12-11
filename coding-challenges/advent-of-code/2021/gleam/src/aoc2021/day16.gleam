import aoc2021/util as u
import gleam/int
import gleam/list
import gleam/string

fn bits(xs: List(Int), n: Int, value: Int) -> #(Int, List(Int)) {
  case n {
    0 -> #(value, xs)
    _ -> {
      let assert [b, ..rest] = xs
      bits(rest, n - 1, value * 2 + b)
    }
  }
}

fn literal(xs: List(Int), value: Int) -> #(Int, List(Int)) {
  let #(flag, xs) = bits(xs, 1, 0)
  let #(chunk, xs) = bits(xs, 4, 0)
  case flag {
    0 -> #(value * 16 + chunk, xs)
    _ -> literal(xs, value * 16 + chunk)
  }
}

fn by_length(xs: List(Int), children: List(#(Int, Int))) -> List(#(Int, Int)) {
  case xs {
    [] -> list.reverse(children)
    _ -> {
      let #(v, n, rest) = packet(xs)
      by_length(rest, [#(v, n), ..children])
    }
  }
}

fn by_count(
  xs: List(Int),
  count: Int,
  children: List(#(Int, Int)),
) -> #(List(#(Int, Int)), List(Int)) {
  case count {
    0 -> #(list.reverse(children), xs)
    _ -> {
      let #(v, n, xs) = packet(xs)
      by_count(xs, count - 1, [#(v, n), ..children])
    }
  }
}

fn packet(xs: List(Int)) -> #(Int, Int, List(Int)) {
  let #(version, xs) = bits(xs, 3, 0)
  let #(kind, xs) = bits(xs, 3, 0)
  case kind {
    4 -> {
      let #(value, rest) = literal(xs, 0)
      #(version, value, rest)
    }
    _ -> {
      let #(mode, xs) = bits(xs, 1, 0)
      let #(children, rest) = case mode {
        0 -> {
          let #(length, xs) = bits(xs, 15, 0)
          let assert True = list.length(xs) >= length
          let #(body, rest) = list.split(xs, length)
          #(by_length(body, []), rest)
        }
        _ -> {
          let #(count, xs) = bits(xs, 11, 0)
          by_count(xs, count, [])
        }
      }
      let values = list.map(children, fn(c) { c.1 })
      let assert True = values != [] && { kind < 5 || list.length(values) == 2 }
      let value = case kind {
        0 -> int.sum(values)
        1 -> int.product(values)
        2 -> list.fold(values, u.at(values, 0), int.min)
        3 -> list.fold(values, u.at(values, 0), int.max)
        5 ->
          case u.at(values, 0) > u.at(values, 1) {
            True -> 1
            False -> 0
          }
        6 ->
          case u.at(values, 0) < u.at(values, 1) {
            True -> 1
            False -> 0
          }
        7 ->
          case u.at(values, 0) == u.at(values, 1) {
            True -> 1
            False -> 0
          }
        _ -> panic as "Invalid packet type"
      }
      #(version + int.sum(list.map(children, fn(c) { c.0 })), value, rest)
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let text = string.trim(text)
  let assert True = u.matches(text, "[0-9A-Fa-f]+")
  let xs =
    string.to_graphemes(text)
    |> list.flat_map(fn(c) {
      let assert Ok(n) = int.base_parse(c, 16)
      [
        int.bitwise_and(int.bitwise_shift_right(n, 3), 1),
        int.bitwise_and(int.bitwise_shift_right(n, 2), 1),
        int.bitwise_and(int.bitwise_shift_right(n, 1), 1),
        int.bitwise_and(n, 1),
      ]
    })
  let #(version, value, rest) = packet(xs)
  let assert True = list.all(rest, fn(b) { b == 0 })
  case part {
    1 -> version
    _ -> value
  }
}

pub fn check() {
  let assert 16 = solve("8A004A801A8002F478", 1)
  let assert 1 = solve("9C0141080250320F1802104A08", 2)
  let assert 2021 = solve("D2FE28", 2)
  let assert 1 = solve("38006F45291200", 2)
  let assert 3 = solve("EE00D40C823060", 2)
}
