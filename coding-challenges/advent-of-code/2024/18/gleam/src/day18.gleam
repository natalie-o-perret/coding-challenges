import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn bfs(frontier, seen, blocked, size, depth) {
  case frontier {
    [] -> -1
    _ ->
      case list.contains(frontier, #(size - 1, size - 1)) {
        True -> depth
        False -> {
          let #(next, seen) =
            list.fold(frontier, #([], seen), fn(acc, p) {
              let #(x, y) = p
              list.fold(
                [#(x + 1, y), #(x - 1, y), #(x, y + 1), #(x, y - 1)],
                acc,
                fn(acc, p) {
                  let #(next, seen) = acc
                  let #(x, y) = p
                  case
                    x >= 0
                    && y >= 0
                    && x < size
                    && y < size
                    && !set.contains(blocked, p)
                    && !set.contains(seen, p)
                  {
                    True -> #([p, ..next], set.insert(seen, p))
                    False -> acc
                  }
                },
              )
            })
          bfs(next, seen, blocked, size, depth + 1)
        }
      }
  }
}

fn distance(points, size, prefix) {
  let blocked = points |> list.take(prefix) |> set.from_list
  case
    set.contains(blocked, #(0, 0))
    || set.contains(blocked, #(size - 1, size - 1))
  {
    True -> -1
    False -> bfs([#(0, 0)], set.from_list([#(0, 0)]), blocked, size, 0)
  }
}

fn boundary(points, size, lo, hi) {
  case hi - lo <= 1 {
    True -> hi
    False -> {
      let mid = { lo + hi } / 2
      case distance(points, size, mid) < 0 {
        True -> boundary(points, size, lo, mid)
        False -> boundary(points, size, mid, hi)
      }
    }
  }
}

pub fn solve(text: String, part: Int, size: Int, prefix: Int) -> String {
  let points =
    string.split(string.trim(text), "\n")
    |> list.map(fn(line) {
      let assert [x, y] = string.split(string.trim(line), ",")
      let assert Ok(x) = int.parse(x)
      let assert Ok(y) = int.parse(y)
      let assert True = x >= 0 && y >= 0 && x < size && y < size
      #(x, y)
    })
  case part == 1 {
    True -> distance(points, size, prefix) |> int.to_string
    False -> {
      let assert True = distance(points, size, list.length(points)) < 0
      let index = boundary(points, size, 0, list.length(points))
      let assert Ok(#(x, y)) = list.first(list.drop(points, index - 1))
      int.to_string(x) <> "," <> int.to_string(y)
    }
  }
}
