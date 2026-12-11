import gleam/int
import gleam/list
import gleam/result
import gleam/string

fn letter(s: String) -> Bool {
  case string.to_utf_codepoints(s) |> list.map(string.utf_codepoint_to_int) {
    [n] if n >= 65 && n <= 90 -> True
    _ -> False
  }
}

fn parse(lines: List(String), edges: List(#(String, String))) {
  case lines {
    [] -> Ok(edges)
    [line, ..rest] -> {
      case string.split(line, " ") {
        [
          "Step",
          a,
          "must",
          "be",
          "finished",
          "before",
          "step",
          b,
          "can",
          "begin.",
        ] -> {
          case letter(a) && letter(b) {
            True -> parse(rest, [#(a, b), ..edges])
            False -> Error(Nil)
          }
        }
        _ -> Error(Nil)
      }
    }
  }
}

fn schedule(
  nodes: List(String),
  edges: List(#(String, String)),
  workers: Int,
  base: Int,
  done: List(String),
  active: List(#(String, Int)),
  order: String,
  time: Int,
) -> Result(#(String, Int), Nil) {
  case list.length(done) == list.length(nodes) {
    True -> Ok(#(order, time))
    False -> {
      let ready =
        list.filter(nodes, fn(n) {
          !list.contains(done, n)
          && !list.any(active, fn(job) { job.0 == n })
          && list.all(edges, fn(edge) {
            edge.1 != n || list.contains(done, edge.0)
          })
        })
        |> list.take(workers - list.length(active))
      let active =
        list.fold(ready, active, fn(jobs, n) {
          let assert [code] = string.to_utf_codepoints(n)
          [#(n, time + base + string.utf_codepoint_to_int(code) - 64), ..jobs]
        })
      case active {
        [] -> Error(Nil)
        [first, ..rest] -> {
          let next = list.fold(rest, first.1, fn(t, job) { int.min(t, job.1) })
          let finished =
            list.filter(active, fn(job) { job.1 == next })
            |> list.map(fn(job) { job.0 })
            |> list.sort(string.compare)
          schedule(
            nodes,
            edges,
            workers,
            base,
            list.append(done, finished),
            list.filter(active, fn(job) { job.1 != next }),
            order <> string.concat(finished),
            next,
          )
        }
      }
    }
  }
}

pub fn solve(
  source: String,
  workers: Int,
  base: Int,
) -> Result(#(String, Int), Nil) {
  case workers < 1 || base < 0 {
    True -> Error(Nil)
    False -> {
      let lines =
        source
        |> string.replace("\r\n", "\n")
        |> string.split("\n")
        |> list.reverse
      let lines = case lines {
        ["", ..rest] -> list.reverse(rest)
        _ -> list.reverse(lines)
      }
      use edges <- result.try(parse(lines, []))
      let nodes =
        list.flat_map(edges, fn(edge) { [edge.0, edge.1] })
        |> list.unique
        |> list.sort(string.compare)
      schedule(nodes, edges, workers, base, [], [], "", 0)
    }
  }
}

pub fn checks() {
  let sample =
    ["CA", "CF", "AB", "AD", "BE", "DE", "FE"]
    |> list.map(fn(pair) {
      let assert [a, b] = string.to_graphemes(pair)
      "Step " <> a <> " must be finished before step " <> b <> " can begin."
    })
    |> string.join("\n")
  let assert Ok(#("CABDFE", _)) = solve(sample, 1, 0)
  let assert Ok(#(_, 15)) = solve(sample, 2, 0)
  let simultaneous =
    "Step A must be finished before step D can begin.\nStep B must be finished before step C can begin.\nStep D must be finished before step E can begin.\nStep C must be finished before step E can begin."
  let assert Ok(#(_, 10)) = solve(simultaneous, 2, 0)
  let assert Error(Nil) =
    solve("Step A must be finished before step A can begin.", 1, 0)
}
