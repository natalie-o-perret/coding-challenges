import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

type Cache =
  Dict(List(Int), Bool)

fn sum(weights: List(Int)) -> Int {
  list.fold(weights, 0, fn(a, b) { a + b })
}

fn skip_equal(
  candidates: List(Int),
  weight: Int,
  kept: List(Int),
) -> #(List(Int), List(Int)) {
  case candidates {
    [w, ..rest] if w == weight -> skip_equal(rest, weight, [w, ..kept])
    _ -> #(candidates, kept)
  }
}

fn partition(
  weights: List(Int),
  groups: Int,
  target: Int,
  memo: Cache,
) -> #(Bool, Cache) {
  case groups {
    1 -> #(True, memo)
    _ ->
      case dict.get(memo, weights) {
        Ok(value) -> #(value, memo)
        Error(_) -> {
          let #(possible, memo) = case weights {
            [w, ..rest] if w <= target ->
              fill(rest, [], target - w, groups, target, memo)
            _ -> #(False, memo)
          }
          #(possible, dict.insert(memo, weights, possible))
        }
      }
  }
}

fn fill(
  candidates: List(Int),
  kept: List(Int),
  need: Int,
  groups: Int,
  target: Int,
  memo: Cache,
) -> #(Bool, Cache) {
  case need {
    0 ->
      partition(
        list.append(list.reverse(kept), candidates),
        groups - 1,
        target,
        memo,
      )
    _ ->
      case candidates {
        [] -> #(False, memo)
        [w, ..rest] -> {
          case sum(candidates) < need {
            True -> #(False, memo)
            False -> {
              let #(possible, memo) = case w <= need {
                True -> fill(rest, kept, need - w, groups, target, memo)
                False -> #(False, memo)
              }
              case possible {
                True -> #(True, memo)
                False -> {
                  let #(rest, kept) = skip_equal(rest, w, [w, ..kept])
                  fill(rest, kept, need, groups, target, memo)
                }
              }
            }
          }
        }
      }
  }
}

fn choose(
  candidates: List(Int),
  kept: List(Int),
  count: Int,
  need: Int,
  product: Int,
  groups: Int,
  target: Int,
  best: Option(Int),
  memo: Cache,
) -> #(Option(Int), Cache) {
  case count {
    0 ->
      case need {
        0 -> {
          let #(possible, memo) =
            partition(
              list.append(list.reverse(kept), candidates),
              groups - 1,
              target,
              memo,
            )
          let best = case possible, best {
            True, Some(value) -> Some(int.min(value, product))
            True, None -> Some(product)
            False, _ -> best
          }
          #(best, memo)
        }
        _ -> #(best, memo)
      }
    _ -> {
      let bounded = case best {
        Some(value) -> product >= value
        None -> False
      }
      case
        list.length(candidates) < count
        || sum(list.take(candidates, count)) < need
        || sum(list.take(list.reverse(candidates), count)) > need
        || bounded
      {
        True -> #(best, memo)
        False ->
          case candidates {
            [] -> #(best, memo)
            [w, ..rest] -> {
              let #(best, memo) = case w <= need {
                True ->
                  choose(
                    rest,
                    kept,
                    count - 1,
                    need - w,
                    product * w,
                    groups,
                    target,
                    best,
                    memo,
                  )
                False -> #(best, memo)
              }
              let #(rest, kept) = skip_equal(rest, w, [w, ..kept])
              choose(
                rest,
                kept,
                count,
                need,
                product,
                groups,
                target,
                best,
                memo,
              )
            }
          }
      }
    }
  }
}

fn find_size(
  weights: List(Int),
  size: Int,
  groups: Int,
  target: Int,
  memo: Cache,
) -> Result(Int, String) {
  case size > list.length(weights) {
    True -> Error("Packages cannot be partitioned into equal-weight groups")
    False -> {
      let #(best, memo) =
        choose(weights, [], size, target, 1, groups, target, None, memo)
      case best {
        Some(value) -> Ok(value)
        None -> find_size(weights, size + 1, groups, target, memo)
      }
    }
  }
}

fn solve(input: List(Int), groups: Int) -> Result(Int, String) {
  case input == [] || list.any(input, fn(w) { w <= 0 }) {
    True -> Error("Package weights must be positive")
    False ->
      case sum(input) % groups {
        0 ->
          find_size(
            list.sort(input, fn(a, b) { int.compare(b, a) }),
            1,
            groups,
            sum(input) / groups,
            dict.new(),
          )
        _ -> Error("Total weight must be divisible by the group count")
      }
  }
}

pub fn main() {
  let sample = [1, 2, 3, 4, 5, 7, 8, 9, 10, 11]
  let assert Ok(99) = solve(sample, 3)
  let assert Ok(44) = solve(sample, 4)
  let assert Ok(90) = solve([1, 2, 3, 4, 5, 9, 10, 12, 14], 3)
  let assert Ok(4) = solve([1, 1, 1, 1, 2, 2, 2, 2], 3)
  let assert Ok(2) = solve([1, 1, 1, 1, 2, 2, 2, 2], 4)
  let assert Ok(1) = solve(list.repeat(1, 36), 3)
  let assert Ok(1_000_000_000_000_000_000_000_000) =
    solve(list.repeat(1_000_000_000_000, 6), 3)
  list.each([[], [0, 1, 2], [-1, 2, 2], [1, 2, 4], [1, 2, 3, 6]], fn(invalid) {
    let assert Error(_) = solve(invalid, 3)
  })
  let weights =
    aoc.read_input()
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(word) { word != "" })
    |> list.map(fn(word) {
      let assert Ok(w) = int.parse(word) as "Expected integer package weights"
      w
    })
  let assert Ok(answer) = solve(weights, 4)
    as "Invalid or impossible package partition"
  io.println("Gleam: " <> int.to_string(answer))
}
