import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

type Valve {
  Valve(name: String, rate: Int, bit: Int)
}

type Cache =
  dict.Dict(#(String, Int, Int), Int)

fn power(n: Int) -> Int {
  case n {
    0 -> 1
    _ -> 2 * power(n - 1)
  }
}

fn distances(
  frontier: List(String),
  seen: dict.Dict(String, Int),
  graph: dict.Dict(String, List(String)),
  distance: Int,
) -> dict.Dict(String, Int) {
  case frontier {
    [] -> seen
    _ -> {
      let next =
        list.flat_map(frontier, fn(v) {
          let assert Ok(exits) = dict.get(graph, v)
          exits
        })
        |> u.unique
        |> list.filter(fn(v) { !dict.has_key(seen, v) })
      distances(
        next,
        list.fold(next, seen, fn(seen, v) { dict.insert(seen, v, distance + 1) }),
        graph,
        distance + 1,
      )
    }
  }
}

fn best(
  at: String,
  time: Int,
  mask: Int,
  valves: List(Valve),
  travel: dict.Dict(#(String, String), Int),
  cache: Cache,
) -> #(Int, Cache) {
  let key = #(at, time, mask)
  case dict.get(cache, key) {
    Ok(answer) -> #(answer, cache)
    Error(_) -> {
      let #(answer, cache) =
        list.fold(valves, #(0, cache), fn(state, valve) {
          case mask / valve.bit % 2, dict.get(travel, #(at, valve.name)) {
            1, Ok(distance) if time > distance + 1 -> {
              let remaining = time - distance - 1
              let #(score, cache) =
                best(
                  valve.name,
                  remaining,
                  mask - valve.bit,
                  valves,
                  travel,
                  state.1,
                )
              #(int.max(state.0, remaining * valve.rate + score), cache)
            }
            _, _ -> state
          }
        })
      #(answer, dict.insert(cache, key, answer))
    }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let parsed =
    u.lines(s)
    |> list.map(fn(line) {
      let assert [prefix, exits] = string.split(line, "; ")
      let name = u.at(string.split(prefix, " "), 1)
      let assert [rate] = u.numbers(prefix)
      let exits =
        exits
        |> string.replace("tunnels lead to valves ", "")
        |> string.replace("tunnel leads to valve ", "")
        |> string.split(", ")
      #(name, rate, exits)
    })
  let graph = list.map(parsed, fn(v) { #(v.0, v.2) }) |> dict.from_list
  let valves =
    parsed
    |> list.filter(fn(v) { v.1 > 0 })
    |> list.index_map(fn(v, i) { Valve(v.0, v.1, power(i)) })
  let travel =
    ["AA", ..list.map(valves, fn(v) { v.name })]
    |> u.unique
    |> list.flat_map(fn(source) {
      distances([source], dict.from_list([#(source, 0)]), graph, 0)
      |> dict.to_list
      |> list.map(fn(pair) { #(#(source, pair.0), pair.1) })
    })
    |> dict.from_list
  let mask = power(list.length(valves)) - 1
  let answer = case part {
    1 -> best("AA", 30, mask, valves, travel, dict.new()).0
    _ ->
      list.fold(u.range(0, mask / 2), #(0, dict.new()), fn(state, subset) {
        let #(a, cache) = best("AA", 26, subset, valves, travel, state.1)
        let #(b, cache) = best("AA", 26, mask - subset, valves, travel, cache)
        #(int.max(state.0, a + b), cache)
      }).0
  }
  int.to_string(answer)
}

pub fn self_test(part: Int) {
  let assert True =
    solve(
      "Valve AA has flow rate=0; tunnel leads to valve BB\nValve BB has flow rate=1; tunnel leads to valve AA",
      part,
    )
    == case part {
      1 -> "28"
      _ -> "24"
    }
  Nil
}
