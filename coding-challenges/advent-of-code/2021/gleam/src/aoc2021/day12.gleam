import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type State =
  #(String, Int, Bool)

fn next(
  state: State,
  graph: Dict(String, List(String)),
  small: Dict(String, Int),
) -> List(State) {
  case state.0 {
    "end" -> []
    _ ->
      list.filter_map(u.get(graph, state.0, []), fn(n) {
        let bit = u.get(small, n, 0)
        let seen = int.bitwise_and(bit, state.1) != 0
        case n == "start" || { seen && state.2 } {
          True -> Error(Nil)
          False -> Ok(#(n, int.bitwise_or(state.1, bit), state.2 || seen))
        }
      })
  }
}

fn explore(
  frontier: List(State),
  states: Dict(State, List(State)),
  graph: Dict(String, List(String)),
  small: Dict(String, Int),
) -> Dict(State, List(State)) {
  case frontier {
    [] -> states
    [state, ..rest] ->
      case dict.has_key(states, state) {
        True -> explore(rest, states, graph, small)
        False -> {
          let ns = next(state, graph, small)
          explore(
            list.append(ns, rest),
            dict.insert(states, state, ns),
            graph,
            small,
          )
        }
      }
  }
}

fn reachable(
  frontier: List(State),
  reverse: Dict(State, List(State)),
  seen: Dict(State, Nil),
) -> Dict(State, Nil) {
  case frontier {
    [] -> seen
    [state, ..rest] ->
      case dict.has_key(seen, state) {
        True -> reachable(rest, reverse, seen)
        False ->
          reachable(
            list.append(u.get(reverse, state, []), rest),
            reverse,
            dict.insert(seen, state, Nil),
          )
      }
  }
}

fn paths(
  state: State,
  graph: Dict(State, List(State)),
  productive: Dict(State, Nil),
  active: Dict(State, Nil),
  memo: Dict(State, Int),
) -> Result(#(Int, Dict(State, Int)), Nil) {
  case
    dict.has_key(productive, state),
    state.0,
    dict.get(memo, state),
    dict.has_key(active, state)
  {
    False, _, _, _ -> Ok(#(0, memo))
    _, "end", _, _ -> Ok(#(1, memo))
    _, _, Ok(n), _ -> Ok(#(n, memo))
    _, _, _, True -> Error(Nil)
    _, _, _, _ -> {
      let active = dict.insert(active, state, Nil)
      use acc <- result.try(
        list.try_fold(u.get(graph, state, []), #(0, memo), fn(acc, n) {
          use answer <- result.try(paths(n, graph, productive, active, acc.1))
          Ok(#(acc.0 + answer.0, answer.1))
        }),
      )
      Ok(#(acc.0, dict.insert(acc.1, state, acc.0)))
    }
  }
}

pub fn count_paths(text: String, part: Int) -> Result(Int, Nil) {
  let graph =
    list.fold(u.lines(text), dict.new(), fn(g, line) {
      let assert True = u.matches(line, "[A-Za-z]+-[A-Za-z]+")
      let assert [a, b] = string.split(line, "-")
      let g = dict.insert(g, a, list.unique([b, ..u.get(g, a, [])]))
      dict.insert(g, b, list.unique([a, ..u.get(g, b, [])]))
    })
  let assert True = dict.has_key(graph, "start") && dict.has_key(graph, "end")
  let small =
    dict.keys(graph)
    |> list.filter(fn(n) { n == string.lowercase(n) })
    |> list.index_map(fn(n, i) { #(n, int.bitwise_shift_left(1, i)) })
    |> dict.from_list
  let start = #("start", u.get(small, "start", 0), part == 1)
  let states = explore([start], dict.new(), graph, small)
  let reverse =
    dict.fold(states, dict.new(), fn(r, a, bs) {
      list.fold(bs, r, fn(r, b) { dict.insert(r, b, [a, ..u.get(r, b, [])]) })
    })
  let ends = dict.keys(states) |> list.filter(fn(s) { s.0 == "end" })
  let productive = reachable(ends, reverse, dict.new())
  paths(start, states, productive, dict.new(), dict.new())
  |> result.map(fn(answer) { answer.0 })
}

pub fn solve(text: String, part: Int) -> Int {
  let assert Ok(n) = count_paths(text, part)
  n
}

pub fn check() {
  let text = "start-A\nstart-b\nA-c\nA-b\nb-d\nA-end\nb-end"
  let assert 10 = solve(text, 1)
  let assert 36 = solve(text, 2)
  let assert Ok(1) = count_paths("start-A\nA-B\nstart-end", 1)
  let assert Error(Nil) = count_paths("start-A\nA-B\nB-end", 1)
}
