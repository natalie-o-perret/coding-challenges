import gleam/dict
import gleam/int
import gleam/list
import gleam/string

type Heap {
  Empty
  Node(Int, #(Int, Int, Int), List(Heap))
}

fn merge(a, b) {
  case a, b {
    Empty, _ -> b
    _, Empty -> a
    Node(ta, pa, ca), Node(tb, pb, cb) ->
      case ta <= tb {
        True -> Node(ta, pa, [b, ..ca])
        False -> Node(tb, pb, [a, ..cb])
      }
  }
}

fn pairs(children) {
  case children {
    [] -> Empty
    [a] -> a
    [a, b, ..rest] -> merge(merge(a, b), pairs(rest))
  }
}

fn erode(x, y, depth, tx, ty, cache) {
  case dict.get(cache, #(x, y)) {
    Ok(v) -> #(v, cache)
    Error(_) -> {
      let #(geo, cache) = case x, y {
        0, 0 -> #(0, cache)
        _, _ if x == tx && y == ty -> #(0, cache)
        _, 0 -> #(x * 16_807, cache)
        0, _ -> #(y * 48_271, cache)
        _, _ -> {
          let #(a, cache) = erode(x - 1, y, depth, tx, ty, cache)
          let #(b, cache) = erode(x, y - 1, depth, tx, ty, cache)
          #(a * b, cache)
        }
      }
      let v = { geo + depth } % 20_183
      #(v, dict.insert(cache, #(x, y), v))
    }
  }
}

fn offer(heap, distances, p, time) {
  let better = case dict.get(distances, p) {
    Ok(old) -> time < old
    Error(_) -> True
  }
  case better {
    True -> #(merge(heap, Node(time, p, [])), dict.insert(distances, p, time))
    False -> #(heap, distances)
  }
}

fn search(heap, distances, cache, depth, tx, ty) {
  let assert Node(time, p, children) = heap
  let heap = pairs(children)
  let assert Ok(best) = dict.get(distances, p)
  case time != best {
    True -> search(heap, distances, cache, depth, tx, ty)
    False -> {
      let #(x, y, tool) = p
      case p == #(tx, ty, 1) {
        True -> time
        False -> {
          let #(v, cache) = erode(x, y, depth, tx, ty, cache)
          let #(heap, distances) =
            offer(heap, distances, #(x, y, 3 - v % 3 - tool), time + 7)
          let #(heap, distances, cache) =
            list.fold(
              [#(x - 1, y), #(x + 1, y), #(x, y - 1), #(x, y + 1)],
              #(heap, distances, cache),
              fn(acc, n) {
                let #(h, d, c) = acc
                let #(nx, ny) = n
                case nx >= 0 && ny >= 0 {
                  False -> acc
                  True -> {
                    let #(v, c) = erode(nx, ny, depth, tx, ty, c)
                    case v % 3 != tool {
                      False -> #(h, d, c)
                      True -> {
                        let #(h, d) = offer(h, d, #(nx, ny, tool), time + 1)
                        #(h, d, c)
                      }
                    }
                  }
                }
              },
            )
          search(heap, distances, cache, depth, tx, ty)
        }
      }
    }
  }
}

fn solve_mode(source: String, risk_only: Bool) -> #(Int, Int) {
  let assert [d, t] =
    source |> string.trim |> string.split("\n") |> list.map(string.trim_end)
  let assert True = string.starts_with(d, "depth: ")
  let assert True = string.starts_with(t, "target: ")
  let d = string.drop_start(d, 7)
  let t = string.drop_start(t, 8)
  let assert Ok(depth) = int.parse(d)
  let assert [xs, ys] = string.split(t, ",")
  let assert Ok(tx) = int.parse(xs)
  let assert Ok(ty) = int.parse(ys)
  let assert True = depth >= 0 && tx >= 0 && ty >= 0
  let #(risk, cache) =
    int.range(0, ty + 1, #(0, dict.new()), fn(acc, y) {
      int.range(0, tx + 1, acc, fn(acc, x) {
        let #(risk, cache) = acc
        let #(v, cache) = erode(x, y, depth, tx, ty, cache)
        #(risk + v % 3, cache)
      })
    })
  case risk_only {
    True -> #(risk, 0)
    False -> {
      let assert True = depth % 20_183 % 3 != 1
      #(
        risk,
        search(
          Node(0, #(0, 0, 1), []),
          dict.from_list([#(#(0, 0, 1), 0)]),
          cache,
          depth,
          tx,
          ty,
        ),
      )
    }
  }
}

pub fn solve(source: String) -> #(Int, Int) {
  solve_mode(source, False)
}

pub fn risk(source: String) -> Int {
  solve_mode(source, True).0
}

pub fn check() {
  let assert 1 = risk("depth: 1\ntarget: 0,0")
  let assert #(11, 9) = solve("depth: 27\ntarget: 2,5")
  let assert #(114, 45) = solve("depth: 510\ntarget: 10,10")
  let assert #(0, 0) = solve("depth: 0\ntarget: 0,0")
  let assert #(6, 2) = solve("depth: 2\ntarget: 1,1")
}
