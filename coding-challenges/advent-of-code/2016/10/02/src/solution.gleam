import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

fn number(s) {
  let assert Ok(n) = int.parse(s)
  let assert True = n >= 0
  n
}

fn give(state, dest, value) {
  let #(bots, outputs, queue) = state
  let #(kind, id) = dest
  case kind {
    "output" -> {
      let assert False = dict.has_key(outputs, id)
      #(bots, dict.insert(outputs, id, value), queue)
    }
    "bot" -> {
      let chips = case dict.get(bots, id) {
        Ok(chips) -> chips
        Error(_) -> []
      }
      let chips = [value, ..chips]
      let queue = case list.length(chips) == 2 {
        True -> list.append(queue, [id])
        False -> queue
      }
      #(dict.insert(bots, id, chips), outputs, queue)
    }
    _ -> panic as "Invalid destination"
  }
}

fn run(rules, bots, outputs, queue, target, compare) {
  case queue {
    [] -> #(compare, outputs)
    [id, ..rest] -> {
      let assert Ok([a, b]) = dict.get(bots, id)
      let low = int.min(a, b)
      let high = int.max(a, b)
      let compare = case #(low, high) == target {
        True -> id
        False -> compare
      }
      let assert Ok(#(lo, hi)) = dict.get(rules, id)
      let state =
        #(dict.insert(bots, id, []), outputs, rest)
        |> give(lo, low)
        |> give(hi, high)
      run(rules, state.0, state.1, state.2, target, compare)
    }
  }
}

fn solve(text, target) {
  let #(rules, initial) =
    string.trim(text)
    |> string.split("\n")
    |> list.fold(#(dict.new(), []), fn(state, line) {
      let #(rules, initial) = state
      case string.split(string.trim(line), " ") {
        ["value", v, "goes", "to", "bot", b] -> #(rules, [
          #(number(b), number(v)),
          ..initial
        ])
        ["bot", b, "gives", "low", "to", lk, li, "and", "high", "to", hk, hi] -> {
          let id = number(b)
          let assert False = dict.has_key(rules, id)
          let assert True =
            { lk == "bot" || lk == "output" }
            && { hk == "bot" || hk == "output" }
          #(
            dict.insert(rules, id, #(#(lk, number(li)), #(hk, number(hi)))),
            initial,
          )
        }
        _ -> panic as "Invalid instruction"
      }
    })
  let state =
    list.fold(
      list.reverse(initial),
      #(dict.new(), dict.new(), []),
      fn(state, pair) { give(state, #("bot", pair.0), pair.1) },
    )
  run(rules, state.0, state.1, state.2, target, -1)
}

pub fn main() {
  let sample =
    "value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2"
  let #(c, o) = solve(sample, #(2, 5))
  let assert 2 = c
  let assert Ok(5) = dict.get(o, 0)
  let assert Ok(2) = dict.get(o, 1)
  let assert Ok(3) = dict.get(o, 2)
  let #(c, o) = solve(aoc.read_input(), #(17, 61))
  let assert Ok(path) = cwd()
  let answer = case list.reverse(path) {
    [50, 48, 47, ..] -> {
      let assert Ok(a) = dict.get(o, 0)
      let assert Ok(b) = dict.get(o, 1)
      let assert Ok(c) = dict.get(o, 2)
      a * b * c
    }
    _ -> {
      let assert True = c >= 0
      c
    }
  }
  io.println("Gleam: " <> int.to_string(answer))
}
