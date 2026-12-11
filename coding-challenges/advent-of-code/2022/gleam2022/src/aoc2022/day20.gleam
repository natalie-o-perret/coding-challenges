import aoc2022/util as u
import gleam/int
import gleam/list

pub fn solve(s: String, part: Int) -> String {
  let key = case part {
    1 -> 1
    _ -> 811_589_153
  }
  let values = u.lines(s) |> list.map(fn(line) { u.number(line) * key })
  let n = list.length(values)
  let assert True = n > 1
  let original = list.index_map(values, fn(value, id) { #(id, value) })
  let rounds = case part {
    1 -> 1
    _ -> 10
  }
  let mixed =
    list.fold(u.range(1, rounds), original, fn(order, _) {
      list.fold(original, order, fn(order, item) {
        let assert Ok(position) = u.find_index(order, fn(p) { p.0 == item.0 })
        let remaining = list.filter(order, fn(p) { p.0 != item.0 })
        let target = u.modulo(position + item.1, n - 1)
        list.append(list.take(remaining, target), [
          item,
          ..list.drop(remaining, target)
        ])
      })
    })
  let assert [zero] = list.filter(original, fn(p) { p.1 == 0 })
  let assert Ok(zero_position) = u.find_index(mixed, fn(p) { p.0 == zero.0 })
  [1000, 2000, 3000]
  |> list.map(fn(offset) { u.at(mixed, { zero_position + offset } % n).1 })
  |> u.sum
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("1\n2\n-3\n3\n-2\n0\n4", part)
    == case part {
      1 -> "3"
      _ -> "1623178306"
    }
  Nil
}
