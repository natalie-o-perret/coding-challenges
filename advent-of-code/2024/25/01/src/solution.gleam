import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn solve(source: String) -> Int {
  let profiles =
    source
    |> string.replace("\r", "")
    |> string.trim
    |> string.split("\n\n")
    |> list.map(fn(block) {
      let rows = string.split(block, "\n")
      let assert True =
        list.length(rows) == 7
        && list.all(rows, fn(r) {
          string.length(r) == 5
          && list.all(string.to_graphemes(r), fn(c) { c == "#" || c == "." })
        })
      let assert Ok(first) = list.first(rows)
      let assert Ok(last) = list.last(rows)
      let lock = first == "#####" && last == "....."
      let key = first == "....." && last == "#####"
      let assert True = lock || key
      let columns = rows |> list.map(string.to_graphemes) |> list.transpose
      let profile =
        list.map(columns, fn(column) {
          let cells = case lock {
            True -> column
            False -> list.reverse(column)
          }
          let height = list.length(list.take_while(cells, fn(c) { c == "#" }))
          let assert False = list.contains(list.drop(cells, height), "#")
          height - 1
        })
      #(lock, profile)
    })
  let locks = list.filter(profiles, fn(p) { p.0 })
  let keys = list.filter(profiles, fn(p) { !p.0 })
  list.fold(locks, 0, fn(sum, lock) {
    sum
    + list.count(keys, fn(key) {
      list.all(list.zip(lock.1, key.1), fn(p) { p.0 + p.1 <= 5 })
    })
  })
}

pub fn main() {
  let assert 1 =
    solve(
      "#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####",
    )
  let assert 0 =
    solve(
      "#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####",
    )
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
