import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Array

type Option {
  Signed(Bool)
}

@external(erlang, "atomics", "new")
fn new_array(size: Int, options: List(Option)) -> Array

@external(erlang, "atomics", "get")
fn get(array: Array, index: Int) -> Int

@external(erlang, "atomics", "put")
fn put(array: Array, index: Int, value: Int) -> Nil

fn play(
  last: Array,
  overflow: Dict(Int, Int),
  turn: Int,
  n: Int,
  limit: Int,
) -> Int {
  case turn == limit {
    True -> n
    False -> {
      let previous = case n < limit {
        True -> get(last, n + 1)
        False -> result.unwrap(dict.get(overflow, n), 0)
      }
      let overflow = case n < limit {
        True -> {
          put(last, n + 1, turn)
          overflow
        }
        False -> dict.insert(overflow, n, turn)
      }
      play(
        last,
        overflow,
        turn + 1,
        case previous {
          0 -> 0
          _ -> turn - previous
        },
        limit,
      )
    }
  }
}

pub fn solve(source: String, turn: Int) -> Int {
  let assert True = turn > 0 && turn < 2_147_483_647
  let start =
    source
    |> string.trim
    |> string.split(",")
    |> list.map(fn(s) {
      let assert True =
        s != ""
        && list.all(string.to_graphemes(s), fn(c) {
          string.contains("0123456789", c)
        })
      let assert Ok(n) = int.parse(s)
      let assert True = n < 2_147_483_647
      n
    })
  case turn <= list.length(start) {
    True -> {
      let assert Ok(n) = list.first(list.drop(start, turn - 1))
      n
    }
    False -> {
      let last = new_array(turn, [Signed(False)])
      let prefix = list.take(start, list.length(start) - 1)
      let overflow =
        list.index_fold(prefix, dict.new(), fn(m, n, i) {
          case n < turn {
            True -> {
              put(last, n + 1, i + 1)
              m
            }
            False -> dict.insert(m, n, i + 1)
          }
        })
      let assert Ok(n) = list.last(start)
      play(last, overflow, list.length(start), n, turn)
    }
  }
}

pub fn check() {
  let assert 436 = solve("0,3,6", 2020)
  let assert 1 = solve("1,3,2", 2020)
  let assert 2 = solve("1,2,1", 4)
  let assert 0 = solve("99999,0", 3)
}
