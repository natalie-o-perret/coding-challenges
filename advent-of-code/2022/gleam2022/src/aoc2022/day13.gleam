import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/order.{type Order, Eq, Gt, Lt}
import gleam/string

type Packet {
  Number(Int)
  Items(List(Packet))
}

fn packet(chars: List(String)) -> #(Packet, List(String)) {
  case chars {
    ["[", ..rest] -> items(rest, [])
    _ -> {
      let digits = list.take_while(chars, fn(c) { int.parse(c) != Error(Nil) })
      let assert True = !list.is_empty(digits)
      #(
        Number(u.number(string.join(digits, ""))),
        list.drop(chars, list.length(digits)),
      )
    }
  }
}

fn items(chars: List(String), out: List(Packet)) -> #(Packet, List(String)) {
  case chars {
    ["]", ..rest] -> #(Items(list.reverse(out)), rest)
    [",", ..rest] -> items(rest, out)
    _ -> {
      let #(p, rest) = packet(chars)
      items(rest, [p, ..out])
    }
  }
}

fn compare(a: Packet, b: Packet) -> Order {
  case a, b {
    Number(a), Number(b) -> int.compare(a, b)
    Number(_), _ -> compare(Items([a]), b)
    _, Number(_) -> compare(a, Items([b]))
    Items([]), Items([]) -> Eq
    Items([]), _ -> Lt
    _, Items([]) -> Gt
    Items([a, ..aa]), Items([b, ..bb]) ->
      case compare(a, b) {
        Eq -> compare(Items(aa), Items(bb))
        order -> order
      }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let packets =
    u.lines(s)
    |> list.filter(fn(line) { !string.is_empty(line) })
    |> list.map(fn(line) {
      let #(p, rest) = packet(string.to_graphemes(line))
      let assert [] = rest
      p
    })
  case part {
    1 ->
      packets
      |> u.chunks(2)
      |> list.index_map(fn(pair, i) {
        let assert [a, b] = pair
        case compare(a, b) {
          Lt -> i + 1
          _ -> 0
        }
      })
      |> u.sum
    _ -> {
      let tagged =
        list.append(list.map(packets, fn(p) { #(p, False) }), [
          #(Items([Items([Number(2)])]), True),
          #(Items([Items([Number(6)])]), True),
        ])
      tagged
      |> list.sort(fn(a, b) { compare(a.0, b.0) })
      |> list.index_map(fn(p, i) {
        case p.1 {
          True -> i + 1
          False -> 1
        }
      })
      |> u.product
    }
  }
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("[1]\n[3]", part)
    == case part {
      1 -> "1"
      _ -> "8"
    }
  Nil
}
