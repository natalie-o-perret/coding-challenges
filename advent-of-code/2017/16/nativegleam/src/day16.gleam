import gleam/int
import gleam/list
import gleam/string

fn at(xs, n) {
  let assert Ok(x) = list.first(list.drop(xs, n))
  x
}

fn number(s) {
  let assert Ok(n) = int.parse(s)
  let assert True = n >= 0
  n
}

fn cycle_length(p, start, node, count) {
  case node == start {
    True -> count
    False -> cycle_length(p, start, at(p, node), count + 1)
  }
}

fn walk(p, node, count) {
  case count {
    0 -> node
    _ -> walk(p, at(p, node), count - 1)
  }
}

fn power(p, index, rounds) {
  walk(p, index, rounds % cycle_length(p, index, at(p, index), 1))
}

pub fn dance(source: String, size: Int, rounds: Int) -> String {
  let alphabet =
    list.take(string.to_graphemes("abcdefghijklmnopqrstuvwxyz"), size)
  let identity = list.reverse(int.range(0, size, [], fn(xs, n) { [n, ..xs] }))
  let #(positions, labels) =
    list.fold(
      string.split(string.trim(source), ","),
      #(identity, identity),
      fn(state, move) {
        let #(p, l) = state
        let assert [op, ..] = string.to_graphemes(move)
        let args = string.drop_start(move, 1)
        case op {
          "s" -> {
            let shift = number(args) % size
            #(
              list.append(
                list.drop(p, size - shift),
                list.take(p, size - shift),
              ),
              l,
            )
          }
          "x" -> {
            let assert [a, b] = string.split(args, "/")
            let a = number(a)
            let b = number(b)
            let assert True = a < size && b < size
            #(
              list.index_map(p, fn(n, i) {
                case i == a, i == b {
                  True, _ -> at(p, b)
                  _, True -> at(p, a)
                  _, _ -> n
                }
              }),
              l,
            )
          }
          "p" -> {
            let assert [a, b] = string.split(args, "/")
            let indexed = list.index_map(alphabet, fn(name, i) { #(name, i) })
            let assert Ok(#(_, a)) =
              list.find(indexed, fn(entry) { entry.0 == a })
            let assert Ok(#(_, b)) =
              list.find(indexed, fn(entry) { entry.0 == b })
            #(
              p,
              list.map(l, fn(n) {
                case n == a, n == b {
                  True, _ -> b
                  _, True -> a
                  _, _ -> n
                }
              }),
            )
          }
          _ -> panic as "invalid dance move"
        }
      },
    )
  string.concat(
    list.map(identity, fn(i) {
      at(alphabet, power(labels, power(positions, i, rounds), rounds))
    }),
  )
}

pub fn solve(source: String, part: Int) -> String {
  dance(source, 16, case part {
    1 -> 1
    _ -> 1_000_000_000
  })
}
