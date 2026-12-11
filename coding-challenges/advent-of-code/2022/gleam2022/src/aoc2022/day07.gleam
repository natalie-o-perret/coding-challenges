import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub fn solve(s: String, part: Int) -> String {
  let #(_, files) =
    list.fold(u.lines(s), #([], dict.from_list([#([""], 0)])), fn(state, line) {
      let #(path, files) = state
      case string.split(line, " ") {
        ["$", "cd", "/"] -> #([], files)
        ["$", "cd", ".."] -> #(list.take(path, list.length(path) - 1), files)
        ["$", "cd", directory] -> #(
          list.append(path, [directory]),
          dict.insert(files, list.append(path, [directory, ""]), 0),
        )
        ["dir", directory] -> #(
          path,
          dict.insert(files, list.append(path, [directory, ""]), 0),
        )
        [size, name] ->
          case int.parse(size) {
            Ok(size) -> #(
              path,
              dict.insert(files, list.append(path, [name]), size),
            )
            Error(_) -> state
          }
        _ -> state
      }
    })
  let sizes =
    dict.fold(files, dict.new(), fn(sizes, path, size) {
      list.fold(u.range(0, list.length(path) - 1), sizes, fn(sizes, n) {
        let key = list.take(path, n)
        dict.insert(sizes, key, result.unwrap(dict.get(sizes, key), 0) + size)
      })
    })
  case part {
    1 -> dict.values(sizes) |> list.filter(fn(n) { n <= 100_000 }) |> u.sum
    _ -> {
      let assert Ok(total) = dict.get(sizes, [])
      dict.values(sizes)
      |> list.filter(fn(n) { n >= total - 40_000_000 })
      |> u.minimum
    }
  }
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("$ cd /\n10 a\n$ cd b\n5 c", part)
    == case part {
      1 -> "20"
      _ -> "5"
    }
  Nil
}
