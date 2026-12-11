import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/set
import gleam/string

fn search(clique, candidates, graph, best) {
  let best = case list.length(clique) > list.length(best) {
    True -> clique
    False -> best
  }
  case candidates {
    [] -> best
    [v, ..rest] ->
      case list.length(clique) + list.length(candidates) < list.length(best) {
        True -> best
        False -> {
          let neighbours = result.unwrap(dict.get(graph, v), set.new())
          let best =
            search(
              [v, ..clique],
              list.filter(rest, fn(w) { set.contains(neighbours, w) }),
              graph,
              best,
            )
          search(clique, rest, graph, best)
        }
      }
  }
}

pub fn solve(text: String, part: Int) -> String {
  let graph =
    string.split(string.trim(text), "\n")
    |> list.fold(dict.new(), fn(g, line) {
      let assert [a, b] = string.split(string.trim(line), "-")
      let assert True = a != b && a != "" && b != ""
      let g =
        dict.insert(
          g,
          a,
          set.insert(result.unwrap(dict.get(g, a), set.new()), b),
        )
      dict.insert(g, b, set.insert(result.unwrap(dict.get(g, b), set.new()), a))
    })
  let nodes = dict.keys(graph) |> list.sort(string.compare)
  case part == 1 {
    False ->
      search([], nodes, graph, [])
      |> list.sort(string.compare)
      |> string.join(",")
    True -> {
      list.fold(nodes, 0, fn(count, a) {
        count
        + list.fold(nodes, 0, fn(count, b) {
          let neighbours = result.unwrap(dict.get(graph, a), set.new())
          case string.compare(a, b) == order.Lt && set.contains(neighbours, b) {
            False -> count
            True ->
              count
              + list.count(nodes, fn(c) {
                string.compare(b, c) == order.Lt
                && set.contains(neighbours, c)
                && set.contains(result.unwrap(dict.get(graph, b), set.new()), c)
                && list.any([a, b, c], fn(v) { string.starts_with(v, "t") })
              })
          }
        })
      })
      |> int.to_string
    }
  }
}
