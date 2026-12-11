import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

type Stock =
  #(Int, Int, Int)

type Robots =
  #(Int, Int, Int, Int)

type Cache =
  dict.Dict(#(Int, Stock, Robots), Int)

fn stock_at(s: Stock, i: Int) -> Int {
  case i {
    0 -> s.0
    1 -> s.1
    _ -> s.2
  }
}

fn robots_at(r: Robots, i: Int) -> Int {
  case i {
    0 -> r.0
    1 -> r.1
    2 -> r.2
    _ -> r.3
  }
}

fn build(r: Robots, i: Int) -> Robots {
  case i {
    0 -> #(r.0 + 1, r.1, r.2, r.3)
    1 -> #(r.0, r.1 + 1, r.2, r.3)
    2 -> #(r.0, r.1, r.2 + 1, r.3)
    _ -> #(r.0, r.1, r.2, r.3 + 1)
  }
}

fn wait(need: Int, production: Int) -> Option(Int) {
  case need <= 0, production {
    True, _ -> Some(0)
    False, 0 -> None
    _, _ -> Some({ need + production - 1 } / production)
  }
}

fn search(
  time: Int,
  stock: Stock,
  robots: Robots,
  costs: List(Stock),
  limits: Stock,
  cache: Cache,
) -> #(Int, Cache) {
  let capped =
    list.map(u.range(0, 2), fn(i) {
      int.min(
        stock_at(stock, i),
        int.max(
          0,
          time * stock_at(limits, i) - robots_at(robots, i) * { time - 1 },
        ),
      )
    })
  let assert [a, b, c] = capped
  let stock = #(a, b, c)
  let key = #(time, stock, robots)
  case dict.get(cache, key) {
    Ok(answer) -> #(answer, cache)
    Error(_) -> {
      let #(answer, cache) =
        list.fold([3, 2, 1, 0], #(robots.3 * time, cache), fn(state, kind) {
          case kind < 3 && robots_at(robots, kind) >= stock_at(limits, kind) {
            True -> state
            False -> {
              let cost = u.at(costs, kind)
              let waits =
                list.map(u.range(0, 2), fn(i) {
                  wait(
                    stock_at(cost, i) - stock_at(stock, i),
                    robots_at(robots, i),
                  )
                })
              case waits {
                [Some(a), Some(b), Some(c)] -> {
                  let elapsed = int.max(a, int.max(b, c)) + 1
                  let left = time - elapsed
                  let robots_next = build(robots, kind)
                  let upper =
                    robots.3
                    * elapsed
                    + robots_next.3
                    * left
                    + left
                    * { left - 1 }
                    / 2
                  case left <= 0 || upper <= state.0 {
                    True -> state
                    False -> {
                      let next = #(
                        stock.0 + robots.0 * elapsed - cost.0,
                        stock.1 + robots.1 * elapsed - cost.1,
                        stock.2 + robots.2 * elapsed - cost.2,
                      )
                      let #(score, cache) =
                        search(left, next, robots_next, costs, limits, state.1)
                      #(int.max(state.0, robots.3 * elapsed + score), cache)
                    }
                  }
                }
                _ -> state
              }
            }
          }
        })
      #(answer, dict.insert(cache, key, answer))
    }
  }
}

pub fn geodes(blueprint: List(Int), minutes: Int) -> Int {
  let assert [_, ore, clay, obs_ore, obs_clay, geo_ore, geo_obs] = blueprint
  let costs = [
    #(ore, 0, 0),
    #(clay, 0, 0),
    #(obs_ore, obs_clay, 0),
    #(geo_ore, 0, geo_obs),
  ]
  let limits = #(u.maximum([ore, clay, obs_ore, geo_ore]), obs_clay, geo_obs)
  search(minutes, #(0, 0, 0), #(1, 0, 0, 0), costs, limits, dict.new()).0
}

pub fn solve(s: String, part: Int) -> String {
  let blueprints = u.lines(s) |> list.map(u.numbers)
  case part {
    1 -> blueprints |> list.map(fn(b) { u.at(b, 0) * geodes(b, 24) }) |> u.sum
    _ -> blueprints |> list.take(3) |> list.map(geodes(_, 32)) |> u.product
  }
  |> int.to_string
}

pub fn self_test(_part: Int) {
  let assert 1 = geodes([1, 1, 1, 1, 1, 1, 1], 7)
  Nil
}
