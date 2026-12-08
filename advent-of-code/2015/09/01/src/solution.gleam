import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

fn best(distances: List(Int)) -> Result(Int, Nil) {
  list.reduce(distances, int.min)
}

fn parse_routes(
  source: String,
) -> Result(Dict(String, Dict(String, Int)), Nil) {
  source
  |> string.trim
  |> string.split("\n")
  |> list.try_fold(dict.new(), fn(graph, line) {
    let fields =
      string.split(string.trim(line), " ")
      |> list.filter(fn(field) { field != "" })
    case fields {
      [start, "to", finish, "=", text] -> {
        use distance <- result.try(int.parse(text))
        case distance >= 0 {
          False -> Error(Nil)
          True -> {
            let outgoing =
              dict.get(graph, start)
              |> result.unwrap(dict.new())
              |> dict.insert(finish, distance)
            let graph = dict.insert(graph, start, outgoing)
            let incoming =
              dict.get(graph, finish)
              |> result.unwrap(dict.new())
              |> dict.insert(start, distance)
            Ok(dict.insert(graph, finish, incoming))
          }
        }
      }
      _ -> Error(Nil)
    }
  })
}

fn walk(
  graph: Dict(String, Dict(String, Int)),
  current: String,
  remaining: List(String),
) -> Result(Int, Nil) {
  case remaining {
    [] -> Ok(0)
    _ -> {
      remaining
      |> list.filter_map(fn(next) {
        use neighbours <- result.try(dict.get(graph, current))
        use distance <- result.try(dict.get(neighbours, next))
        use rest <- result.try(walk(
          graph,
          next,
          list.filter(remaining, fn(city) { city != next }),
        ))
        Ok(distance + rest)
      })
      |> best
    }
  }
}

fn shortest_route(source: String) -> Result(Int, Nil) {
  use graph <- result.try(parse_routes(source))
  let cities = dict.keys(graph)
  cities
  |> list.filter_map(fn(start) {
    walk(graph, start, list.filter(cities, fn(city) { city != start }))
  })
  |> best
}

pub fn main() {
  let assert Ok(605) =
    shortest_route(
      "London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141",
    )
  let assert Ok(2) = shortest_route("A to B = 1\nA to C = 1\nB to C = 9")
  let assert Ok(5) = shortest_route("A to B = 0\nB to C = 5")
  let assert Ok(0) = shortest_route("A to B = 0")
  list.each(["", "A to B = 1\nC to D = 2", "A to B = -1", "A B 1"], fn(invalid) {
    let assert Error(Nil) = shortest_route(invalid)
  })
  let assert Ok(answer) = shortest_route(aoc.read_input())
  io.println("Gleam: " <> int.to_string(answer))
}
