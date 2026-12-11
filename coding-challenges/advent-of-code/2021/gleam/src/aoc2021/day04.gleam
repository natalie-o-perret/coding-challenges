import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

fn winner(board: List(List(Int)), marked: Dict(Int, Nil)) -> Bool {
  list.any(board, fn(row) { list.all(row, fn(n) { dict.has_key(marked, n) }) })
  || list.any(u.range(0, 4), fn(i) {
    list.all(board, fn(row) { dict.has_key(marked, u.at(row, i)) })
  })
}

fn score(board: List(List(Int)), marked: Dict(Int, Nil), n: Int) -> Int {
  list.flatten(board)
  |> list.filter(fn(x) { !dict.has_key(marked, x) })
  |> int.sum
  |> int.multiply(n)
}

fn play(
  draws: List(Int),
  boards: List(List(List(Int))),
  marked: Dict(Int, Nil),
  part: Int,
) -> Int {
  let assert [n, ..draws] = draws
  let marked = dict.insert(marked, n, Nil)
  let won = list.filter(boards, fn(b) { winner(b, marked) })
  let live = list.filter(boards, fn(b) { !winner(b, marked) })
  case won, live, part {
    [board, ..], _, 1 -> score(board, marked, n)
    [_, ..], [], _ -> score(u.at(list.reverse(won), 0), marked, n)
    _, _, _ -> play(draws, live, marked, part)
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let assert [draws, ..blocks] = u.blocks(text)
  let assert True = u.matches(draws, "[0-9]+(,[0-9]+)*")
  let boards =
    list.map(blocks, fn(block) {
      u.lines(block)
      |> list.map(fn(line) {
        let assert True = u.matches(line, "\\s*[0-9]+(\\s+[0-9]+){4}\\s*")
        u.ints(line)
      })
    })
  let assert True =
    boards != []
    && list.all(boards, fn(b) {
      list.length(b) == 5 && list.all(b, fn(r) { list.length(r) == 5 })
    })
  play(u.ints(draws), boards, dict.new(), part)
}

pub fn check() {
  let text =
    "1,2,3,4,5\n\n1 2 3 4 5\n6 7 8 9 10\n11 12 13 14 15\n16 17 18 19 20\n21 22 23 24 25"
  let assert 1550 = solve(text, 1)
  let assert 1550 = solve(text, 2)
  let assert 1550 = solve(string.replace(text, "\n", "\r\n"), 1)
  let assert 1550 = solve(string.replace(text, "\n", "\r\n"), 2)
}
