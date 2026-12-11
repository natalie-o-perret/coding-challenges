import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

fn number(s) {
  let assert Ok(n) = int.parse(s)
  let assert True = n >= 0
  n
}

fn add(graph, a, b) {
  dict.insert(graph, a, [b, ..result.unwrap(dict.get(graph, a), [])])
}

fn visit(graph, pending, seen) {
  case pending {
    [] -> seen
    [n, ..rest] ->
      case set.contains(seen, n) {
        True -> visit(graph, rest, seen)
        False ->
          visit(
            graph,
            list.append(result.unwrap(dict.get(graph, n), []), rest),
            set.insert(seen, n),
          )
      }
  }
}

fn groups(graph, unseen, count) {
  case unseen {
    [] -> count
    [root, ..] -> {
      let seen = visit(graph, [root], set.new())
      groups(
        graph,
        list.filter(unseen, fn(n) { !set.contains(seen, n) }),
        count + 1,
      )
    }
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let graph =
    list.fold(
      string.split(string.trim(source), "\n"),
      dict.new(),
      fn(graph, line) {
        let assert [a, bs] = string.split(string.trim(line), " <-> ")
        let a = number(a)
        list.fold(string.split(bs, ", "), graph, fn(g, text) {
          let b = number(text)
          add(add(g, a, b), b, a)
        })
      },
    )
  let assert True = dict.has_key(graph, 0)
  case part {
    1 -> set.size(visit(graph, [0], set.new()))
    _ -> groups(graph, dict.keys(graph), 0)
  }
}
