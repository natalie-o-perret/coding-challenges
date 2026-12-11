import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub type Buffer

@external(erlang, "recipe_array", "new")
fn new() -> Buffer

@external(erlang, "recipe_array", "get")
fn get(array: Buffer, index: Int) -> Int

@external(erlang, "recipe_array", "set")
fn set(array: Buffer, index: Int, value: Int) -> Nil

@external(erlang, "recipe_array", "delete")
fn delete(array: Buffer) -> Nil

fn matches(scores: Buffer, reversed: List(Int), end: Int) -> Bool {
  case reversed {
    [] -> True
    [digit, ..rest] ->
      end >= 0 && get(scores, end) == digit && matches(scores, rest, end - 1)
  }
}

fn search(
  scores: Buffer,
  target: List(Int),
  length: Int,
  n: Int,
  a: Int,
  b: Int,
) -> Int {
  let total = get(scores, a) + get(scores, b)
  let next = case total >= 10 {
    True -> {
      set(scores, n, 1)
      n + 2
    }
    False -> n + 1
  }
  case total >= 10 && matches(scores, target, n) {
    True -> n + 1 - length
    False -> {
      set(scores, next - 1, total % 10)
      case matches(scores, target, next - 1) {
        True -> next - length
        False ->
          search(
            scores,
            target,
            length,
            next,
            { a + get(scores, a) + 1 } % next,
            { b + get(scores, b) + 1 } % next,
          )
      }
    }
  }
}

fn solve(source: String) -> Int {
  let text = string.trim(source)
  let assert True = text != ""
  let target =
    text
    |> string.to_graphemes
    |> list.map(fn(c) {
      let assert True = string.contains("0123456789", c)
      let assert Ok(digit) = int.parse(c)
      digit
    })
    |> list.reverse
  let length = list.length(target)
  let scores = new()
  set(scores, 0, 3)
  set(scores, 1, 7)
  let answer = case length <= 2 && matches(scores, target, length - 1) {
    True -> 0
    False ->
      case length == 1 && matches(scores, target, 1) {
        True -> 1
        False -> search(scores, target, length, 2, 0, 1)
      }
  }
  delete(scores)
  answer
}

pub fn main() {
  list.each(
    [
      #("3", 0),
      #("7", 1),
      #("37", 0),
      #("1", 2),
      #("10", 2),
      #("51589", 9),
      #("01245", 5),
      #("59414", 2018),
    ],
    fn(pair) {
      let assert True = solve(pair.0) == pair.1
    },
  )
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
