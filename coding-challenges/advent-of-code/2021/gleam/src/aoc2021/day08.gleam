import aoc2021/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn pattern(text: String) -> Int {
  let assert True = u.matches(text, "[a-g]+")
  let chars = string.to_graphemes(text)
  let assert True = list.length(chars) == list.length(list.unique(chars))
  list.fold(chars, 0, fn(n, c) {
    n
    + case c {
      "a" -> 1
      "b" -> 2
      "c" -> 4
      "d" -> 8
      "e" -> 16
      "f" -> 32
      "g" -> 64
      _ -> panic
    }
  })
}

fn size(mask: Int) -> Int {
  list.filter(u.range(0, 6), fn(i) {
    int.bitwise_and(mask, int.bitwise_shift_left(1, i)) != 0
  })
  |> list.length
}

fn includes(a: Int, b: Int) -> Bool {
  int.bitwise_and(a, b) == b
}

fn pick(patterns: List(Int), predicate: fn(Int) -> Bool) -> Int {
  let assert [value] = list.filter(patterns, predicate)
  value
}

fn decode(line: String, part: Int) -> Int {
  let assert [left, right] = string.split(line, " | ")
  let patterns = string.split(left, " ") |> list.map(pattern)
  let output = string.split(right, " ") |> list.map(pattern)
  let assert True =
    list.length(list.unique(patterns)) == 10 && list.length(output) == 4
  case part {
    1 ->
      list.filter(output, fn(p) { list.contains([2, 3, 4, 7], size(p)) })
      |> list.length
    _ -> {
      let one = pick(patterns, fn(p) { size(p) == 2 })
      let four = pick(patterns, fn(p) { size(p) == 4 })
      let seven = pick(patterns, fn(p) { size(p) == 3 })
      let eight = pick(patterns, fn(p) { size(p) == 7 })
      let nine = pick(patterns, fn(p) { size(p) == 6 && includes(p, four) })
      let zero =
        pick(patterns, fn(p) { size(p) == 6 && p != nine && includes(p, one) })
      let six = pick(patterns, fn(p) { size(p) == 6 && p != nine && p != zero })
      let three = pick(patterns, fn(p) { size(p) == 5 && includes(p, one) })
      let five = pick(patterns, fn(p) { size(p) == 5 && includes(six, p) })
      let two =
        pick(patterns, fn(p) { size(p) == 5 && p != three && p != five })
      let digits =
        list.index_map(
          [zero, one, two, three, four, five, six, seven, eight, nine],
          fn(p, n) { #(p, n) },
        )
        |> dict.from_list
      list.fold(output, 0, fn(n, p) {
        let assert Ok(d) = dict.get(digits, p)
        n * 10 + d
      })
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  u.lines(text) |> list.map(fn(line) { decode(line, part) }) |> int.sum
}

pub fn check() {
  let text =
    "acedgfb cdfbe gcdfa fbcad dab cefabd cdfgeb eafb cagedb ab | cdfeb fcadb cdfeb cdbaf"
  let assert 0 = solve(text, 1)
  let assert 5353 = solve(text, 2)
}
