import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn trim_newlines(source: String) -> String {
  case string.ends_with(source, "\n") || string.ends_with(source, "\r") {
    True -> trim_newlines(string.drop_end(source, 1))
    False -> source
  }
}

fn trim_stack(stack: List(Int), drops: Int, next: Int) -> #(List(Int), Int) {
  case stack {
    [top, ..rest] if drops > 0 && top < next -> trim_stack(rest, drops - 1, next)
    _ -> #(stack, drops)
  }
}

fn max_joltage(bank: String, width: Int) -> Int {
  let digits =
    bank
    |> string.to_graphemes
    |> list.map(fn(c) {
      let assert True = string.contains("123456789", c)
      let assert Ok(digit) = int.parse(c)
      digit
    })
  let assert True = width >= 1 && width <= 12 && list.length(digits) >= width
  let #(stack, _) =
    list.fold(digits, #([], list.length(digits) - width), fn(state, digit) {
      let #(stack, drops) = trim_stack(state.0, state.1, digit)
      #([digit, ..stack], drops)
    })
  stack
  |> list.reverse
  |> list.take(width)
  |> list.fold(0, fn(value, digit) { value * 10 + digit })
}

fn total_joltage(source: String, width: Int) -> Int {
  source
  |> trim_newlines
  |> string.split("\n")
  |> list.fold(0, fn(total, bank) {
    total + max_joltage(trim_newlines(bank), width)
  })
}

pub fn main() {
  let assert 93 = max_joltage("123456789123", 2)
  let assert 923_456_789_123 = max_joltage("9123456789123", 12)
  let assert 111_111_111_119 = max_joltage("111111111119", 12)
  let assert 999_999_999_999 = max_joltage("999999999999", 12)
  let example = "123456789123\n9123456789123\n111111111119"
  let assert 211 = total_joltage(example, 2)
  let assert 1_158_024_689_365 = total_joltage(example, 12)
  io.println("Gleam: " <> int.to_string(total_joltage(aoc.read_input(), 12)))
}
