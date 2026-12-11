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

fn generate(scores: Buffer, count: Int, n: Int, a: Int, b: Int) -> Nil {
  case n >= count + 10 {
    True -> Nil
    False -> {
      let total = get(scores, a) + get(scores, b)
      let next = case total >= 10 {
        True -> {
          set(scores, n, 1)
          n + 2
        }
        False -> n + 1
      }
      set(scores, next - 1, total % 10)
      generate(
        scores,
        count,
        next,
        { a + get(scores, a) + 1 } % next,
        { b + get(scores, b) + 1 } % next,
      )
    }
  }
}

fn digits(text: String) -> Bool {
  text != ""
  && list.all(string.to_graphemes(text), fn(c) {
    string.contains("0123456789", c)
  })
}

fn recipes_after(count: Int) -> String {
  let assert True = count >= 0
  let scores = new()
  set(scores, 0, 3)
  set(scores, 1, 7)
  generate(scores, count, 2, 0, 1)
  let answer =
    int.range(count, count + 10, "", fn(answer, i) {
      answer <> int.to_string(get(scores, i))
    })
  delete(scores)
  answer
}

fn solve(source: String) -> String {
  let text = string.trim(source)
  let assert True = digits(text)
  let assert Ok(count) = int.parse(text)
  recipes_after(count)
}

pub fn main() {
  let assert "3710101245" = recipes_after(0)
  let assert "5158916779" = recipes_after(9)
  let assert "0124515891" = recipes_after(5)
  let assert "5941429882" = recipes_after(2018)
  io.println("Gleam: " <> solve(aoc.read_input()))
}
