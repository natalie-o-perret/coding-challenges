import gleam/bit_array
import gleam/dict.{type Dict}
import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/order.{type Order, Eq, Gt, Lt}
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Point =
  #(Int, Int)

const directions = [#(1, 0), #(0, 1), #(-1, 0), #(0, -1)]

fn need(ok: Bool) {
  let assert True = ok
}

fn at(xs: List(a), n: Int) -> a {
  need(n >= 0)
  let assert [x, ..rest] = xs
  case n {
    0 -> x
    _ -> at(rest, n - 1)
  }
}

fn find_index(xs: List(a), predicate: fn(a) -> Bool) -> Result(Int, Nil) {
  index_loop(xs, predicate, 0)
}

fn index_loop(
  xs: List(a),
  predicate: fn(a) -> Bool,
  i: Int,
) -> Result(Int, Nil) {
  case xs {
    [] -> Error(Nil)
    [x, ..rest] ->
      case predicate(x) {
        True -> Ok(i)
        False -> index_loop(rest, predicate, i + 1)
      }
  }
}

fn get(m: Dict(a, b), k: a) -> b {
  let assert Ok(v) = dict.get(m, k)
  v
}

fn value(m: Dict(a, Int), k: a) -> Int {
  result.unwrap(dict.get(m, k), 0)
}

fn member(xs: List(a), x: a) -> Bool {
  list.contains(xs, x)
}

fn size(xs: List(a)) -> Int {
  list.length(xs)
}

fn range(lo: Int, hi: Int) -> List(Int) {
  range_loop(lo, hi, [])
}

fn range_loop(lo: Int, hi: Int, out: List(Int)) -> List(Int) {
  case lo >= hi {
    True -> list.reverse(out)
    False -> range_loop(lo + 1, hi, [lo, ..out])
  }
}

fn mod(a: Int, b: Int) -> Int {
  { a % b + b } % b
}

fn abs(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

fn min(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn max(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}

fn numbers(s: String) -> List(Int) {
  number_scan(string.to_graphemes(s), "", [])
}

fn flush_number(token: String, out: List(Int)) -> List(Int) {
  case token {
    "" | "-" -> out
    _ -> [number(token), ..out]
  }
}

fn digit(c: String) -> Bool {
  member(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
}

fn number_scan(cs: List(String), token: String, out: List(Int)) -> List(Int) {
  case cs {
    [] -> list.reverse(flush_number(token, out))
    [c, ..rest] ->
      case digit(c) {
        True -> number_scan(rest, token <> c, out)
        False ->
          case c {
            "-" -> number_scan(rest, "-", flush_number(token, out))
            _ -> number_scan(rest, "", flush_number(token, out))
          }
      }
  }
}

fn sum(xs: List(Int)) -> Int {
  list.fold(xs, 0, fn(a, b) { a + b })
}

fn product(xs: List(Int)) -> Int {
  list.fold(xs, 1, fn(a, b) { a * b })
}

fn fields(s: String) -> List(String) {
  s |> string.split(" ") |> list.filter(fn(x) { x != "" })
}

fn lines(s: String) -> List(String) {
  string.split(s, "\n")
}

type Grid {
  Grid(cells: Dict(Point, String), w: Int, h: Int)
}

fn grid(s: String) -> Grid {
  let rows = lines(s)
  let w = string.length(at(rows, 0))
  need(w > 0 && list.all(rows, fn(r) { string.length(r) == w }))
  let cells =
    list.index_fold(rows, dict.new(), fn(out, r, y) {
      list.index_fold(string.to_graphemes(r), out, fn(out, c, x) {
        dict.insert(out, #(x, y), c)
      })
    })
  Grid(cells, w, size(rows))
}

fn cell(g: Grid, p: Point) -> String {
  result.unwrap(dict.get(g.cells, p), "#")
}

fn add(p: Point, d: Point) -> Point {
  #(p.0 + d.0, p.1 + d.1)
}

fn in_grid(g: Grid, p: Point) -> Bool {
  p.0 >= 0 && p.1 >= 0 && p.0 < g.w && p.1 < g.h
}

pub fn solve(day: Int, part: Int, input: String) -> Int {
  let s = input |> string.replace("\r\n", "\n") |> string.trim_end
  case day {
    1 -> calibration(s, part)
    2 -> cubes(s, part)
    3 -> schematic(s, part)
    4 -> cards(s, part)
    5 -> almanac(s, part)
    6 -> races(s, part)
    7 -> camel(s, part)
    8 -> desert(s, part)
    9 -> history(s, part)
    10 -> pipes(s, part)
    11 -> galaxies(s, part)
    12 -> springs(s, part)
    13 -> mirrors(s, part)
    14 -> rocks(s, part)
    15 -> lenses(s, part)
    16 -> beams(s, part)
    17 -> crucible(s, part)
    18 -> lagoon(s, part)
    19 -> workflows(s, part)
    20 -> pulses(s, part)
    21 ->
      garden(
        s,
        case part {
          1 -> 64
          _ -> 26_501_365
        },
        part == 2,
      )
    22 -> bricks(s, part)
    23 -> hike(s, part)
    24 ->
      case part {
        1 -> intersections(s, 200_000_000_000_000, 400_000_000_000_000)
        _ -> rock(s)
      }
    25 -> {
      need(part == 1)
      cut(s)
    }
    _ -> panic as "Invalid day"
  }
}

fn calibration(s: String, part: Int) -> Int {
  let words = [
    "zero",
    "one",
    "two",
    "three",
    "four",
    "five",
    "six",
    "seven",
    "eight",
    "nine",
  ]
  sum(
    list.map(lines(s), fn(line) {
      let cs = string.to_graphemes(line)
      let ds =
        list.flat_map(range(0, size(cs)), fn(i) {
          let c = at(cs, i)
          case digit(c) {
            True -> [number(c)]
            False ->
              case part {
                1 -> []
                _ ->
                  list.filter(range(1, 10), fn(n) {
                    string.starts_with(
                      string.concat(list.drop(cs, i)),
                      at(words, n),
                    )
                  })
              }
          }
        })
      need(ds != [])
      10 * at(ds, 0) + at(list.reverse(ds), 0)
    }),
  )
}

fn cubes(s: String, part: Int) -> Int {
  sum(
    list.map(lines(s), fn(line) {
      let halves = string.split(line, ":")
      let maxima =
        list.fold(
          string.split(at(halves, 1), ";"),
          dict.from_list([#("red", 0), #("green", 0), #("blue", 0)]),
          fn(mx, draw) {
            let counts =
              list.fold(string.split(draw, ","), dict.new(), fn(cs, raw) {
                let f = fields(string.trim(raw))
                let c = at(f, 1)
                need(member(["red", "green", "blue"], c))
                let n = number(at(f, 0))
                need(n >= 0)
                dict.insert(cs, c, value(cs, c) + n)
              })
            list.fold(dict.to_list(mx), mx, fn(out, pair) {
              dict.insert(out, pair.0, max(pair.1, value(counts, pair.0)))
            })
          },
        )
      case part {
        1 ->
          case
            get(maxima, "red") <= 12
            && get(maxima, "green") <= 13
            && get(maxima, "blue") <= 14
          {
            True -> at(numbers(at(halves, 0)), 0)
            False -> 0
          }
        _ -> product(dict.values(maxima))
      }
    }),
  )
}

fn schematic(s: String, part: Int) -> Int {
  let g = grid(s)
  let records =
    list.flat_map(range(0, g.h), fn(y) { schematic_row(g, y, 0, []) })
  case part {
    1 ->
      sum(
        list.map(records, fn(r) {
          case r.1 == [] {
            True -> 0
            False -> r.0
          }
        }),
      )
    _ -> {
      let adjacent =
        list.fold(records, dict.new(), fn(out, r) {
          list.fold(r.1, out, fn(out, p) {
            dict.insert(out, p, [r.0, ..result.unwrap(dict.get(out, p), [])])
          })
        })
      sum(
        list.map(dict.to_list(adjacent), fn(kv) {
          case cell(g, kv.0) == "*" && size(kv.1) == 2 {
            True -> product(kv.1)
            False -> 0
          }
        }),
      )
    }
  }
}

fn number_end(g: Grid, y: Int, x: Int) -> Int {
  case x < g.w && digit(cell(g, #(x, y))) {
    True -> number_end(g, y, x + 1)
    False -> x
  }
}

fn schematic_row(
  g: Grid,
  y: Int,
  x: Int,
  out: List(#(Int, List(Point))),
) -> List(#(Int, List(Point))) {
  case x >= g.w {
    True -> out
    False ->
      case digit(cell(g, #(x, y))) {
        False -> schematic_row(g, y, x + 1, out)
        True -> {
          let end = number_end(g, y, x)
          let n =
            number(
              string.concat(
                list.map(range(x, end), fn(xx) { cell(g, #(xx, y)) }),
              ),
            )
          let symbols =
            list.flat_map(range(max(0, y - 1), min(g.h, y + 2)), fn(yy) {
              list.filter_map(range(max(0, x - 1), min(g.w, end + 1)), fn(xx) {
                let c = cell(g, #(xx, yy))
                case c != "." && !digit(c) {
                  True -> Ok(#(xx, yy))
                  False -> Error(Nil)
                }
              })
            })
          schematic_row(g, y, end, [#(n, symbols), ..out])
        }
      }
  }
}

fn cards(s: String, part: Int) -> Int {
  let ls = lines(s)
  let copies = dict.from_list(list.map(range(0, size(ls)), fn(i) { #(i, 1) }))
  let result =
    list.index_fold(ls, #(0, copies), fn(acc, line, i) {
      let halves = string.split(at(string.split(line, ":"), 1), "|")
      let n =
        set.size(set.intersection(
          set.from_list(numbers(at(halves, 0))),
          set.from_list(numbers(at(halves, 1))),
        ))
      let points = case n > 0 {
        True -> product(list.repeat(2, n - 1))
        False -> 0
      }
      #(
        acc.0 + points,
        list.fold(range(i + 1, min(size(ls), i + n + 1)), acc.1, fn(cs, j) {
          dict.insert(cs, j, value(cs, j) + value(acc.1, i))
        }),
      )
    })
  case part {
    1 -> result.0
    _ -> sum(dict.values(result.1))
  }
}

type Interval {
  Interval(lo: Int, hi: Int)
}

fn map_interval(interval: Interval, rules: List(List(Int))) -> List(Interval) {
  let result =
    list.fold(rules, #([interval], []), fn(acc, r) {
      need(size(r) == 3 && at(r, 2) >= 0)
      list.fold(acc.0, #([], acc.1), fn(out, p) {
        let x = max(p.lo, at(r, 1))
        let y = min(p.hi, at(r, 1) + at(r, 2))
        case x < y {
          False -> #([p, ..out.0], out.1)
          True -> {
            let rest = case p.lo < x {
              True -> [Interval(p.lo, x), ..out.0]
              False -> out.0
            }
            let rest = case y < p.hi {
              True -> [Interval(y, p.hi), ..rest]
              False -> rest
            }
            #(rest, [
              Interval(x + at(r, 0) - at(r, 1), y + at(r, 0) - at(r, 1)),
              ..out.1
            ])
          }
        }
      })
    })
  list.append(result.0, result.1)
}

fn almanac(s: String, part: Int) -> Int {
  let blocks = string.split(s, "\n\n")
  let seeds = numbers(at(blocks, 0))
  need(part == 1 || size(seeds) % 2 == 0)
  let ranges = case part {
    1 -> list.map(seeds, fn(n) { Interval(n, n + 1) })
    _ ->
      list.filter_map(range(0, size(seeds) / 2), fn(i) {
        let a = at(seeds, 2 * i)
        let n = at(seeds, 2 * i + 1)
        case n > 0 {
          True -> Ok(Interval(a, a + n))
          False -> Error(Nil)
        }
      })
  }
  let ranges =
    list.fold(list.drop(blocks, 1), ranges, fn(rs, block) {
      let rules = list.map(list.drop(lines(block), 1), numbers)
      list.flat_map(rs, fn(p) { map_interval(p, rules) })
    })
  list.fold(ranges, at(ranges, 0).lo, fn(n, r) { min(n, r.lo) })
}

fn race(t: Int, d: Int, lo: Int, hi: Int) -> Int {
  case lo >= hi {
    True -> max(0, t - 2 * lo + 1)
    False -> {
      let mid = { lo + hi } / 2
      case mid * { t - mid } > d {
        True -> race(t, d, lo, mid)
        False -> race(t, d, mid + 1, hi)
      }
    }
  }
}

fn races(s: String, part: Int) -> Int {
  let vs =
    list.map(lines(s), fn(l) {
      case part {
        1 -> numbers(l)
        _ -> [number(string.concat(list.filter(string.to_graphemes(l), digit)))]
      }
    })
  need(size(vs) == 2 && size(at(vs, 0)) == size(at(vs, 1)))
  product(
    list.map(list.zip(at(vs, 0), at(vs, 1)), fn(p) {
      race(p.0, p.1, 0, p.0 / 2 + 1)
    }),
  )
}

fn lex(a: List(Int), b: List(Int)) -> Order {
  case a, b {
    [], [] -> Eq
    [], _ -> Lt
    _, [] -> Gt
    [x, ..xs], [y, ..ys] ->
      case int.compare(x, y) {
        Eq -> lex(xs, ys)
        o -> o
      }
  }
}

fn camel(s: String, part: Int) -> Int {
  let order =
    string.to_graphemes(case part {
      1 -> "23456789TJQKA"
      _ -> "J23456789TQKA"
    })
  let hands =
    list.map(lines(s), fn(l) {
      let f = fields(l)
      let hand = string.to_graphemes(at(f, 0))
      need(size(hand) == 5)
      let counts =
        list.fold(hand, dict.new(), fn(cs, c) {
          dict.insert(cs, c, value(cs, c) + 1)
        })
      let jokers = case part {
        2 -> value(counts, "J")
        _ -> 0
      }
      let cs = case part {
        2 -> dict.delete(counts, "J")
        _ -> counts
      }
      let groups = list.reverse(list.sort(dict.values(cs), int.compare))
      let groups = case groups {
        [] -> [jokers]
        [n, ..rest] -> [n + jokers, ..rest]
      }
      let ranks =
        list.map(hand, fn(c) {
          let assert Ok(i) = find_index(order, fn(x) { x == c })
          i
        })
      #(
        list.append(list.take(list.append(groups, list.repeat(0, 5)), 5), ranks),
        number(at(f, 1)),
      )
    })
  let sorted = list.sort(hands, fn(a, b) { lex(a.0, b.0) })
  list.index_fold(sorted, 0, fn(total, hand, i) { total + { i + 1 } * hand.1 })
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> abs(a)
    _ -> gcd(b, mod(a, b))
  }
}

fn egcd(a: Int, b: Int) -> #(Int, Int, Int) {
  case b {
    0 -> #(a, 1, 0)
    _ -> {
      let r = egcd(b, mod(a, b))
      #(r.0, r.2, r.1 - a / b * r.2)
    }
  }
}

fn crt(c: #(Int, Int), b: Int, n: Int) -> Result(#(Int, Int), Nil) {
  let g = gcd(c.1, n)
  case mod(b - c.0, g) {
    0 -> {
      let q = n / g
      let inv = egcd(c.1 / g, q).1
      let modulus = c.1 * q
      Ok(#(mod(c.0 + c.1 * mod({ b - c.0 } / g * inv, q), modulus), modulus))
    }
    _ -> Error(Nil)
  }
}

fn at_least(c: #(Int, Int), minimum: Int) -> Int {
  c.0 + max(0, { minimum - c.0 + c.1 - 1 } / c.1) * c.1
}

fn combine(
  cs: List(#(Int, Int)),
  period: Int,
  rs: List(Int),
) -> List(#(Int, Int)) {
  list.flat_map(cs, fn(c) { list.filter_map(rs, fn(r) { crt(c, r, period) }) })
  |> set.from_list
  |> set.to_list
}

type DesertCycle {
  DesertCycle(mu: Int, period: Int, hits: List(Int))
}

fn desert_cycle(
  node: String,
  t: Int,
  steps: List(String),
  graph: Dict(String, #(String, String)),
  seen: Dict(#(String, Int), Int),
  hits: List(Int),
  part: Int,
) -> DesertCycle {
  let key = #(node, mod(t, size(steps)))
  case dict.get(seen, key) {
    Ok(mu) -> DesertCycle(mu, t - mu, hits)
    Error(_) -> {
      let hits = case
        { part == 1 && node == "ZZZ" }
        || { part == 2 && string.ends_with(node, "Z") }
      {
        True -> [t, ..hits]
        False -> hits
      }
      let pair = get(graph, node)
      let next = case at(steps, mod(t, size(steps))) {
        "L" -> pair.0
        "R" -> pair.1
        _ -> panic as "Invalid direction"
      }
      desert_cycle(
        next,
        t + 1,
        steps,
        graph,
        dict.insert(seen, key, t),
        hits,
        part,
      )
    }
  }
}

fn desert(s: String, part: Int) -> Int {
  let ls = lines(s)
  let steps = string.to_graphemes(at(ls, 0))
  need(steps != [])
  let graph =
    list.fold(
      list.filter(list.drop(ls, 1), fn(l) { l != "" }),
      dict.new(),
      fn(out, l) {
        let ns =
          fields(
            l
            |> string.replace("=", " ")
            |> string.replace("(", " ")
            |> string.replace(")", " ")
            |> string.replace(",", " "),
          )
        need(size(ns) == 3)
        dict.insert(out, at(ns, 0), #(at(ns, 1), at(ns, 2)))
      },
    )
  let starts = case part {
    1 -> ["AAA"]
    _ -> list.filter(dict.keys(graph), fn(n) { string.ends_with(n, "A") })
  }
  let cycles =
    list.map(starts, fn(n) {
      desert_cycle(n, 0, steps, graph, dict.new(), [], part)
    })
  let threshold = list.fold(cycles, 0, fn(n, c) { max(n, c.mu) })
  case
    list.find(range(0, threshold), fn(t) {
      list.all(cycles, fn(c) {
        case t < c.mu {
          True -> member(c.hits, t)
          False ->
            list.any(c.hits, fn(h) { h >= c.mu && mod(t - h, c.period) == 0 })
        }
      })
    })
  {
    Ok(t) -> t
    Error(_) -> {
      let cs =
        list.fold(cycles, [#(0, 1)], fn(cs, c) {
          combine(
            cs,
            c.period,
            list.map(list.filter(c.hits, fn(h) { h >= c.mu }), fn(h) {
              mod(h, c.period)
            }),
          )
        })
      need(cs != [])
      list.fold(cs, at_least(at(cs, 0), threshold), fn(n, c) {
        min(n, at_least(c, threshold))
      })
    }
  }
}

fn differences(row: List(Int)) -> List(Int) {
  case row {
    [a, b, ..rest] -> [b - a, ..differences([b, ..rest])]
    _ -> []
  }
}

fn history_row(row: List(Int), total: Int) -> Int {
  case row {
    [] -> total
    _ -> history_row(differences(row), total + at(list.reverse(row), 0))
  }
}

fn history(s: String, part: Int) -> Int {
  sum(
    list.map(lines(s), fn(l) {
      let row = numbers(l)
      history_row(
        case part {
          1 -> row
          _ -> list.reverse(row)
        },
        0,
      )
    }),
  )
}

fn pipe_exits(c: String) -> List(Int) {
  case c {
    "|" -> [1, 3]
    "-" -> [0, 2]
    "L" -> [0, 3]
    "J" -> [2, 3]
    "7" -> [1, 2]
    "F" -> [0, 1]
    _ -> []
  }
}

fn pipe_path(
  g: Grid,
  start: Point,
  connections: List(Int),
  current: Point,
  previous: Point,
  seen: Set(Point),
  path: List(Point),
) -> List(Point) {
  let exits = case current == start {
    True -> connections
    False -> pipe_exits(cell(g, current))
  }
  let assert Ok(next) =
    list.find(list.map(exits, fn(d) { add(current, at(directions, d)) }), fn(p) {
      p != previous
    })
  case next == start {
    True -> list.reverse(path)
    False -> {
      need(!set.contains(seen, next))
      pipe_path(g, start, connections, next, current, set.insert(seen, next), [
        next,
        ..path
      ])
    }
  }
}

fn pipes(s: String, part: Int) -> Int {
  let g = grid(s)
  let starts =
    list.map(list.filter(dict.to_list(g.cells), fn(kv) { kv.1 == "S" }), fn(kv) {
      kv.0
    })
  need(size(starts) == 1)
  let start = at(starts, 0)
  let connections =
    list.filter(range(0, 4), fn(d) {
      let p = add(start, at(directions, d))
      in_grid(g, p) && member(pipe_exits(cell(g, p)), mod(d + 2, 4))
    })
  need(size(connections) == 2)
  let path =
    pipe_path(g, start, connections, start, #(-1, -1), set.from_list([start]), [
      start,
    ])
  let area =
    abs(
      sum(
        list.map(
          list.zip(path, list.append(list.drop(path, 1), [start])),
          fn(pair) { pair.0.0 * pair.1.1 - pair.0.1 * pair.1.0 },
        ),
      ),
    )
  case part {
    1 -> size(path) / 2
    _ -> { area - size(path) + 2 } / 2
  }
}

fn galaxies(s: String, part: Int) -> Int {
  let g = grid(s)
  let ps =
    list.map(list.filter(dict.to_list(g.cells), fn(kv) { kv.1 == "#" }), fn(kv) {
      kv.0
    })
  let ex =
    list.filter(range(0, g.w), fn(x) { !list.any(ps, fn(p) { p.0 == x }) })
  let ey =
    list.filter(range(0, g.h), fn(y) { !list.any(ps, fn(p) { p.1 == y }) })
  let scale = case part {
    1 -> 1
    _ -> 999_999
  }
  let ps =
    list.map(ps, fn(p) {
      #(
        p.0 + scale * size(list.filter(ex, fn(e) { e < p.0 })),
        p.1 + scale * size(list.filter(ey, fn(e) { e < p.1 })),
      )
    })
  list.index_fold(ps, 0, fn(total, p, i) {
    total
    + sum(
      list.map(list.drop(ps, i + 1), fn(q) { abs(p.0 - q.0) + abs(p.1 - q.1) }),
    )
  })
}

fn spring_visit(
  p: List(String),
  gs: List(Int),
  i: Int,
  j: Int,
  run: Int,
  memo: Dict(#(Int, Int, Int), Int),
) -> #(Int, Dict(#(Int, Int, Int), Int)) {
  case i == size(p) {
    True -> #(
      case
        { j == size(gs) && run == 0 }
        || { j == size(gs) - 1 && run == at(list.append(gs, [0]), j) }
      {
        True -> 1
        False -> 0
      },
      memo,
    )
    False -> {
      let key = #(i, j, run)
      case dict.get(memo, key) {
        Ok(v) -> #(v, memo)
        Error(_) -> {
          let c = at(p, i)
          need(member([".", "#", "?"], c))
          let first = case member([".", "?"], c) {
            False -> #(0, memo)
            True ->
              case run == 0 {
                True -> spring_visit(p, gs, i + 1, j, 0, memo)
                False ->
                  case j < size(gs) && run == at(list.append(gs, [0]), j) {
                    True -> spring_visit(p, gs, i + 1, j + 1, 0, memo)
                    False -> #(0, memo)
                  }
              }
          }
          let second = case
            member(["#", "?"], c)
            && j < size(gs)
            && run < at(list.append(gs, [0]), j)
          {
            True -> spring_visit(p, gs, i + 1, j, run + 1, first.1)
            False -> #(0, first.1)
          }
          let answer = first.0 + second.0
          #(answer, dict.insert(second.1, key, answer))
        }
      }
    }
  }
}

fn springs(s: String, part: Int) -> Int {
  sum(
    list.map(lines(s), fn(l) {
      let f = fields(l)
      let n = case part {
        1 -> 1
        _ -> 5
      }
      let p =
        list.repeat(at(f, 0), n) |> string.join("?") |> string.to_graphemes
      let gs = list.flatten(list.repeat(numbers(at(f, 1)), n))
      need(list.all(gs, fn(g) { g > 0 }))
      spring_visit(p, gs, 0, 0, 0, dict.new()).0
    }),
  )
}

fn mirrors(s: String, part: Int) -> Int {
  sum(
    list.map(string.split(s, "\n\n"), fn(block) {
      let g = grid(block)
      let found =
        list.flat_map([0, 1], fn(axis) {
          let length = case axis {
            0 -> g.h
            _ -> g.w
          }
          let width = case axis {
            0 -> g.w
            _ -> g.h
          }
          list.filter_map(range(1, length), fn(pivot) {
            let wrong =
              sum(
                list.flat_map(range(0, min(pivot, length - pivot)), fn(i) {
                  list.map(range(0, width), fn(j) {
                    let a = case axis {
                      0 -> #(j, pivot - i - 1)
                      _ -> #(pivot - i - 1, j)
                    }
                    let b = case axis {
                      0 -> #(j, pivot + i)
                      _ -> #(pivot + i, j)
                    }
                    case cell(g, a) != cell(g, b) {
                      True -> 1
                      False -> 0
                    }
                  })
                }),
              )
            case wrong == part - 1 {
              True ->
                Ok(
                  pivot
                  * case axis {
                    0 -> 100
                    _ -> 1
                  },
                )
              False -> Error(Nil)
            }
          })
        })
      need(size(found) == 1)
      at(found, 0)
    }),
  )
}

fn roll(g: Grid, p: Point, d: Point) -> Point {
  let next = add(p, d)
  case in_grid(g, next) && cell(g, next) == "." {
    True -> roll(g, next, d)
    False -> p
  }
}

fn tilt(g: Grid, d: Int) -> Grid {
  let dir = at(directions, d)
  let ys = case dir.1 > 0 {
    True -> list.reverse(range(0, g.h))
    False -> range(0, g.h)
  }
  let xs = case dir.0 > 0 {
    True -> list.reverse(range(0, g.w))
    False -> range(0, g.w)
  }
  list.fold(ys, g, fn(g, y) {
    list.fold(xs, g, fn(g, x) {
      let p = #(x, y)
      case cell(g, p) {
        "O" -> {
          let q = roll(g, p, dir)
          Grid(dict.insert(dict.insert(g.cells, p, "."), q, "O"), g.w, g.h)
        }
        _ -> g
      }
    })
  })
}

fn spin(g: Grid, t: Int, seen: Dict(List(String), Int)) -> Grid {
  case t == 1_000_000_000 {
    True -> g
    False -> {
      let key =
        list.map(range(0, g.h), fn(y) {
          string.concat(list.map(range(0, g.w), fn(x) { cell(g, #(x, y)) }))
        })
      let skip = case dict.get(seen, key) {
        Ok(old) -> { 1_000_000_000 - t } / { t - old }
        Error(_) -> 0
      }
      case skip > 0 {
        True -> spin(g, t + skip * { t - get(seen, key) }, dict.new())
        False ->
          spin(
            list.fold([3, 2, 1, 0], g, tilt),
            t + 1,
            dict.insert(seen, key, t),
          )
      }
    }
  }
}

fn rocks(s: String, part: Int) -> Int {
  let g = grid(s)
  let g = case part {
    1 -> tilt(g, 3)
    _ -> spin(g, 0, dict.new())
  }
  sum(
    list.map(dict.to_list(g.cells), fn(kv) {
      case kv.1 {
        "O" -> g.h - kv.0.1
        _ -> 0
      }
    }),
  )
}

fn holiday_hash(s: String) -> Int {
  list.fold(string.to_utf_codepoints(s), 0, fn(n, c) {
    mod({ n + string.utf_codepoint_to_int(c) } * 17, 256)
  })
}

fn replace_lens(
  box: List(#(String, Int)),
  label: String,
  focal: Int,
) -> List(#(String, Int)) {
  case box {
    [] -> [#(label, focal)]
    [pair, ..rest] ->
      case pair.0 == label {
        True -> [#(label, focal), ..rest]
        False -> [pair, ..replace_lens(rest, label, focal)]
      }
  }
}

fn lenses(s: String, part: Int) -> Int {
  let instructions = string.split(string.trim(s), ",")
  case part {
    1 -> sum(list.map(instructions, holiday_hash))
    _ -> {
      let boxes =
        list.fold(instructions, dict.new(), fn(boxes, raw) {
          let minus = string.ends_with(raw, "-")
          let f =
            string.split(raw, case minus {
              True -> "-"
              False -> "="
            })
          need(size(f) == 2)
          let label = at(f, 0)
          need(
            label != ""
            && list.all(string.to_graphemes(label), fn(c) {
              member(string.to_graphemes("abcdefghijklmnopqrstuvwxyz"), c)
            }),
          )
          let index = holiday_hash(label)
          let box: List(#(String, Int)) =
            result.unwrap(dict.get(boxes, index), [])
          let box = case minus {
            True -> list.filter(box, fn(pair) { pair.0 != label })
            False -> replace_lens(box, label, number(at(f, 1)))
          }
          dict.insert(boxes, index, box)
        })
      sum(
        list.map(dict.to_list(boxes), fn(kv) {
          list.index_fold(kv.1, 0, fn(total, lens, j) {
            total + { kv.0 + 1 } * { j + 1 } * lens.1
          })
        }),
      )
    }
  }
}

type BeamState =
  #(Int, Int, Int)

fn beam_loop(
  g: Grid,
  pending: List(BeamState),
  seen: Set(BeamState),
  lit: Set(Point),
) -> Int {
  case pending {
    [] -> set.size(lit)
    [p, ..rest] -> {
      let point = #(p.0, p.1)
      case !in_grid(g, point) || set.contains(seen, p) {
        True -> beam_loop(g, rest, seen, lit)
        False -> {
          let d = p.2
          let exits = case cell(g, point) {
            "/" -> [3 - d]
            "\\" -> [
              case d % 2 {
                0 -> d + 1
                _ -> d - 1
              },
            ]
            "|" if d % 2 == 0 -> [1, 3]
            "-" if d % 2 == 1 -> [0, 2]
            "." | "|" | "-" -> [d]
            _ -> panic as "Invalid mirror"
          }
          let next =
            list.map(exits, fn(nd) {
              let q = add(point, at(directions, nd))
              #(q.0, q.1, nd)
            })
          beam_loop(
            g,
            list.append(next, rest),
            set.insert(seen, p),
            set.insert(lit, point),
          )
        }
      }
    }
  }
}

fn beams(s: String, part: Int) -> Int {
  let g = grid(s)
  let starts = case part {
    1 -> [#(0, 0, 0)]
    _ ->
      list.append(
        list.flat_map(range(0, g.w), fn(x) { [#(x, 0, 1), #(x, g.h - 1, 3)] }),
        list.flat_map(range(0, g.h), fn(y) { [#(0, y, 0), #(g.w - 1, y, 2)] }),
      )
  }
  list.fold(starts, 0, fn(n, start) {
    max(n, beam_loop(g, [start], set.new(), set.new()))
  })
}

type Priority(a)

@external(erlang, "gb_sets", "empty")
fn pq_new() -> Priority(a)

@external(erlang, "gb_sets", "add_element")
fn pq_add(item: a, queue: Priority(a)) -> Priority(a)

@external(erlang, "gb_sets", "is_empty")
fn pq_empty(queue: Priority(a)) -> Bool

@external(erlang, "gb_sets", "take_smallest")
fn pq_pop(queue: Priority(a)) -> #(a, Priority(a))

type HeatState =
  #(Int, Int, Int, Int)

fn heat_loop(
  g: Grid,
  minimum: Int,
  maximum: Int,
  queue: Priority(#(Int, HeatState)),
  best: Dict(HeatState, Int),
) -> Int {
  need(!pq_empty(queue))
  let popped = pq_pop(queue)
  let cost = popped.0.0
  let p = popped.0.1
  case get(best, p) != cost {
    True -> heat_loop(g, minimum, maximum, popped.1, best)
    False -> {
      case p.0 == g.w - 1 && p.1 == g.h - 1 && { p.2 == -1 || p.3 >= minimum } {
        True -> cost
        False -> {
          let next =
            list.fold(range(0, 4), #(popped.1, best), fn(acc, d) {
              let q = add(#(p.0, p.1), at(directions, d))
              let run = case d == p.2 {
                True -> p.3 + 1
                False -> 1
              }
              case
                in_grid(g, q)
                && run <= maximum
                && {
                  p.2 == -1
                  || { d != mod(p.2 + 2, 4) && { d == p.2 || p.3 >= minimum } }
                }
              {
                False -> acc
                True -> {
                  let nc = cost + number(cell(g, q))
                  let key = #(q.0, q.1, d, run)
                  case dict.get(acc.1, key) {
                    Ok(old) if old <= nc -> acc
                    _ -> #(
                      pq_add(#(nc, key), acc.0),
                      dict.insert(acc.1, key, nc),
                    )
                  }
                }
              }
            })
          heat_loop(g, minimum, maximum, next.0, next.1)
        }
      }
    }
  }
}

fn crucible(s: String, part: Int) -> Int {
  let start = #(0, 0, -1, 0)
  let limits = case part {
    1 -> #(1, 3)
    _ -> #(4, 10)
  }
  heat_loop(
    grid(s),
    limits.0,
    limits.1,
    pq_add(#(0, start), pq_new()),
    dict.from_list([#(start, 0)]),
  )
}

fn lagoon(s: String, part: Int) -> Int {
  let result =
    list.fold(lines(s), #(0, 0, 0, 0), fn(acc, l) {
      let f = fields(l)
      let instruction = case part {
        1 -> {
          let assert Ok(d) =
            find_index(["R", "D", "L", "U"], fn(c) { c == at(f, 0) })
          #(d, number(at(f, 1)))
        }
        _ -> {
          let chars = string.to_graphemes(at(f, 2))
          let assert Ok(n) =
            int.base_parse(string.concat(list.take(list.drop(chars, 2), 5)), 16)
          #(number(at(chars, 7)), n)
        }
      }
      need(instruction.0 >= 0 && instruction.0 < 4 && instruction.1 >= 0)
      let dir = at(directions, instruction.0)
      let x = acc.0 + dir.0 * instruction.1
      let y = acc.1 + dir.1 * instruction.1
      #(x, y, acc.2 + acc.0 * y - acc.1 * x, acc.3 + instruction.1)
    })
  need(result.0 == 0 && result.1 == 0)
  { abs(result.2) + result.3 } / 2 + 1
}

type Rule {
  Rule(index: Int, op: String, n: Int, dest: String)
}

fn parse_workflows(s: String) -> #(Dict(String, List(Rule)), List(String)) {
  let blocks = string.split(s, "\n\n")
  need(size(blocks) == 2)
  let rules =
    list.fold(lines(at(blocks, 0)), dict.new(), fn(out, l) {
      let f = string.split(l, "{")
      let body = string.replace(at(f, 1), "}", "")
      let entries =
        list.map(string.split(body, ","), fn(raw) {
          case string.split(raw, ":") {
            [dest] -> Rule(-1, "", 0, dest)
            [condition, dest] -> {
              let chars = string.to_graphemes(condition)
              let assert Ok(i) =
                find_index(["x", "m", "a", "s"], fn(c) { c == at(chars, 0) })
              Rule(
                i,
                at(chars, 1),
                number(string.concat(list.drop(chars, 2))),
                dest,
              )
            }
            _ -> panic as "Invalid rule"
          }
        })
      need(at(list.reverse(entries), 0).index == -1)
      dict.insert(out, at(f, 0), entries)
    })
  #(rules, lines(at(blocks, 1)))
}

fn accepts(
  node: String,
  values: List(Int),
  rules: Dict(String, List(Rule)),
  seen: Set(String),
) -> Bool {
  case node {
    "A" -> True
    "R" -> False
    _ ->
      case set.contains(seen, node) {
        True -> False
        False -> {
          let assert Ok(r) =
            list.find(get(rules, node), fn(r) {
              r.index < 0
              || case r.op {
                "<" -> at(values, r.index) < r.n
                ">" -> at(values, r.index) > r.n
                _ -> False
              }
            })
          accepts(r.dest, values, rules, set.insert(seen, node))
        }
      }
  }
}

fn replace(xs: List(a), i: Int, v: a) -> List(a) {
  list.index_map(xs, fn(x, j) {
    case i == j {
      True -> v
      False -> x
    }
  })
}

fn range_count(
  node: String,
  bounds: List(Interval),
  rules: Dict(String, List(Rule)),
  active: Set(#(String, List(Interval))),
) -> Int {
  case node {
    "R" -> 0
    "A" -> product(list.map(bounds, fn(b) { b.hi - b.lo }))
    _ ->
      case set.contains(active, #(node, bounds)) {
        True -> 0
        False ->
          range_rules(
            get(rules, node),
            bounds,
            rules,
            set.insert(active, #(node, bounds)),
            0,
          )
      }
  }
}

fn range_rules(
  rs: List(Rule),
  bounds: List(Interval),
  rules: Dict(String, List(Rule)),
  active: Set(#(String, List(Interval))),
  total: Int,
) -> Int {
  let r = at(rs, 0)
  case r.index < 0 {
    True -> total + range_count(r.dest, bounds, rules, active)
    False -> {
      let b = at(bounds, r.index)
      let split = case r.op {
        "<" -> #(Interval(b.lo, min(b.hi, r.n)), Interval(max(b.lo, r.n), b.hi))
        ">" -> #(
          Interval(max(b.lo, r.n + 1), b.hi),
          Interval(b.lo, min(b.hi, r.n + 1)),
        )
        _ -> panic as "Invalid comparison"
      }
      let total =
        total
        + case split.0.lo < split.0.hi {
          True ->
            range_count(
              r.dest,
              replace(bounds, r.index, split.0),
              rules,
              active,
            )
          False -> 0
        }
      case split.1.lo < split.1.hi {
        True ->
          range_rules(
            list.drop(rs, 1),
            replace(bounds, r.index, split.1),
            rules,
            active,
            total,
          )
        False -> total
      }
    }
  }
}

fn workflows(s: String, part: Int) -> Int {
  let parsed = parse_workflows(s)
  case part {
    1 ->
      sum(
        list.map(parsed.1, fn(l) {
          let values =
            list.fold(
              string.split(
                l |> string.replace("{", "") |> string.replace("}", ""),
                ",",
              ),
              dict.new(),
              fn(m, raw) {
                let f = string.split(raw, "=")
                dict.insert(m, at(f, 0), number(at(f, 1)))
              },
            )
          need(dict.size(values) == 4)
          let vs = list.map(["x", "m", "a", "s"], fn(c) { get(values, c) })
          case accepts("in", vs, parsed.0, set.new()) {
            True -> sum(vs)
            False -> 0
          }
        }),
      )
    _ ->
      range_count("in", list.repeat(Interval(1, 4001), 4), parsed.0, set.new())
  }
}

type Module {
  Module(kind: String, dest: List(String))
}

type Circuit {
  Circuit(flips: Dict(String, Bool), memory: Dict(String, Dict(String, Bool)))
}

type Pulse {
  Pulse(source: String, dest: String, high: Bool, path: List(Int))
}

type PulseEvent {
  PulseEvent(path: List(Int), high: Bool)
}

type PulseRow {
  PulseRow(last: Bool, events: List(PulseEvent))
}

type PulseCycle {
  PulseCycle(mu: Int, period: Int, rows: Dict(Int, PulseRow))
}

type Queue(a) {
  Queue(front: List(a), back: List(a))
}

fn enqueue(q: Queue(a), v: a) -> Queue(a) {
  Queue(q.front, [v, ..q.back])
}

fn dequeue(q: Queue(a)) -> Result(#(a, Queue(a)), Nil) {
  case q.front, q.back {
    [], [] -> Error(Nil)
    [], _ -> dequeue(Queue(list.reverse(q.back), []))
    [v, ..rest], _ -> Ok(#(v, Queue(rest, q.back)))
  }
}

fn parse_network(s: String) -> Dict(String, Module) {
  list.fold(lines(s), dict.new(), fn(out, line) {
    let f = string.split(line, " -> ")
    need(size(f) == 2)
    let raw = at(f, 0)
    let cs = string.to_graphemes(raw)
    let special = member(["%", "&"], at(cs, 0))
    let name = case special {
      True -> string.concat(list.drop(cs, 1))
      False -> raw
    }
    need(!dict.has_key(out, name))
    dict.insert(
      out,
      name,
      Module(
        case special {
          True -> at(cs, 0)
          False -> "b"
        },
        string.split(at(f, 1), ", "),
      ),
    )
  })
}

fn new_circuit(net: Dict(String, Module)) -> Circuit {
  list.fold(dict.to_list(net), Circuit(dict.new(), dict.new()), fn(state, kv) {
    case kv.1.kind {
      "%" -> Circuit(dict.insert(state.flips, kv.0, False), state.memory)
      "&" -> {
        let inputs =
          dict.from_list(
            list.map(
              list.filter(dict.to_list(net), fn(p) { member(p.1.dest, kv.0) }),
              fn(p) { #(p.0, False) },
            ),
          )
        Circuit(state.flips, dict.insert(state.memory, kv.0, inputs))
      }
      _ -> state
    }
  })
}

fn press(
  net: Dict(String, Module),
  state: Circuit,
  allowed: Set(String),
  filter: Bool,
  gate: String,
) -> #(Circuit, Int, Int, List(PulseEvent), Bool) {
  pulse_loop(
    net,
    state,
    allowed,
    filter,
    gate,
    Queue([Pulse("button", "broadcaster", False, [])], []),
    0,
    0,
    [],
    False,
  )
}

fn pulse_loop(
  net: Dict(String, Module),
  state: Circuit,
  allowed: Set(String),
  filter: Bool,
  gate: String,
  queue: Queue(Pulse),
  low: Int,
  high_count: Int,
  events: List(PulseEvent),
  rx: Bool,
) -> #(Circuit, Int, Int, List(PulseEvent), Bool) {
  case dequeue(queue) {
    Error(_) -> #(state, low, high_count, list.reverse(events), rx)
    Ok(#(p, queue)) -> {
      let low =
        low
        + case p.high {
          False -> 1
          True -> 0
        }
      let high_count =
        high_count
        + case p.high {
          True -> 1
          False -> 0
        }
      let rx = rx || { p.dest == "rx" && !p.high }
      case p.dest == gate {
        True ->
          pulse_loop(
            net,
            state,
            allowed,
            filter,
            gate,
            queue,
            low,
            high_count,
            [PulseEvent(p.path, p.high), ..events],
            rx,
          )
        False -> {
          case dict.get(net, p.dest) {
            Error(_) ->
              pulse_loop(
                net,
                state,
                allowed,
                filter,
                gate,
                queue,
                low,
                high_count,
                events,
                rx,
              )
            Ok(m) -> {
              case
                {
                  filter
                  && p.dest != "broadcaster"
                  && !set.contains(allowed, p.dest)
                }
                || { m.kind == "%" && p.high }
              {
                True ->
                  pulse_loop(
                    net,
                    state,
                    allowed,
                    filter,
                    gate,
                    queue,
                    low,
                    high_count,
                    events,
                    rx,
                  )
                False -> {
                  let output = case m.kind {
                    "%" -> {
                      let v = !get(state.flips, p.dest)
                      #(
                        Circuit(
                          dict.insert(state.flips, p.dest, v),
                          state.memory,
                        ),
                        v,
                      )
                    }
                    "&" -> {
                      let memory =
                        dict.insert(get(state.memory, p.dest), p.source, p.high)
                      #(
                        Circuit(
                          state.flips,
                          dict.insert(state.memory, p.dest, memory),
                        ),
                        !list.all(dict.values(memory), fn(v) { v }),
                      )
                    }
                    _ -> #(state, p.high)
                  }
                  let queue =
                    list.index_fold(m.dest, queue, fn(q, dest, i) {
                      case
                        !filter || set.contains(allowed, dest) || dest == gate
                      {
                        True ->
                          enqueue(
                            q,
                            Pulse(
                              p.dest,
                              dest,
                              output.1,
                              list.append(p.path, [i]),
                            ),
                          )
                        False -> q
                      }
                    })
                  pulse_loop(
                    net,
                    output.0,
                    allowed,
                    filter,
                    gate,
                    queue,
                    low,
                    high_count,
                    events,
                    rx,
                  )
                }
              }
            }
          }
        }
      }
    }
  }
}

fn ancestors(
  net: Dict(String, Module),
  pending: List(String),
  seen: Set(String),
) -> Set(String) {
  case pending {
    [] -> seen
    [node, ..rest] ->
      case node == "broadcaster" || set.contains(seen, node) {
        True -> ancestors(net, rest, seen)
        False -> {
          let parents =
            list.map(
              list.filter(dict.to_list(net), fn(kv) { member(kv.1.dest, node) }),
              fn(kv) { kv.0 },
            )
          ancestors(net, list.append(parents, rest), set.insert(seen, node))
        }
      }
  }
}

fn branch_cycle(
  net: Dict(String, Module),
  branch: Set(String),
  gate: String,
  state: Circuit,
  last: Bool,
  t: Int,
  seen: Dict(#(Circuit, Bool), Int),
  rows: Dict(Int, PulseRow),
) -> PulseCycle {
  let key = #(state, last)
  case dict.get(seen, key) {
    Ok(mu) -> PulseCycle(mu, t - mu, rows)
    Error(_) -> {
      let out = press(net, state, branch, True, gate)
      let next = case list.reverse(out.3) {
        [] -> last
        [e, ..] -> e.high
      }
      branch_cycle(
        net,
        branch,
        gate,
        out.0,
        next,
        t + 1,
        dict.insert(seen, key, t),
        dict.insert(rows, t, PulseRow(last, out.3)),
      )
    }
  }
}

fn branches(net: Dict(String, Module)) -> Result(List(PulseCycle), Nil) {
  let parents =
    list.filter(dict.to_list(net), fn(kv) { member(kv.1.dest, "rx") })
  case parents {
    [#(gate, Module("&", _))] -> {
      let sources =
        list.map(
          list.filter(dict.to_list(net), fn(kv) { member(kv.1.dest, gate) }),
          fn(kv) { kv.0 },
        )
      let bs =
        list.map(sources, fn(source) { ancestors(net, [source], set.new()) })
      let union = list.fold(bs, set.new(), set.union)
      let valid =
        sources != []
        && !member(sources, "broadcaster")
        && !list.any(dict.values(net), fn(m) { member(m.dest, "broadcaster") })
        && !list.any(bs, fn(b) { set.contains(b, gate) })
        && sum(list.map(bs, set.size)) == set.size(union)
      case valid {
        False -> Error(Nil)
        True ->
          Ok(
            list.map(bs, fn(b) {
              branch_cycle(
                net,
                b,
                gate,
                new_circuit(net),
                False,
                0,
                dict.new(),
                dict.new(),
              )
            }),
          )
      }
    }
    _ -> Error(Nil)
  }
}

fn pulse_thousand(
  net: Dict(String, Module),
  state: Circuit,
  t: Int,
  low: Int,
  high: Int,
) -> Int {
  case t == 1000 {
    True -> low * high
    False -> {
      let out = press(net, state, set.new(), False, "")
      pulse_thousand(net, out.0, t + 1, low + out.1, high + out.2)
    }
  }
}

fn pulse_exact(
  net: Dict(String, Module),
  state: Circuit,
  t: Int,
  seen: Set(Circuit),
) -> Int {
  need(!set.contains(seen, state))
  let out = press(net, state, set.new(), False, "")
  case out.4 {
    True -> t
    False -> pulse_exact(net, out.0, t + 1, set.insert(seen, state))
  }
}

fn pulse_early(
  net: Dict(String, Module),
  state: Circuit,
  t: Int,
  threshold: Int,
) -> Result(Int, Nil) {
  case t >= threshold {
    True -> Error(Nil)
    False -> {
      let out = press(net, state, set.new(), False, "")
      case out.4 {
        True -> Ok(t)
        False -> pulse_early(net, out.0, t + 1, threshold)
      }
    }
  }
}

fn path_compare(a: List(Int), b: List(Int)) -> Order {
  case int.compare(size(a), size(b)) {
    Eq -> lex(a, b)
    o -> o
  }
}

fn pulses(s: String, part: Int) -> Int {
  let net = parse_network(s)
  need(dict.has_key(net, "broadcaster"))
  case part {
    1 -> pulse_thousand(net, new_circuit(net), 0, 0, 0)
    _ ->
      case branches(net) {
        Error(_) -> pulse_exact(net, new_circuit(net), 1, set.new())
        Ok(cycles) -> {
          let threshold = list.fold(cycles, 1, fn(n, c) { max(n, c.mu + 1) })
          case pulse_early(net, new_circuit(net), 1, threshold) {
            Ok(t) -> t
            Error(_) -> {
              let keys =
                list.flat_map(cycles, fn(c) {
                  list.flat_map(range(c.mu, c.mu + c.period), fn(i) {
                    list.map(
                      list.filter(get(c.rows, i).events, fn(e) { e.high }),
                      fn(e) { e.path },
                    )
                  })
                })
                |> set.from_list
                |> set.to_list
              let answers =
                list.flat_map(keys, fn(key) {
                  let allowed =
                    list.map(cycles, fn(c) {
                      let phases =
                        list.fold(
                          range(c.mu, c.mu + c.period),
                          #([], []),
                          fn(acc, i) {
                            let row = get(c.rows, i)
                            let last =
                              list.fold(row.events, row.last, fn(last, e) {
                                case path_compare(e.path, key) {
                                  Gt -> last
                                  _ -> e.high
                                }
                              })
                            let residues = case last {
                              True -> [mod(i + 1, c.period), ..acc.0]
                              False -> acc.0
                            }
                            let triggers = case
                              list.any(row.events, fn(e) {
                                e.path == key && e.high
                              })
                            {
                              True -> [mod(i + 1, c.period), ..acc.1]
                              False -> acc.1
                            }
                            #(residues, triggers)
                          },
                        )
                      #(c.period, phases.0, phases.1)
                    })
                  list.flat_map(range(0, size(cycles)), fn(pivot) {
                    let cs =
                      list.index_fold(allowed, [#(0, 1)], fn(cs, c, i) {
                        let rs =
                          list.filter(c.1, fn(r) {
                            i != pivot || member(c.2, r)
                          })
                        combine(cs, c.0, rs)
                      })
                    list.map(cs, fn(c) { at_least(c, threshold) })
                  })
                })
              need(answers != [])
              list.fold(answers, at(answers, 0), min)
            }
          }
        }
      }
  }
}

fn periodic_cell(g: Grid, p: Point) -> String {
  cell(g, #(mod(p.0, g.w), mod(p.1, g.h)))
}

fn garden_neighbours(g: Grid, p: Point, infinite: Bool) -> List(Point) {
  list.filter(list.map(directions, fn(d) { add(p, d) }), fn(q) {
    { infinite || in_grid(g, q) } && periodic_cell(g, q) != "#"
  })
}

fn garden_exact(g: Grid, start: Point, steps: Int, infinite: Bool) -> Int {
  case steps > 0 && garden_neighbours(g, start, infinite) == [] {
    True -> 0
    False ->
      garden_walk(
        g,
        Queue([start], []),
        dict.from_list([#(start, 0)]),
        steps,
        infinite,
        0,
      )
  }
}

fn garden_walk(
  g: Grid,
  queue: Queue(Point),
  distances: Dict(Point, Int),
  steps: Int,
  infinite: Bool,
  total: Int,
) -> Int {
  case dequeue(queue) {
    Error(_) -> total
    Ok(#(p, queue)) -> {
      let d = get(distances, p)
      let total =
        total
        + case mod(d, 2) == mod(steps, 2) {
          True -> 1
          False -> 0
        }
      let next = case d < steps {
        False -> #(queue, distances)
        True ->
          list.fold(
            garden_neighbours(g, p, infinite),
            #(queue, distances),
            fn(acc, q) {
              case dict.has_key(acc.1, q) {
                True -> acc
                False -> #(enqueue(acc.0, q), dict.insert(acc.1, q, d + 1))
              }
            },
          )
      }
      garden_walk(g, next.0, next.1, steps, infinite, total)
    }
  }
}

fn garden_distances(
  g: Grid,
  radius: Int,
  queue: Queue(Point),
  distances: Dict(Point, Int),
) -> Dict(Point, Int) {
  case dequeue(queue) {
    Error(_) -> distances
    Ok(#(p, queue)) -> {
      let next =
        list.fold(directions, #(queue, distances), fn(acc, d) {
          let q = add(p, d)
          case
            q.0 >= 0 - radius * g.w
            && q.1 >= 0 - radius * g.h
            && q.0 < { radius + 1 } * g.w
            && q.1 < { radius + 1 } * g.h
            && periodic_cell(g, q) != "#"
            && !dict.has_key(acc.1, q)
          {
            False -> acc
            True -> #(
              enqueue(acc.0, q),
              dict.insert(acc.1, q, get(distances, p) + 1),
            )
          }
        })
      garden_distances(g, radius, next.0, next.1)
    }
  }
}

fn garden_label(distances: Dict(Point, Int), n: Int, k: Int, p: Point) -> Int {
  let xx = mod(p.0, n)
  let yy = mod(p.1, n)
  let tx = { p.0 - xx } / n
  let ty = { p.1 - yy } / n
  let cx = max(0 - k, min(k, tx))
  let cy = max(0 - k, min(k, ty))
  case dict.get(distances, #(cx * n + xx, cy * n + yy)) {
    Error(_) -> -1
    Ok(d) -> d + n * { abs(tx - cx) + abs(ty - cy) }
  }
}

fn garden_large(g: Grid, steps: Int, start: Point, k: Int) -> Int {
  case k > 4 {
    True -> garden_exact(g, start, steps, True)
    False -> {
      let distances =
        garden_distances(
          g,
          k + 2,
          Queue([start], []),
          dict.from_list([#(start, 0)]),
        )
      let cells =
        list.map(
          list.filter(dict.to_list(g.cells), fn(kv) { kv.1 != "#" }),
          fn(kv) { kv.0 },
        )
      let valid =
        list.all(range(0 - k - 1, k + 2), fn(ty) {
          list.all(range(0 - k - 1, k + 2), fn(tx) {
            list.all(cells, fn(c) {
              let p = #(tx * g.w + c.0, ty * g.h + c.1)
              let d = garden_label(distances, g.w, k, p)
              let ns =
                list.map(
                  list.filter(
                    list.map(directions, fn(dir) { add(p, dir) }),
                    fn(q) { periodic_cell(g, q) != "#" },
                  ),
                  fn(q) { garden_label(distances, g.w, k, q) },
                )
              case d < 0 {
                True -> list.all(ns, fn(v) { v < 0 })
                False ->
                  list.all(ns, fn(v) { v >= 0 && abs(v - d) <= 1 })
                  && {
                    { p == start && d == 0 } || { d > 0 && member(ns, d - 1) }
                  }
              }
            })
          })
        })
      case valid {
        False -> garden_large(g, steps, start, k + 1)
        True -> {
          sum(
            list.flat_map(range(0 - k, k + 1), fn(ty) {
              list.flat_map(range(0 - k, k + 1), fn(tx) {
                let dimensions =
                  {
                    case abs(tx) == k {
                      True -> 1
                      False -> 0
                    }
                  }
                  + {
                    case abs(ty) == k {
                      True -> 1
                      False -> 0
                    }
                  }
                list.map(cells, fn(c) {
                  case dict.get(distances, #(tx * g.w + c.0, ty * g.h + c.1)) {
                    Error(_) -> 0
                    Ok(d) ->
                      case d > steps {
                        True -> 0
                        False -> {
                          case dimensions {
                            0 ->
                              case mod(steps - d, 2) {
                                0 -> 1
                                _ -> 0
                              }
                            _ -> {
                              let limit = { steps - d } / g.w
                              let first = case mod(g.w, 2) {
                                0 -> 0
                                _ -> mod(steps - d, 2)
                              }
                              let stride = case mod(g.w, 2) {
                                0 -> 1
                                _ -> 2
                              }
                              let count = case
                                limit < first
                                || {
                                  mod(g.w, 2) == 0 && mod(steps - d, 2) != 0
                                }
                              {
                                True -> 0
                                False -> { limit - first } / stride + 1
                              }
                              case dimensions {
                                1 -> count
                                _ ->
                                  count
                                  * { first + 1 }
                                  + stride
                                  * count
                                  * { count - 1 }
                                  / 2
                              }
                            }
                          }
                        }
                      }
                  }
                })
              })
            }),
          )
        }
      }
    }
  }
}

pub fn garden(s: String, steps: Int, infinite: Bool) -> Int {
  let g = grid(s)
  let starts =
    list.map(list.filter(dict.to_list(g.cells), fn(kv) { kv.1 == "S" }), fn(kv) {
      kv.0
    })
  need(size(starts) == 1)
  let start = at(starts, 0)
  let isolated =
    list.all(directions, fn(dir) { periodic_cell(g, add(start, dir)) == "#" })
  case !infinite || steps <= 200 || g.w != g.h || isolated {
    True -> garden_exact(g, start, steps, infinite)
    False -> {
      need(g.w == g.h)
      garden_large(g, steps, start, 1)
    }
  }
}

fn cascade(
  parents: Dict(Int, Set(Int)),
  children: Dict(Int, List(Int)),
  fallen: Set(Int),
  pending: List(Int),
) -> Int {
  case pending {
    [] -> set.size(fallen) - 1
    [b, ..rest] -> {
      case !set.contains(fallen, b) && set.is_subset(get(parents, b), fallen) {
        True ->
          cascade(
            parents,
            children,
            set.insert(fallen, b),
            list.append(result.unwrap(dict.get(children, b), []), rest),
          )
        False -> cascade(parents, children, fallen, rest)
      }
    }
  }
}

fn bricks(s: String, part: Int) -> Int {
  let bs =
    list.sort(list.map(lines(s), numbers), fn(a, b) {
      int.compare(at(a, 2), at(b, 2))
    })
  let settled =
    list.index_fold(bs, #(dict.new(), dict.new(), dict.new()), fn(acc, b, i) {
      need(
        size(b) == 6
        && at(b, 0) <= at(b, 3)
        && at(b, 1) <= at(b, 4)
        && at(b, 2) >= 1
        && at(b, 2) <= at(b, 5),
      )
      let cells =
        list.flat_map(range(at(b, 0), at(b, 3) + 1), fn(x) {
          list.map(range(at(b, 1), at(b, 4) + 1), fn(y) { #(x, y) })
        })
      let height =
        list.fold(cells, 0, fn(n, c) {
          max(n, result.unwrap(dict.get(acc.0, c), #(0, -1)).0)
        })
      let supports =
        list.filter_map(cells, fn(c) {
          case dict.get(acc.0, c) {
            Ok(#(h, p)) if h == height -> Ok(p)
            _ -> Error(Nil)
          }
        })
        |> set.from_list
      let top =
        list.fold(cells, acc.0, fn(out, c) {
          dict.insert(out, c, #(height + at(b, 5) - at(b, 2) + 1, i))
        })
      let children =
        list.fold(set.to_list(supports), acc.2, fn(out, p) {
          dict.insert(out, p, [i, ..result.unwrap(dict.get(out, p), [])])
        })
      #(top, dict.insert(acc.1, i, supports), children)
    })
  sum(
    list.map(range(0, size(bs)), fn(i) {
      case part {
        1 ->
          case
            list.all(result.unwrap(dict.get(settled.2, i), []), fn(c) {
              set.size(get(settled.1, c)) > 1
            })
          {
            True -> 1
            False -> 0
          }
        _ ->
          cascade(
            settled.1,
            settled.2,
            set.from_list([i]),
            result.unwrap(dict.get(settled.2, i), []),
          )
      }
    }),
  )
}

fn hike_neighbours(g: Grid, p: Point, slopes: Bool) -> List(Point) {
  let forced = find_index([">", "v", "<", "^"], fn(c) { c == cell(g, p) })
  let ds = case slopes, forced {
    True, Ok(d) -> [d]
    _, _ -> range(0, 4)
  }
  list.filter(list.map(ds, fn(d) { add(p, at(directions, d)) }), fn(q) {
    in_grid(g, q) && cell(g, q) != "#"
  })
}

fn corridor(
  g: Grid,
  nodes: Set(Point),
  previous: Point,
  current: Point,
  distance: Int,
  seen: Set(Point),
  slopes: Bool,
) -> Result(#(Point, Int), Nil) {
  case set.contains(nodes, current) {
    True -> Ok(#(current, distance))
    False ->
      case set.contains(seen, current) {
        True -> Error(Nil)
        False -> {
          case
            list.filter(hike_neighbours(g, current, slopes), fn(p) {
              p != previous
            })
          {
            [next] ->
              corridor(
                g,
                nodes,
                current,
                next,
                distance + 1,
                set.insert(seen, current),
                slopes,
              )
            _ -> Error(Nil)
          }
        }
      }
  }
}

fn longest(
  node: Point,
  end: Point,
  graph: Dict(Point, List(#(Point, Int))),
  visited: Set(Point),
) -> Int {
  case node == end {
    True -> 0
    False ->
      list.fold(result.unwrap(dict.get(graph, node), []), -1, fn(best, edge) {
        case set.contains(visited, edge.0) {
          True -> best
          False -> {
            let tail = longest(edge.0, end, graph, set.insert(visited, edge.0))
            case tail >= 0 {
              True -> max(best, tail + edge.1)
              False -> best
            }
          }
        }
      })
  }
}

fn hike(s: String, part: Int) -> Int {
  let g = grid(s)
  let assert Ok(sx) =
    list.find(range(0, g.w), fn(x) { cell(g, #(x, 0)) == "." })
  let assert Ok(ex) =
    list.find(range(0, g.w), fn(x) { cell(g, #(x, g.h - 1)) == "." })
  let start = #(sx, 0)
  let end = #(ex, g.h - 1)
  let nodes =
    dict.keys(g.cells)
    |> list.filter(fn(p) {
      cell(g, p) != "#"
      && { p == start || p == end || size(hike_neighbours(g, p, False)) != 2 }
    })
    |> set.from_list
  let graph =
    list.fold(set.to_list(nodes), dict.new(), fn(out, node) {
      let edges =
        list.filter_map(hike_neighbours(g, node, part == 1), fn(next) {
          case
            corridor(g, nodes, node, next, 1, set.from_list([node]), part == 1)
          {
            Ok(edge) if edge.0 != node -> Ok(edge)
            _ -> Error(Nil)
          }
        })
      dict.insert(out, node, edges)
    })
  let answer = longest(start, end, graph, set.from_list([start]))
  need(answer >= 0)
  answer
}

type Rat {
  Rat(n: Int, d: Int)
}

fn rat(n: Int, d: Int) -> Rat {
  need(d != 0)
  let n = case d < 0 {
    True -> 0 - n
    False -> n
  }
  let d = abs(d)
  let g = gcd(n, d)
  Rat(n / g, d / g)
}

fn ri(n: Int) -> Rat {
  Rat(n, 1)
}

fn radd(a: Rat, b: Rat) -> Rat {
  rat(a.n * b.d + b.n * a.d, a.d * b.d)
}

fn rsub(a: Rat, b: Rat) -> Rat {
  rat(a.n * b.d - b.n * a.d, a.d * b.d)
}

fn rmul(a: Rat, b: Rat) -> Rat {
  rat(a.n * b.n, a.d * b.d)
}

fn rdiv(a: Rat, b: Rat) -> Rat {
  rat(a.n * b.d, a.d * b.n)
}

fn cross(a: List(Int), b: List(Int)) -> List(Int) {
  list.map(range(0, 3), fn(i) {
    at(a, mod(i + 1, 3))
    * at(b, mod(i + 2, 3))
    - at(a, mod(i + 2, 3))
    * at(b, mod(i + 1, 3))
  })
}

fn hail(s: String) -> List(List(Int)) {
  list.map(lines(s), fn(l) {
    let ns = numbers(l)
    need(size(ns) == 6)
    ns
  })
}

pub fn intersections(s: String, lo: Int, hi: Int) -> Int {
  let stones = hail(s)
  list.index_fold(stones, 0, fn(total, p, i) {
    total
    + sum(
      list.map(list.drop(stones, i + 1), fn(q) {
        let det = at(p, 3) * at(q, 4) - at(p, 4) * at(q, 3)
        case det {
          0 -> 0
          _ -> {
            let dx = at(q, 0) - at(p, 0)
            let dy = at(q, 1) - at(p, 1)
            let t = rat(dx * at(q, 4) - dy * at(q, 3), det)
            let u = rat(dx * at(p, 4) - dy * at(p, 3), det)
            let ok =
              t.n >= 0
              && u.n >= 0
              && list.all([0, 1], fn(k) {
                let v = radd(ri(at(p, k)), rmul(t, ri(at(p, k + 3))))
                lo * v.d <= v.n && v.n <= hi * v.d
              })
            case ok {
              True -> 1
              False -> 0
            }
          }
        }
      }),
    )
  })
}

fn rock(s: String) -> Int {
  let stones = hail(s)
  let p = list.take(at(stones, 0), 3)
  let v = list.drop(at(stones, 0), 3)
  let basis =
    list.fold(list.drop(stones, 1), dict.new(), fn(basis, stone) {
      let q = list.take(stone, 3)
      let w = list.drop(stone, 3)
      let dv = list.map(list.zip(v, w), fn(pair) { pair.0 - pair.1 })
      let dp = list.map(list.zip(p, q), fn(pair) { pair.0 - pair.1 })
      let rhs =
        list.map(list.zip(cross(p, v), cross(q, w)), fn(pair) {
          pair.0 - pair.1
        })
      let columns =
        list.map(range(0, 6), fn(j) {
          let unit =
            list.map(range(0, 3), fn(i) {
              case i == mod(j, 3) {
                True -> 1
                False -> 0
              }
            })
          case j < 3 {
            True -> cross(unit, dv)
            False -> cross(dp, unit)
          }
        })
      list.fold(range(0, 3), basis, fn(basis, c) {
        let row =
          list.append(list.map(columns, fn(col) { ri(at(col, c)) }), [
            ri(at(rhs, c)),
          ])
        let row =
          list.fold(range(0, 6), row, fn(row, pivot) {
            case dict.get(basis, pivot) {
              Error(_) -> row
              Ok(known) -> {
                let factor = at(row, pivot)
                list.map(list.zip(row, known), fn(pair) {
                  rsub(pair.0, rmul(factor, pair.1))
                })
              }
            }
          })
        case list.find(range(0, 6), fn(i) { at(row, i).n != 0 }) {
          Error(_) -> {
            need(at(row, 6).n == 0)
            basis
          }
          Ok(pivot) -> {
            let factor = at(row, pivot)
            dict.insert(basis, pivot, list.map(row, fn(r) { rdiv(r, factor) }))
          }
        }
      })
    })
  need(dict.size(basis) == 6)
  let answer =
    list.fold(list.reverse(range(0, 6)), dict.new(), fn(answer, i) {
      let row = get(basis, i)
      let value =
        list.fold(range(i + 1, 6), at(row, 6), fn(v, j) {
          rsub(v, rmul(at(row, j), get(answer, j)))
        })
      dict.insert(answer, i, value)
    })
  list.each(stones, fn(stone) {
    let t = case
      list.find(range(0, 3), fn(i) {
        get(answer, i + 3) != ri(at(stone, i + 3))
      })
    {
      Error(_) -> ri(0)
      Ok(i) ->
        rdiv(
          rsub(get(answer, i), ri(at(stone, i))),
          rsub(ri(at(stone, i + 3)), get(answer, i + 3)),
        )
    }
    need(t.n >= 0)
    list.each(range(0, 3), fn(i) {
      need(
        radd(get(answer, i), rmul(t, get(answer, i + 3)))
        == radd(ri(at(stone, i)), rmul(t, ri(at(stone, i + 3)))),
      )
    })
  })
  let total = radd(radd(get(answer, 0), get(answer, 1)), get(answer, 2))
  need(total.d == 1)
  total.n
}

fn cut_phase(
  vertices: List(String),
  graph: Dict(#(String, String), Int),
  used: Set(String),
  weights: Dict(String, Int),
  previous: String,
) -> #(String, String, Int) {
  let remaining = list.filter(vertices, fn(v) { !set.contains(used, v) })
  let selected =
    list.fold(remaining, at(remaining, 0), fn(best, v) {
      case value(weights, v) > value(weights, best) {
        True -> v
        False -> best
      }
    })
  case size(remaining) == 1 {
    True -> #(previous, selected, value(weights, selected))
    False -> {
      let weights =
        list.fold(vertices, weights, fn(weights, v) {
          dict.insert(
            weights,
            v,
            value(weights, v) + value(graph, #(selected, v)),
          )
        })
      cut_phase(vertices, graph, set.insert(used, selected), weights, selected)
    }
  }
}

fn cut_loop(
  vertices: List(String),
  graph: Dict(#(String, String), Int),
  sizes: Dict(String, Int),
  n: Int,
  best: Int,
  answer: Int,
) -> Int {
  case size(vertices) == 1 {
    True -> answer
    False -> {
      let phase = cut_phase(vertices, graph, set.new(), dict.new(), "")
      let improved = best < 0 || phase.2 < best
      let answer = case improved {
        True -> get(sizes, phase.1) * { n - get(sizes, phase.1) }
        False -> answer
      }
      let best = case improved {
        True -> phase.2
        False -> best
      }
      let graph =
        list.fold(vertices, graph, fn(graph, v) {
          case v == phase.0 || v == phase.1 {
            True -> graph
            False -> {
              let w = value(graph, #(phase.0, v)) + value(graph, #(phase.1, v))
              graph
              |> dict.insert(#(phase.0, v), w)
              |> dict.insert(#(v, phase.0), w)
            }
          }
        })
      let sizes =
        dict.insert(sizes, phase.0, get(sizes, phase.0) + get(sizes, phase.1))
      cut_loop(
        list.filter(vertices, fn(v) { v != phase.1 }),
        graph,
        sizes,
        n,
        best,
        answer,
      )
    }
  }
}

fn cut(s: String) -> Int {
  let edges =
    list.flat_map(lines(s), fn(l) {
      let f = string.split(l, ":")
      let a = at(f, 0)
      list.filter_map(fields(string.trim(at(f, 1))), fn(b) {
        case a == b {
          True -> Error(Nil)
          False ->
            Ok(case string.compare(a, b) {
              Gt -> #(b, a)
              _ -> #(a, b)
            })
        }
      })
    })
    |> set.from_list
    |> set.to_list
  let vertices =
    list.flat_map(edges, fn(e) { [e.0, e.1] }) |> set.from_list |> set.to_list
  need(size(vertices) > 1)
  let graph =
    list.fold(edges, dict.new(), fn(graph, e) {
      graph |> dict.insert(e, 1) |> dict.insert(#(e.1, e.0), 1)
    })
  cut_loop(
    vertices,
    graph,
    dict.from_list(list.map(vertices, fn(v) { #(v, 1) })),
    size(vertices),
    -1,
    0,
  )
}

@external(erlang, "file", "read_file")
fn read_file(path: String) -> Result(BitArray, Nil)

@external(erlang, "json", "decode")
fn json_decode(source: String) -> Dynamic

fn fixture_decoder() -> decode.Decoder(#(Int, String, List(Int))) {
  use day <- decode.field("day", decode.int)
  use input <- decode.field("input", decode.string)
  use answers <- decode.field("answers", decode.list(decode.int))
  decode.success(#(day, input, answers))
}

pub fn check_file(path: String, day: Int, part: Int) {
  let assert Ok(bytes) = read_file(path)
  let assert Ok(text) = bit_array.to_string(bytes)
  let assert Ok(fixtures) =
    decode.run(json_decode(text), decode.list(fixture_decoder()))
  let assert Ok(fixture) = list.find(fixtures, fn(f) { f.0 == day })
  let assert True = solve(day, part, fixture.1) == at(fixture.2, part - 1)
  case day {
    21 -> {
      let assert 202 = garden("S.#\n#..\n.#.", 201, True)
      let assert 0 = garden("###\n#S#\n###", 202, True)
      Nil
    }
    _ -> Nil
  }
}

pub fn check(day: Int, part: Int) {
  check_file("../../examples.json", day, part)
}
