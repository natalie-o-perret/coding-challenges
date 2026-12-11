import gleam/dict
import gleam/list
import gleam/result
import gleam/set
import gleam/string

fn edge(graph, p, q) {
  let neighbours = dict.get(graph, p) |> result.unwrap(set.new())
  dict.insert(graph, p, set.insert(neighbours, q))
}

fn parse(chars, graph, current, stack) {
  case chars {
    [] -> {
      let assert [] = stack
      graph
    }
    [c, ..rest] ->
      case c {
        "N" | "S" | "E" | "W" -> {
          let #(dx, dy) = case c {
            "N" -> #(0, -1)
            "S" -> #(0, 1)
            "E" -> #(1, 0)
            _ -> #(-1, 0)
          }
          let #(graph, next) =
            list.fold(set.to_list(current), #(graph, set.new()), fn(acc, p) {
              let #(g, n) = acc
              let #(x, y) = p
              let q = #(x + dx, y + dy)
              #(g |> edge(p, q) |> edge(q, p), set.insert(n, q))
            })
          parse(rest, graph, next, stack)
        }
        "(" -> parse(rest, graph, current, [#(current, set.new()), ..stack])
        "|" -> {
          let assert [#(start, ends), ..tail] = stack
          parse(rest, graph, start, [#(start, set.union(ends, current)), ..tail])
        }
        ")" -> {
          let assert [#(_, ends), ..tail] = stack
          parse(rest, graph, set.union(ends, current), tail)
        }
        _ -> panic as "Invalid expression"
      }
  }
}

fn bfs(frontier, graph, seen, distance, threshold, maximum, count) {
  case frontier {
    [] -> #(maximum, count)
    _ -> {
      let next =
        list.fold(frontier, set.new(), fn(acc, p) {
          let neighbours = dict.get(graph, p) |> result.unwrap(set.new())
          set.union(acc, set.difference(neighbours, seen))
        })
      bfs(
        set.to_list(next),
        graph,
        set.union(seen, next),
        distance + 1,
        threshold,
        distance,
        count
          + case distance >= threshold {
          True -> list.length(frontier)
          False -> 0
        },
      )
    }
  }
}

pub fn solve(source: String, threshold: Int) -> #(Int, Int) {
  let chars = source |> string.trim |> string.to_graphemes
  let assert ["^", ..chars] = chars
  let assert ["$", ..reverse] = list.reverse(chars)
  let graph =
    parse(list.reverse(reverse), dict.new(), set.from_list([#(0, 0)]), [])
  bfs([#(0, 0)], graph, set.from_list([#(0, 0)]), 0, threshold, 0, 0)
}

pub fn check() {
  let assert #(5, 0) = solve("^(E|NNNN)SSSS$", 1000)
  let assert #(1001, 2) = solve("^" <> string.repeat("E", 1001) <> "$", 1000)
  let assert #(3, 0) = solve("^WNE$", 1000)
  let assert #(10, 0) = solve("^ENWWW(NEEE|SSE(EE|N))$", 1000)
  let assert #(3, 4) = solve("^N(E|W)N$", 2)
  let assert #(3, 0) = solve("^N(E|)N$", 1000)
}
