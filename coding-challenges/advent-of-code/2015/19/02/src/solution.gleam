import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Rule =
  #(String, String)

type TokenRule =
  #(List(String), List(String))

type Costs =
  Dict(String, Int)

type Array(a)

type Option(a) {
  Default(a)
}

@external(erlang, "array", "new")
fn array_new(size: Int, options: List(Option(a))) -> Array(a)

@external(erlang, "array", "get")
fn get(index: Int, array: Array(a)) -> a

@external(erlang, "array", "set")
fn put(index: Int, value: a, array: Array(a)) -> Array(a)

fn molecule(text: String) -> Result(String, Nil) {
  let valid =
    text != ""
    && list.all(string.to_utf_codepoints(text), fn(cp) {
      let c = string.utf_codepoint_to_int(cp)
      { c >= 48 && c <= 57 }
      || { c >= 65 && c <= 90 }
      || { c >= 97 && c <= 122 }
    })
  case valid {
    True -> Ok(text)
    False -> Error(Nil)
  }
}

fn parse(text: String) -> Result(#(List(Rule), String), Nil) {
  case
    text |> string.trim |> string.replace("\r\n", "\n") |> string.split("\n\n")
  {
    [rules, target] -> {
      use target <- result.try(molecule(target))
      use rules <- result.try(
        list.try_map(string.split(rules, "\n"), fn(line) {
          case string.split(line, " => ") {
            [left, right] -> {
              use left <- result.try(molecule(left))
              use right <- result.try(molecule(right))
              Ok(#(left, right))
            }
            _ -> Error(Nil)
          }
        }),
      )
      Ok(#(rules, target))
    }
    _ -> Error(Nil)
  }
}

fn character(code: Int) -> String {
  let assert Ok(cp) = string.utf_codepoint(code)
  string.from_utf_codepoints([cp])
}

fn tokenize(chars: List(Int)) -> Result(List(String), Nil) {
  case chars {
    [] -> Ok([])
    [101, ..rest] -> {
      use tail <- result.try(tokenize(rest))
      Ok(["e", ..tail])
    }
    [a, b, ..rest] if a >= 65 && a <= 90 && b >= 97 && b <= 122 -> {
      use tail <- result.try(tokenize(rest))
      Ok([character(a) <> character(b), ..tail])
    }
    [a, ..rest] if a >= 65 && a <= 90 -> {
      use tail <- result.try(tokenize(rest))
      Ok([character(a), ..tail])
    }
    _ -> Error(Nil)
  }
}

fn atoms(text: String) -> Result(List(String), Nil) {
  tokenize(list.map(string.to_utf_codepoints(text), string.utf_codepoint_to_int))
}

fn replacements(word: String, left: String, right: String) -> List(String) {
  int.range(0, string.length(word), [], fn(found, i) {
    case string.starts_with(string.drop_start(word, i), left) {
      True -> [
        string.slice(word, 0, i)
          <> right
          <> string.drop_start(word, i + string.length(left)),
        ..found
      ]
      False -> found
    }
  })
}

type State {
  State(priority: Int, cost: Int, word: String)
}

fn enqueue(queue: List(State), state: State) -> List(State) {
  case queue {
    [] -> [state]
    [head, ..tail] ->
      case state.priority <= head.priority {
        True -> [state, ..queue]
        False -> [head, ..enqueue(tail, state)]
      }
  }
}

fn search(
  queue: List(State),
  best: Costs,
  rules: List(Rule),
  shrink: Int,
) -> Result(Int, Nil) {
  case queue {
    [] -> Error(Nil)
    [state, ..queue] -> {
      case dict.get(best, state.word) != Ok(state.cost) {
        True -> search(queue, best, rules, shrink)
        False ->
          case state.word {
            "e" -> Ok(state.cost)
            _ -> {
              let #(queue, best) =
                list.fold(rules, #(queue, best), fn(acc, rule) {
                  let #(left, right) = rule
                  list.fold(
                    replacements(state.word, right, left),
                    acc,
                    fn(acc, next) {
                      let #(queue, best) = acc
                      let cost = state.cost + 1
                      case dict.get(best, next) {
                        Ok(old) if old <= cost -> acc
                        _ -> {
                          let estimate =
                            { string.length(next) - 1 + shrink - 1 } / shrink
                          #(
                            enqueue(queue, State(cost + estimate, cost, next)),
                            dict.insert(best, next, cost),
                          )
                        }
                      }
                    },
                  )
                })
              search(queue, best, rules, shrink)
            }
          }
      }
    }
  }
}

fn reverse_search(rules: List(Rule), target: String) -> Result(Int, Nil) {
  let assert True =
    list.all(rules, fn(rule) { string.length(rule.1) >= string.length(rule.0) })
    as "Raw-string search requires nonshrinking rules"
  let shrink =
    list.fold(rules, 1, fn(maximum, rule) {
      int.max(maximum, string.length(rule.1) - string.length(rule.0))
    })
  let estimate = { string.length(target) - 1 + shrink - 1 } / shrink
  search(
    [State(estimate, 0, target)],
    dict.from_list([#(target, 0)]),
    rules,
    shrink,
  )
}

type Grammar {
  Grammar(
    binary: Dict(String, List(#(String, String, Int))),
    units: Dict(String, List(String)),
    symbols: Set(String),
    next: Int,
  )
}

fn add_binary(
  grammar: Grammar,
  child: String,
  parent: String,
  sibling: String,
  weight: Int,
) -> Grammar {
  let edges = dict.get(grammar.binary, child) |> result.unwrap([])
  Grammar(
    ..grammar,
    binary: dict.insert(grammar.binary, child, [
      #(parent, sibling, weight),
      ..edges
    ]),
  )
}

fn binarize(
  grammar: Grammar,
  parent: String,
  children: List(String),
  weight: Int,
) -> Grammar {
  case children {
    [a, b] -> add_binary(grammar, a, parent, b, weight)
    [a, ..rest] -> {
      let helper = "#" <> int.to_string(grammar.next)
      let grammar =
        Grammar(
          ..grammar,
          next: grammar.next + 1,
          symbols: set.insert(grammar.symbols, helper),
        )
      binarize(add_binary(grammar, a, parent, helper, weight), helper, rest, 0)
    }
    _ -> panic as "Empty production"
  }
}

fn unit_closure(
  pending: List(#(String, Int)),
  units: Dict(String, List(String)),
  costs: Costs,
) -> Costs {
  case pending {
    [] -> costs
    [#(child, cost), ..pending] ->
      case dict.get(costs, child) {
        Ok(old) if old <= cost -> unit_closure(pending, units, costs)
        _ -> {
          let parents =
            dict.get(units, child)
            |> result.unwrap([])
            |> list.map(fn(parent) { #(parent, cost + 1) })
          unit_closure(
            list.append(parents, pending),
            units,
            dict.insert(costs, child, cost),
          )
        }
      }
  }
}

fn relax(costs: Costs, symbol: String, cost: Int) -> Costs {
  case dict.get(costs, symbol) {
    Ok(old) if old <= cost -> costs
    _ -> dict.insert(costs, symbol, cost)
  }
}

fn chart_minimum(
  rules: List(TokenRule),
  target: List(String),
) -> Result(Int, Nil) {
  let symbols =
    list.append(
      ["e", ..target],
      list.flat_map(rules, fn(rule) { list.append(rule.0, rule.1) }),
    )
  let grammar =
    list.fold(
      rules,
      Grammar(dict.new(), dict.new(), set.from_list(symbols), 0),
      fn(grammar, rule) {
        let assert [parent] = rule.0
        case rule.1 {
          [child] -> {
            let parents = dict.get(grammar.units, child) |> result.unwrap([])
            Grammar(
              ..grammar,
              units: dict.insert(grammar.units, child, [parent, ..parents]),
            )
          }
          children -> binarize(grammar, parent, children, 1)
        }
      },
    )
  // Unit closure handles cycles. Only one binarised edge costs a rewrite.
  let closure =
    grammar.symbols
    |> set.to_list
    |> list.map(fn(symbol) {
      #(
        symbol,
        unit_closure([#(symbol, 0)], grammar.units, dict.new()) |> dict.to_list,
      )
    })
    |> dict.from_list
  let n = list.length(target)
  let stride = n + 1
  let chart =
    int.range(
      1,
      n + 1,
      array_new(stride * stride, [Default(dict.new())]),
      fn(chart, length) {
        int.range(0, n - length + 1, chart, fn(chart, start) {
          let end = start + length
          let initial = case length {
            1 -> {
              let assert [symbol, ..] = list.drop(target, start)
              dict.from_list([#(symbol, 0)])
            }
            _ -> dict.new()
          }
          let base =
            int.range(start + 1, end, initial, fn(cell, split) {
              let right = get(split * stride + end, chart)
              dict.fold(
                get(start * stride + split, chart),
                cell,
                fn(cell, child, cost) {
                  let edges =
                    dict.get(grammar.binary, child) |> result.unwrap([])
                  list.fold(edges, cell, fn(cell, edge) {
                    let #(parent, sibling, weight) = edge
                    case dict.get(right, sibling) {
                      Ok(other) -> relax(cell, parent, cost + other + weight)
                      Error(_) -> cell
                    }
                  })
                },
              )
            })
          let closed =
            dict.fold(base, base, fn(cell, child, cost) {
              let assert Ok(ancestors) = dict.get(closure, child)
              list.fold(ancestors, cell, fn(cell, ancestor) {
                relax(cell, ancestor.0, cost + ancestor.1)
              })
            })
          put(start * stride + end, closed, chart)
        })
      },
    )
  dict.get(get(n, chart), "e")
}

fn minimum(rules: List(Rule), target: String) -> Result(Int, Nil) {
  let token_rules =
    list.try_map(rules, fn(rule) {
      use left <- result.try(atoms(rule.0))
      use right <- result.try(atoms(rule.1))
      Ok(#(left, right))
    })
  case token_rules, atoms(target) {
    Ok(token_rules), Ok(token_target) -> {
      let symbols =
        list.append(
          token_target,
          list.flat_map(token_rules, fn(rule) { rule.1 }),
        )
      let safe =
        list.all(token_rules, fn(rule) { list.length(rule.0) == 1 })
        && list.all(rules, fn(rule) {
          let aligned =
            list.all(symbols, fn(atom) {
              atom == rule.0 || !string.contains(atom, rule.0)
            })
          // A two-letter LHS can also straddle X + e.
          let crosses =
            string.length(rule.0) == 2
            && string.ends_with(rule.0, "e")
            && list.contains(symbols, string.slice(rule.0, 0, 1))
            && list.contains(symbols, "e")
          aligned && !crosses
        })
      case safe {
        True -> chart_minimum(token_rules, token_target)
        False -> reverse_search(rules, target)
      }
    }
    _, _ -> reverse_search(rules, target)
  }
}

fn solve(text: String) -> Int {
  let assert Ok(#(rules, target)) = parse(text) as "Invalid replacement input"
  let assert Ok(answer) = minimum(rules, target)
    as "Molecule cannot be derived from e"
  answer
}

fn bfs(queue: List(String), rules: List(Rule), costs: Costs) -> Costs {
  case queue {
    [] -> costs
    [word, ..queue] -> {
      let assert Ok(cost) = dict.get(costs, word)
      let #(queue, costs) =
        list.fold(rules, #(queue, costs), fn(acc, rule) {
          list.fold(replacements(word, rule.0, rule.1), acc, fn(acc, next) {
            let #(queue, costs) = acc
            case string.length(next) <= 3 && !dict.has_key(costs, next) {
              True -> #(
                list.append(queue, [next]),
                dict.insert(costs, next, cost + 1),
              )
              False -> acc
            }
          })
        })
      bfs(queue, rules, costs)
    }
  }
}

pub fn main() {
  let sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
  let assert 3 = solve(sample <> "HOH")
  let assert 6 = solve(sample <> "HOHOHO")
  let assert 2 = solve("e => AB\nAB => ABA\n\nABA")
  let assert 1 = solve("e => ABCD\n\nABCD")
  let assert 2 = solve("e => He\nH => HO\n\nHOe")
  let assert 2 = solve("e => H2O\nH => OO\n\nOO2O")
  let assert 4 = solve("e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ")
  let choices = [
    #("e", "A"),
    #("e", "B"),
    #("A", "AA"),
    #("A", "B"),
    #("B", "AB"),
    #("B", "A"),
  ]
  // Every subset, including unit cycles and unreachable words, checked against BFS.
  int.range(0, 64, Nil, fn(_, mask) {
    let rules =
      choices
      |> list.index_map(fn(rule, i) { #(rule, i) })
      |> list.filter_map(fn(pair) {
        case int.bitwise_and(mask, int.bitwise_shift_left(1, pair.1)) != 0 {
          True -> Ok(pair.0)
          False -> Error(Nil)
        }
      })
    let distances = bfs(["e"], rules, dict.from_list([#("e", 0)]))
    int.range(1, 4, Nil, fn(_, length) {
      int.range(0, int.bitwise_shift_left(1, length), Nil, fn(_, bits) {
        let word =
          int.range(0, length, "", fn(word, i) {
            word
            <> case int.bitwise_and(bits, int.bitwise_shift_left(1, i)) == 0 {
              True -> "A"
              False -> "B"
            }
          })
        let assert True = minimum(rules, word) == dict.get(distances, word)
        Nil
      })
    })
  })
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
