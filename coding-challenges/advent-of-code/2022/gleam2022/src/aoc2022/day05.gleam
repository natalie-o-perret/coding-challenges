import aoc2022/util as u
import gleam/dict
import gleam/list
import gleam/string

pub fn solve(s: String, part: Int) -> String {
  let assert [drawing, commands] = string.split(s, "\n\n")
  let rows = string.split(drawing, "\n")
  let assert [labels, ..rows] = list.reverse(rows)
  let n = labels |> u.numbers |> list.length
  let stacks =
    u.range(0, n - 1)
    |> list.map(fn(i) {
      let stack =
        rows
        |> list.reverse
        |> list.filter_map(fn(row) {
          case row |> string.to_graphemes |> list.drop(1 + i * 4) {
            [c, ..] if c != " " -> Ok(c)
            _ -> Error(Nil)
          }
        })
      #(i + 1, stack)
    })
    |> dict.from_list
  let stacks =
    list.fold(u.lines(commands), stacks, fn(stacks, line) {
      let assert [n, from, to] = u.numbers(line)
      let assert Ok(source) = dict.get(stacks, from)
      let assert Ok(target) = dict.get(stacks, to)
      let assert True = n <= list.length(source)
      case from == to {
        True -> stacks
        False -> {
          let moved = list.take(source, n)
          let moved = case part {
            1 -> list.reverse(moved)
            _ -> moved
          }
          stacks
          |> dict.insert(from, list.drop(source, n))
          |> dict.insert(to, list.append(moved, target))
        }
      }
    })
  u.range(1, n)
  |> list.map(fn(i) {
    let assert Ok([c, ..]) = dict.get(stacks, i)
    c
  })
  |> string.join("")
}

pub fn self_test(part: Int) {
  let assert "AB" = solve("[A] [B]\n 1   2 \n\nmove 1 from 1 to 1", part)
  Nil
}
