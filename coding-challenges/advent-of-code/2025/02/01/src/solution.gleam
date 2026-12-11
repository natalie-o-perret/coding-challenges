import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn mobius(number: Int, prime: Int, sign: Int) -> Int {
  case prime * prime > number {
    True ->
      case number > 1 {
        True -> -sign
        False -> sign
      }
    False ->
      case number % prime == 0 {
        False -> mobius(number, prime + 1, sign)
        True ->
          case number / prime % prime == 0 {
            True -> 0
            False -> mobius(number / prime, prime + 1, -sign)
          }
      }
  }
}

fn power10(width: Int) -> Int {
  int.range(0, width, 1, fn(value, _) { value * 10 })
}

fn endpoint(text: String) -> Int {
  let chars = string.to_graphemes(text)
  let assert [first, ..] = chars
  let assert True =
    first != "0"
    && list.length(chars) <= 18
    && list.all(chars, fn(c) { string.contains("0123456789", c) })
  let assert Ok(value) = int.parse(text)
  value
}

fn merge(
  ranges: List(#(Int, Int)),
  merged: List(#(Int, Int)),
) -> List(#(Int, Int)) {
  case ranges, merged {
    [], _ -> merged
    [#(low, high), ..rest], [#(old_low, old_high), ..before]
      if low <= old_high + 1
    -> merge(rest, [#(old_low, int.max(high, old_high)), ..before])
    [range, ..rest], _ -> merge(rest, [range, ..merged])
  }
}

fn invalid_sum(source: String, any_repeats: Bool) -> Int {
  // shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
  let ranges =
    source
    |> string.trim
    |> string.split(",")
    |> list.map(fn(item) {
      let assert [low, high] = string.split(string.trim(item), "-")
      let low = endpoint(low)
      let high = endpoint(high)
      let assert True = low <= high
      #(low, high)
    })
    |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
    |> merge([])
  list.fold(ranges, 0, fn(total, range) {
    let #(low, high) = range
    int.range(2, 19, total, fn(total, length) {
      int.range(1, length / 2 + 1, total, fn(total, width) {
        case length % width == 0 && { any_repeats || length == 2 * width } {
          False -> total
          True -> {
            // Mobius coefficients deduplicate IDs with several repeating periods.
            let coefficient = case any_repeats {
              True -> -mobius(length / width, 2, 1)
              False -> 1
            }
            let factor = { power10(length) - 1 } / { power10(width) - 1 }
            let first =
              int.max(power10(width - 1), { low + factor - 1 } / factor)
            let last = int.min(power10(width) - 1, high / factor)
            case first <= last {
              True ->
                total
                + coefficient
                * factor
                * { first + last }
                * { last - first + 1 }
                / 2
              False -> total
            }
          }
        }
      })
    })
  })
}

pub fn main() {
  let assert 495 = invalid_sum("1-120", False)
  let assert 606 = invalid_sum("1-120", True)
  let assert 66 = invalid_sum("11-22,22-33", True)
  let assert 0 = invalid_sum("121212-121212", False)
  let assert 121_212 = invalid_sum("121212-121212", True)
  let assert 111_111 = invalid_sum("111111-111111", True)
  let assert 0 = invalid_sum("10000-10005", True)
  let assert 999_999_999_999_999_999 =
    invalid_sum("999999999999999999-999999999999999999", True)
  io.println("Gleam: " <> int.to_string(invalid_sum(aoc.read_input(), False)))
}
