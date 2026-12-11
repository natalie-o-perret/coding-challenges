import aoc2021/util as u
import gleam/int
import gleam/list
import gleam/string

type State =
  #(List(Int), List(List(Int)))

fn code(c: String) -> Int {
  case c {
    "." -> 0
    "A" -> 1
    "B" -> 2
    "C" -> 3
    "D" -> 4
    _ -> panic as "Invalid amphipod"
  }
}

fn energy(c: Int) -> Int {
  case c {
    1 -> 1
    2 -> 10
    3 -> 100
    4 -> 1000
    _ -> panic
  }
}

fn door(j: Int) -> Int {
  2 + 2 * j
}

fn clear(hall: List(Int), a: Int, b: Int) -> Bool {
  let indices = case a < b {
    True -> u.range(a + 1, b)
    False -> u.range(b, a - 1)
  }
  list.all(indices, fn(i) { u.at(hall, i) == 0 })
}

fn ready(room: List(Int), c: Int) -> Bool {
  list.contains(room, 0) && list.all(room, fn(x) { x == 0 || x == c })
}

fn bottom(room: List(Int)) -> Int {
  list.index_map(room, fn(c, i) { #(i, c) })
  |> list.filter(fn(p) { p.1 == 0 })
  |> list.fold(-1, fn(n, p) { int.max(n, p.0) })
}

fn set_room(rooms: List(List(Int)), j: Int, d: Int, c: Int) -> List(List(Int)) {
  u.put(rooms, j, u.put(u.at(rooms, j), d, c))
}

fn moves(state: State) -> List(#(State, Int)) {
  let #(hall, rooms) = state
  let stops = [0, 1, 3, 5, 7, 9, 10]
  let arrivals =
    list.filter_map(stops, fn(i) {
      let c = u.at(hall, i)
      case c {
        0 -> Error(Nil)
        _ -> {
          let j = c - 1
          let room = u.at(rooms, j)
          case ready(room, c) && clear(hall, i, door(j)) {
            False -> Error(Nil)
            True -> {
              let d = bottom(room)
              Ok(#(
                #(u.put(hall, i, 0), set_room(rooms, j, d, c)),
                energy(c) * { int.absolute_value(i - door(j)) + d + 1 },
              ))
            }
          }
        }
      }
    })
  let departures =
    list.flat_map(u.range(0, 3), fn(j) {
      let room = u.at(rooms, j)
      let indexed = list.index_map(room, fn(c, d) { #(d, c) })
      case list.find(indexed, fn(p) { p.1 != 0 }) {
        Error(_) -> []
        Ok(#(top, c)) ->
          case list.all(list.drop(room, top), fn(x) { x == j + 1 }) {
            True -> []
            False -> {
              let from = door(j)
              let base = set_room(rooms, j, top, 0)
              let hall_moves =
                list.filter_map(stops, fn(i) {
                  case u.at(hall, i) == 0 && clear(hall, from, i) {
                    False -> Error(Nil)
                    True ->
                      Ok(#(
                        #(u.put(hall, i, c), base),
                        energy(c) * { top + 1 + int.absolute_value(from - i) },
                      ))
                  }
                })
              let dest = c - 1
              let target = u.at(rooms, dest)
              case
                dest != j && ready(target, c) && clear(hall, from, door(dest))
              {
                False -> hall_moves
                True -> {
                  let d = bottom(target)
                  [
                    #(
                      #(hall, set_room(base, dest, d, c)),
                      energy(c)
                        * {
                        top + d + 2 + int.absolute_value(from - door(dest))
                      },
                    ),
                    ..hall_moves
                  ]
                }
              }
            }
          }
      }
    })
  list.append(arrivals, departures)
}

fn parse(text: String, part: Int) -> State {
  let assert ["#############", hall_line, ..body] = u.lines(text)
  let assert True =
    u.matches(hall_line, "#[.A-D]{11}#")
    && u.at(list.reverse(body), 0) == "  #########"
  let hall =
    string.to_graphemes(hall_line)
    |> list.drop(1)
    |> list.take(11)
    |> list.map(code)
  let body = list.take(body, list.length(body) - 1)
  let assert [first, ..rest] = body
  let assert True =
    u.matches(first, "###[.A-D]#[.A-D]#[.A-D]#[.A-D]###")
    && list.all(rest, fn(row) {
      u.matches(row, "  #[.A-D]#[.A-D]#[.A-D]#[.A-D]#")
    })
  let rows =
    list.map(body, fn(row) {
      let chars = string.to_graphemes(row)
      list.map([3, 5, 7, 9], fn(i) { code(u.at(chars, i)) })
    })
  let rows = case rows, part {
    [a, b], 2 -> [a, [4, 3, 2, 1], [4, 2, 1, 3], b]
    _, _ -> rows
  }
  let depth = list.length(rows)
  let rooms =
    list.map(u.range(0, 3), fn(j) { list.map(rows, fn(row) { u.at(row, j) }) })
  let population = list.append(hall, list.flatten(rooms)) |> u.frequencies
  let assert True =
    { depth == 2 || depth == 4 }
    && list.all([2, 4, 6, 8], fn(i) { u.at(hall, i) == 0 })
    && list.all(rooms, fn(room) {
      list.drop_while(room, fn(c) { c == 0 }) |> list.all(fn(c) { c != 0 })
    })
    && list.all([1, 2, 3, 4], fn(c) { u.get(population, c, 0) == depth })
  #(hall, rooms)
}

pub fn solve(text: String, part: Int) -> Int {
  u.dijkstra(
    parse(text, part),
    fn(state) {
      list.all(state.0, fn(c) { c == 0 })
      && {
        list.index_map(state.1, fn(room, j) {
          list.all(room, fn(c) { c == j + 1 })
        })
        |> list.all(fn(x) { x })
      }
    },
    moves,
  )
}

pub fn check() {
  let assert 0 =
    solve(
      "#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #########",
      1,
    )
  let assert True = clear(list.repeat(0, 11), 2, 8)
}
