import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

fn ones(n: Int) -> Int {
  case n {
    0 -> 0
    _ -> n % 2 + ones(n / 2)
  }
}

fn bfs(front, back, seen, favourite, target, reachable) {
  case front {
    [] ->
      case back {
        [] -> {
          let assert True = reachable
          dict.size(seen)
        }
        _ -> bfs(list.reverse(back), [], seen, favourite, target, reachable)
      }
    [#(x, y, d), ..rest] ->
      case !reachable && #(x, y) == target {
        True -> d
        False ->
          case reachable && d == 50 {
            True -> bfs(rest, back, seen, favourite, target, reachable)
            False -> {
              let #(back, seen) =
                list.fold(
                  [#(x - 1, y), #(x + 1, y), #(x, y - 1), #(x, y + 1)],
                  #(back, seen),
                  fn(state, p) {
                    let #(back, seen) = state
                    let #(a, b) = p
                    case
                      a >= 0
                      && b >= 0
                      && !dict.has_key(seen, p)
                      && ones(a * a + 3 * a + 2 * a * b + b + b * b + favourite)
                      % 2
                      == 0
                    {
                      True -> #(
                        [#(a, b, d + 1), ..back],
                        dict.insert(seen, p, Nil),
                      )
                      False -> state
                    }
                  },
                )
              bfs(rest, back, seen, favourite, target, reachable)
            }
          }
      }
  }
}

fn solve(favourite: Int, target: #(Int, Int), reachable: Bool) -> Int {
  let assert True = favourite >= 0
  bfs(
    [#(1, 1, 0)],
    [],
    dict.from_list([#(#(1, 1), Nil)]),
    favourite,
    target,
    reachable,
  )
}

pub fn main() {
  let assert 11 = solve(10, #(7, 4), False)
  let assert 151 = solve(10, #(7, 4), True)
  let assert Ok(n) = int.parse(string.trim(aoc.read_input()))
  let assert Ok(path) = cwd()
  let reachable = case list.reverse(path) {
    [50, 48, 47, ..] -> True
    _ -> False
  }
  io.println("Gleam: " <> int.to_string(solve(n, #(31, 39), reachable)))
}
