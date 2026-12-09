import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list

fn deterministic(a: Int, b: Int, sa: Int, sb: Int, rolls: Int) -> Int {
  let move =
    list.map(u.range(rolls, rolls + 2), fn(r) { r % 100 + 1 }) |> int.sum
  let a = { a - 1 + move } % 10 + 1
  let sa = sa + a
  case sa >= 1000 {
    True -> sb * { rolls + 3 }
    False -> deterministic(b, a, sb, sa, rolls + 3)
  }
}

type State =
  #(Int, Int, Int, Int)

type Wins =
  #(Int, Int)

fn quantum(
  state: State,
  memo: Dict(State, Wins),
) -> #(Wins, Dict(State, Wins)) {
  let #(a, b, sa, sb) = state
  case sb >= 21, dict.get(memo, state) {
    True, _ -> #(#(0, 1), memo)
    _, Ok(wins) -> #(wins, memo)
    _, _ -> {
      let #(wins, memo) =
        list.fold(
          [#(3, 1), #(4, 3), #(5, 6), #(6, 7), #(7, 6), #(8, 3), #(9, 1)],
          #(#(0, 0), memo),
          fn(acc, roll) {
            let position = { a - 1 + roll.0 } % 10 + 1
            let #(other, memo) =
              quantum(#(b, position, sb, sa + position), acc.1)
            #(#(acc.0.0 + roll.1 * other.1, acc.0.1 + roll.1 * other.0), memo)
          },
        )
      #(wins, dict.insert(memo, state, wins))
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let assert [first, second] = u.lines(text)
  let assert True =
    u.matches(first, "Player 1 starting position: (10|[1-9])")
    && u.matches(second, "Player 2 starting position: (10|[1-9])")
  let assert [1, a] = u.ints(first)
  let assert [2, b] = u.ints(second)
  case part {
    1 -> deterministic(a, b, 0, 0, 0)
    _ -> {
      let #(wins, _) = quantum(#(a, b, 0, 0), dict.new())
      int.max(wins.0, wins.1)
    }
  }
}

pub fn check() {
  let text = "Player 1 starting position: 4\nPlayer 2 starting position: 8"
  let assert 739_785 = solve(text, 1)
  let assert 444_356_092_776_315 = solve(text, 2)
}
