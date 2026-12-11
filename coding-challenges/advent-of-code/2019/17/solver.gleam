import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/order
import gleam/string
import intcode2019 as ic

type Point =
  #(Int, Int)

type Set =
  Dict(Point, Nil)

type Candidate {
  Candidate(tokens: List(String), position: Point, direction: Int, covered: Set)
}

type Movement {
  Movement(main: List(Int), routines: List(List(String)))
}

const directions = [#(0, -1), #(1, 0), #(0, 1), #(-1, 0)]

fn at(xs: List(a), i: Int) -> a {
  let assert Ok(x) = list.first(list.drop(xs, i))
  x
}

fn add(p: Point, d: Point) -> Point {
  #(p.0 + d.0, p.1 + d.1)
}

fn parse_map(text: String) -> #(Set, Point, Int) {
  let rows = string.trim_end(text) |> string.split("\n")
  let width = string.length(at(rows, 0))
  let assert True =
    width > 0 && list.all(rows, fn(r) { string.length(r) == width })
  let state =
    list.index_fold(rows, #(dict.new(), []), fn(state, row, y) {
      list.index_fold(string.to_graphemes(row), state, fn(state, tile, x) {
        let assert True = list.contains([".", "#", "^", ">", "v", "<"], tile)
        let p = #(x, y)
        let scaffold = case tile {
          "." -> state.0
          _ -> dict.insert(state.0, p, Nil)
        }
        let d = case tile {
          "^" -> 0
          ">" -> 1
          "v" -> 2
          "<" -> 3
          _ -> -1
        }
        #(scaffold, case d >= 0 {
          True -> [#(p, d), ..state.1]
          False -> state.1
        })
      })
    })
  let assert [#(p, d)] = state.1
  #(state.0, p, d)
}

fn camera(program: List(Int)) -> #(Set, Point, Int) {
  ic.execute(program, [])
  |> list.map(fn(n) {
    let assert True = n >= 0 && n <= 127
    let assert Ok(cp) = string.utf_codepoint(n)
    cp
  })
  |> string.from_utf_codepoints
  |> parse_map
}

fn alignment(s: Set) -> Int {
  dict.keys(s)
  |> list.filter(fn(p) {
    list.all(directions, fn(d) { dict.has_key(s, add(p, d)) })
  })
  |> list.fold(0, fn(n, p) { n + p.0 * p.1 })
}

fn steps(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  count: Int,
) -> Result(#(Point, Set), Nil) {
  case count {
    0 -> Ok(#(p, visited))
    _ -> {
      let p = add(p, at(directions, d))
      case dict.has_key(s, p) {
        True -> steps(s, p, d, dict.insert(visited, p, Nil), count - 1)
        False -> Error(Nil)
      }
    }
  }
}

fn apply(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  tokens: List(String),
) -> Result(Candidate, Nil) {
  case tokens {
    [] -> Ok(Candidate([], p, d, visited))
    [turn, ..rest] if turn == "L" || turn == "R" ->
      apply(
        s,
        p,
        {
          d
          + case turn {
            "R" -> 1
            _ -> 3
          }
        }
          % 4,
        visited,
        rest,
      )
    [token, ..rest] ->
      case int.parse(token) {
        Ok(count) if count > 0 -> {
          case steps(s, p, d, visited, count) {
            Ok(#(p, visited)) -> apply(s, p, d, visited, rest)
            Error(_) -> Error(Nil)
          }
        }
        _ -> Error(Nil)
      }
  }
}

fn walk(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  tokens: List(String),
  turn: String,
  count: Int,
  result: List(Candidate),
) -> List(Candidate) {
  let p = add(p, at(directions, d))
  let following = list.append(tokens, [turn, int.to_string(count + 1)])
  case dict.has_key(s, p) && string.length(string.join(following, ",")) <= 20 {
    False -> result
    True -> {
      let visited = dict.insert(visited, p, Nil)
      let turnable =
        list.any([1, 3], fn(t) {
          dict.has_key(s, add(p, at(directions, { d + t } % 4)))
        })
      let result = case turnable || dict.size(visited) == dict.size(s) {
        True ->
          list.append(
            [Candidate(following, p, d, visited), ..result],
            candidates(s, p, d, visited, following),
          )
        False -> result
      }
      walk(s, p, d, visited, tokens, turn, count + 1, result)
    }
  }
}

fn candidates(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  tokens: List(String),
) -> List(Candidate) {
  list.append(
    walk(s, p, { d + 3 } % 4, visited, tokens, "L", 0, []),
    walk(s, p, { d + 1 } % 4, visited, tokens, "R", 0, []),
  )
}

fn generic_forward(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  count: Int,
  actions: List(Candidate),
) -> List(Candidate) {
  let q = add(p, at(directions, d))
  case dict.has_key(s, q) {
    False -> actions
    True -> {
      let covered = dict.insert(visited, q, Nil)
      generic_forward(s, q, d, covered, count + 1, [
        Candidate([int.to_string(count + 1)], q, d, covered),
        ..actions
      ])
    }
  }
}

fn generic_expand(
  s: Set,
  tokens: List(String),
  actions: List(Candidate),
  result: List(Candidate),
) -> List(Candidate) {
  case actions {
    [] -> result
    [action, ..rest] -> {
      let following = list.append(tokens, action.tokens)
      case string.length(string.join(following, ",")) > 20 {
        True -> generic_expand(s, tokens, rest, result)
        False -> {
          let c =
            Candidate(
              following,
              action.position,
              action.direction,
              action.covered,
            )
          case dict.size(c.covered) == dict.size(s) {
            True -> [c]
            False -> {
              let children =
                generic_candidates(
                  s,
                  c.position,
                  c.direction,
                  c.covered,
                  following,
                )
              case
                list.find(children, fn(child) {
                  dict.size(child.covered) == dict.size(s)
                })
              {
                Ok(complete) -> [complete]
                Error(_) ->
                  generic_expand(
                    s,
                    tokens,
                    rest,
                    list.append([c, ..result], children),
                  )
              }
            }
          }
        }
      }
    }
  }
}

fn generic_candidates(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  tokens: List(String),
) -> List(Candidate) {
  let last = case list.last(tokens) {
    Ok(token) -> token
    Error(_) -> ""
  }
  let two_left = case list.reverse(tokens) {
    ["L", "L", ..] -> True
    _ -> False
  }
  let actions = case last != "R" && !two_left {
    True -> [Candidate(["L"], p, { d + 3 } % 4, visited)]
    False -> []
  }
  let actions = case last != "L" && last != "R" {
    True -> list.append(actions, [Candidate(["R"], p, { d + 1 } % 4, visited)])
    False -> actions
  }
  let actions = case tokens == [] || last == "L" || last == "R" {
    True -> generic_forward(s, p, d, visited, 0, actions)
    False -> actions
  }
  generic_expand(s, tokens, actions, [])
}

fn compare(a: Candidate, b: Candidate) {
  case int.compare(dict.size(b.covered), dict.size(a.covered)) {
    order.Eq -> {
      let ta = string.join(a.tokens, ",")
      let tb = string.join(b.tokens, ",")
      case int.compare(string.length(tb), string.length(ta)) {
        order.Eq -> string.compare(ta, tb)
        other -> other
      }
    }
    other -> other
  }
}

fn try_existing(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  routines: List(List(String)),
  main: List(Int),
  remaining: List(List(String)),
  index: Int,
  generic: Bool,
) -> Result(Movement, Nil) {
  case remaining {
    [] -> Error(Nil)
    [routine, ..rest] -> {
      let answer = case apply(s, p, d, visited, routine) {
        Ok(c) ->
          case
            c.position != p
            || c.direction != d
            || dict.size(c.covered) != dict.size(visited)
          {
            True ->
              search(
                s,
                c.position,
                c.direction,
                c.covered,
                routines,
                list.append(main, [index]),
                generic,
              )
            False -> Error(Nil)
          }
        _ -> Error(Nil)
      }
      case answer {
        Ok(_) -> answer
        Error(_) ->
          try_existing(
            s,
            p,
            d,
            visited,
            routines,
            main,
            rest,
            index + 1,
            generic,
          )
      }
    }
  }
}

fn try_new(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  routines: List(List(String)),
  main: List(Int),
  options: List(Candidate),
  generic: Bool,
) -> Result(Movement, Nil) {
  case options {
    [] -> Error(Nil)
    [c, ..rest] -> {
      let answer = case
        list.contains(routines, c.tokens)
        || {
          c.position == p
          && c.direction == d
          && dict.size(c.covered) == dict.size(visited)
        }
      {
        True -> Error(Nil)
        False ->
          search(
            s,
            c.position,
            c.direction,
            c.covered,
            list.append(routines, [c.tokens]),
            list.append(main, [list.length(routines)]),
            generic,
          )
      }
      case answer {
        Ok(_) -> answer
        Error(_) -> try_new(s, p, d, visited, routines, main, rest, generic)
      }
    }
  }
}

fn search(
  s: Set,
  p: Point,
  d: Int,
  visited: Set,
  routines: List(List(String)),
  main: List(Int),
  generic: Bool,
) -> Result(Movement, Nil) {
  case dict.size(visited) == dict.size(s) && routines != [] {
    True ->
      Ok(Movement(
        main,
        list.take(list.append(routines, list.repeat(at(routines, 0), 3)), 3),
      ))
    False ->
      case list.length(main) >= 10 {
        True -> Error(Nil)
        False ->
          case
            try_existing(s, p, d, visited, routines, main, routines, 0, generic)
          {
            Ok(answer) -> Ok(answer)
            Error(_) ->
              case list.length(routines) < 3 {
                True ->
                  try_new(
                    s,
                    p,
                    d,
                    visited,
                    routines,
                    main,
                    list.sort(
                      case generic {
                        True -> generic_candidates(s, p, d, visited, [])
                        False -> candidates(s, p, d, visited, [])
                      },
                      compare,
                    ),
                    generic,
                  )
                False -> Error(Nil)
              }
          }
      }
  }
}

fn validate(s: Set, p: Point, d: Int, m: Movement) {
  let assert True =
    m.main != []
    && list.length(m.main) <= 10
    && list.length(m.routines) == 3
    && list.all(m.main, fn(i) { i >= 0 && i < 3 })
    && list.all(m.routines, fn(r) {
      r != [] && string.length(string.join(r, ",")) <= 20
    })
  let tokens = list.flat_map(m.main, fn(i) { at(m.routines, i) })
  let assert Ok(c) = apply(s, p, d, dict.from_list([#(p, Nil)]), tokens)
  let assert True = dict.size(c.covered) == dict.size(s)
}

fn plan(s: Set, p: Point, d: Int) -> Movement {
  let initial = dict.from_list([#(p, Nil)])
  let answer = case search(s, p, d, initial, [], [], False) {
    Ok(answer) -> Ok(answer)
    Error(_) -> search(s, p, d, initial, [], [], True)
  }
  let assert Ok(answer) = answer
  validate(s, p, d, answer)
  answer
}

pub fn solve(text: String, part: Int) -> String {
  let program = ic.parse(text)
  let #(s, p, d) = camera(program)
  case part {
    1 -> int.to_string(alignment(s))
    _ -> {
      let m = plan(s, p, d)
      let main =
        list.map(m.main, fn(i) { at(["A", "B", "C"], i) }) |> string.join(",")
      let routines =
        list.map(m.routines, fn(r) { string.join(r, ",") }) |> string.join("\n")
      let commands = main <> "\n" <> routines <> "\nn\n"
      let input =
        string.to_utf_codepoints(commands)
        |> list.map(string.utf_codepoint_to_int)
      let assert [_, ..rest] = program
      let output = ic.execute([2, ..rest], input)
      let assert Ok(dust) = list.last(output)
      let assert True = dust > 255
      int.to_string(dust)
    }
  }
}

pub fn self_test() {
  let #(s, _, _) =
    parse_map(
      "..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n",
    )
  let assert 76 = alignment(s)
  list.each(
    ["..#\n..#\n^##\n", "##^##\n#.#.#\n#####\n", "#\n#\n^\n", ".#.\n#^#\n"],
    fn(text) {
      let #(s, p, d) = parse_map(text)
      validate(s, p, d, plan(s, p, d))
    },
  )
  let #(s, p, d) = parse_map("#\n#\n^\n")
  validate(s, p, d, Movement([0], [["2", "L"], ["2", "L"], ["2", "L"]]))
  let assert Ok(back) =
    apply(s, p, d, dict.from_list([#(p, Nil)]), ["2", "L", "L", "2"])
  let assert True = back.position == p
}
