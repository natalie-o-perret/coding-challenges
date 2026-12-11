import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn parse(text: String) -> List(Int) {
  let p =
    string.trim(text)
    |> string.to_utf_codepoints
    |> list.map(fn(cp) {
      let c = string.utf_codepoint_to_int(cp)
      let assert True = c >= 48 && c <= 57
      c - 48
    })
  let assert False = list.is_empty(p)
  p
}

fn prefix(values: List(Int)) {
  list.fold(values, #(dict.from_list([#(0, 0)]), 0, 0), fn(state, x) {
    let sum = state.2 + x
    #(dict.insert(state.0, state.1 + 1, sum), state.1 + 1, sum)
  }).0
}

fn get(p, i) {
  let assert Ok(n) = dict.get(p, i)
  n
}

fn range(first: Int, last: Int) -> List(Int) {
  int.range(first, last + 1, [], fn(xs, i) { [i, ..xs] }) |> list.reverse
}

fn blocks(p, size: Int, offset: Int, start: Int, step: Int, sum: Int) -> Int {
  case start >= size {
    True -> int.absolute_value(sum) % 10
    False -> {
      let sum =
        sum
        + get(p, int.min(size, start + step) - offset)
        - get(p, start - offset)
      let negative = start + 2 * step
      let sum = case negative < size {
        True ->
          sum
          - get(p, int.min(size, negative + step) - offset)
          + get(p, negative - offset)
        False -> sum
      }
      blocks(p, size, offset, start + 4 * step, step, sum)
    }
  }
}

fn phases(values: List(Int), count: Int, offset: Int, size: Int) -> List(Int) {
  case count {
    0 -> values
    _ -> {
      let values = case offset >= size / 2 {
        True ->
          list.reverse(values)
          |> list.fold(#([], 0), fn(state, x) {
            let n = { state.1 + x } % 10
            #([n, ..state.0], n)
          })
          |> fn(s) { s.0 }
        False -> {
          let p = prefix(values)
          range(offset, size - 1)
          |> list.map(fn(i) { blocks(p, size, offset, i, i + 1, 0) })
        }
      }
      phases(values, count - 1, offset, size)
    }
  }
}

fn transform(
  p: List(Int),
  repeats: Int,
  count: Int,
  offset: Int,
  width: Int,
) -> String {
  let size = list.length(p) * repeats
  let assert True =
    repeats > 0 && count >= 0 && offset >= 0 && offset + width <= size
  let digits = list.index_map(p, fn(x, i) { #(i, x) }) |> dict.from_list
  let values =
    range(offset, size - 1)
    |> list.map(fn(i) { get(digits, i % list.length(p)) })
  phases(values, count, offset, size)
  |> list.take(width)
  |> list.map(int.to_string)
  |> string.concat
}

pub fn solve(text: String, part: Int) -> String {
  let p = parse(text)
  case part {
    1 -> transform(p, 1, 100, 0, 8)
    _ -> {
      let assert True = list.length(p) >= 7
      let offset = list.take(p, 7) |> list.fold(0, fn(n, d) { 10 * n + d })
      transform(p, 10_000, 100, offset, 8)
    }
  }
}

pub fn self_test() {
  let p = parse("12345678")
  let assert "01029498" = transform(p, 1, 4, 0, 8)
  let assert "6158" = transform(p, 1, 1, 4, 4)
  let assert "1029498" = transform(p, 1, 4, 1, 7)
}
