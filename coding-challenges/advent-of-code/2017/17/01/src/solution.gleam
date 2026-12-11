import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn spinlock(step: Int, count: Int) -> Int {
  let assert True = step >= 0 && count >= 0
  insert(step, count, 1, 0, [0])
}

fn insert(
  step: Int,
  count: Int,
  value: Int,
  position: Int,
  buffer: List(Int),
) -> Int {
  case value > count {
    True -> {
      let assert Ok(answer) =
        buffer
        |> list.drop({ position + 1 } % list.length(buffer))
        |> list.first
      answer
    }
    False -> {
      let p = { position + step } % list.length(buffer) + 1
      insert(
        step,
        count,
        value + 1,
        p,
        list.append(list.take(buffer, p), [value, ..list.drop(buffer, p)]),
      )
    }
  }
}

pub fn main() {
  let assert 638 = spinlock(3, 2017)
  let assert 0 = spinlock(0, 3)
  let assert Ok(step) = int.parse(string.trim(aoc.read_input()))
  io.println("Gleam: " <> int.to_string(spinlock(step, 2017)))
}
