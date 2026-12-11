import gleam/dict
import gleam/int
import gleam/list
import gleam/string

type Ins =
  #(Int, Int, Int, Int)

const indexes = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]

const ops = [
  "addr",
  "addi",
  "mulr",
  "muli",
  "banr",
  "bani",
  "borr",
  "bori",
  "setr",
  "seti",
  "gtir",
  "gtri",
  "gtrr",
  "eqir",
  "eqri",
  "eqrr",
]

fn get(xs: List(a), i: Int) -> a {
  let assert [x, ..] = list.drop(xs, i)
  let assert True = i >= 0
  x
}

fn put(xs: List(a), i: Int, x: a) -> List(a) {
  list.index_map(xs, fn(old, j) {
    case i == j {
      True -> x
      False -> old
    }
  })
}

fn ra(o: Int) -> Bool {
  o <= 8 || o == 11 || o == 12 || o == 14 || o == 15
}

fn rb(o: Int) -> Bool {
  list.contains([0, 2, 4, 6, 10, 12, 13, 15], o)
}

fn valid(x: Int, n: Int) -> Bool {
  x >= 0 && x < n
}

fn apply(v: Ins, r: List(Int)) -> Result(List(Int), Nil) {
  let #(o, a, b, c) = v
  case
    valid(o, 16)
    && valid(c, list.length(r))
    && { !ra(o) || valid(a, list.length(r)) }
    && { !rb(o) || valid(b, list.length(r)) }
  {
    False -> Error(Nil)
    True -> {
      let x = case ra(o) {
        True -> get(r, a)
        False -> a
      }
      let y = case rb(o) {
        True -> get(r, b)
        False -> b
      }
      let value = case o {
        0 | 1 -> x + y
        2 | 3 -> x * y
        4 | 5 -> int.bitwise_and(x, y)
        6 | 7 -> int.bitwise_or(x, y)
        8 | 9 -> x
        10 | 11 | 12 ->
          case x > y {
            True -> 1
            False -> 0
          }
        _ ->
          case x == y {
            True -> 1
            False -> 0
          }
      }
      Ok(put(r, c, value))
    }
  }
}

fn nums(s: String) -> List(Int) {
  let tokens = case
    string.starts_with(s, "Before:") || string.starts_with(s, "After:")
  {
    True -> {
      let assert [_, body] = string.split(s, ":")
      let body = string.trim(body)
      let assert True =
        string.starts_with(body, "[") && string.ends_with(body, "]")
      body
      |> string.drop_start(1)
      |> string.drop_end(1)
      |> string.split(",")
      |> list.map(string.trim)
    }
    False ->
      s
      |> string.replace("\t", " ")
      |> string.split(" ")
      |> list.filter(fn(s) { s != "" })
  }
  let assert True = list.length(tokens) == 4
  list.map(tokens, fn(s) {
    let assert Ok(n) = int.parse(s)
    n
  })
}

fn instruction(s: String) -> Ins {
  let assert [o, a, b, c] = nums(s)
  #(o, a, b, c)
}

fn search(
  m: List(List(Int)),
  assigned: List(Int),
  used: List(Int),
) -> List(List(Int)) {
  let pending = indexes |> list.filter(fn(i) { get(assigned, i) < 0 })
  case pending {
    [] -> [assigned]
    _ -> {
      let sorted =
        list.sort(pending, fn(a, b) {
          int.compare(
            list.length(
              list.filter(get(m, a), fn(x) { !list.contains(used, x) }),
            ),
            list.length(
              list.filter(get(m, b), fn(x) { !list.contains(used, x) }),
            ),
          )
        })
      let i = get(sorted, 0)
      choose(
        list.filter(get(m, i), fn(x) { !list.contains(used, x) }),
        m,
        assigned,
        used,
        i,
        [],
      )
    }
  }
}

fn choose(
  options: List(Int),
  m: List(List(Int)),
  assigned: List(Int),
  used: List(Int),
  i: Int,
  answers: List(List(Int)),
) -> List(List(Int)) {
  case options, list.length(answers) > 1 {
    _, True -> answers
    [], _ -> answers
    [op, ..rest], _ ->
      choose(
        rest,
        m,
        assigned,
        used,
        i,
        list.take(
          list.append(answers, search(m, put(assigned, i, op), [op, ..used])),
          2,
        ),
      )
  }
}

fn mapping(m: List(List(Int))) -> List(Int) {
  let assert [answer] = search(m, list.repeat(-1, 16), [])
  answer
}

fn samples(
  lines: List(String),
  m: List(List(Int)),
  program: List(Ins),
  total: Int,
) -> #(List(List(Int)), List(Ins), Int) {
  case lines {
    [] -> #(m, list.reverse(program), total)
    [line, ..rest] ->
      case string.starts_with(line, "Before:") {
        True -> {
          let assert [ins, after, ..rest] = rest
          let assert False = string.contains(ins, ":")
          let assert True = string.starts_with(after, "After:")
          let before = nums(line)
          let after = nums(after)
          let #(code, a, b, c) = instruction(ins)
          let assert True =
            list.length(before) == 4
            && list.length(after) == 4
            && valid(code, 16)
            && valid(c, 4)
          let matches =
            list.filter(indexes, fn(op) {
              apply(#(op, a, b, c), before) == Ok(after)
            })
          let extra = case list.length(matches) >= 3 {
            True -> 1
            False -> 0
          }
          samples(
            rest,
            put(
              m,
              code,
              list.filter(get(m, code), fn(x) { list.contains(matches, x) }),
            ),
            program,
            total + extra,
          )
        }
        False -> {
          let assert False = string.contains(line, ":")
          let ins = instruction(line)
          let assert True = valid(ins.0, 16) && valid(ins.3, 4)
          samples(rest, m, [ins, ..program], total)
        }
      }
  }
}

fn day16(source: String, part: Int) -> Int {
  let lines =
    string.split(source, "\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
  let #(m, p, total) = samples(lines, list.repeat(indexes, 16), [], 0)
  case part {
    1 -> total
    _ -> {
      let table = mapping(m)
      let r =
        list.fold(p, [0, 0, 0, 0], fn(r, v) {
          let assert Ok(r) = apply(#(get(table, v.0), v.1, v.2, v.3), r)
          r
        })
      get(r, 0)
    }
  }
}

fn parse(source: String) -> #(Int, List(Ins)) {
  let lines =
    string.split(source, "\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
  let assert [head, ..rest] = lines
  let assert ["#ip", ip] =
    head
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
  let assert Ok(ip) = int.parse(ip)
  let assert True = valid(ip, 6)
  let p =
    list.map(rest, fn(line) {
      let assert [name, a, b, c] =
        line
        |> string.replace("\t", " ")
        |> string.split(" ")
        |> list.filter(fn(s) { s != "" })
      let assert Ok(#(_, o)) =
        ops
        |> list.index_map(fn(n, i) { #(n, i) })
        |> list.find(fn(v) { v.0 == name })
      let assert Ok(a) = int.parse(a)
      let assert Ok(b) = int.parse(b)
      let assert Ok(c) = int.parse(c)
      let v = #(o, a, b, c)
      let assert Ok(_) = apply(v, [0, 0, 0, 0, 0, 0])
      v
    })
  #(ip, p)
}

fn distinct(v: List(Int)) -> Bool {
  list.all(v, fn(x) { valid(x, 6) })
  && list.length(list.unique(v)) == list.length(v)
}

fn block(p: List(Ins), pc: Int, e: List(Ins)) -> Bool {
  list.drop(p, pc)
  |> list.take(list.length(e))
  |> list.map(fn(v) {
    case v.0 == 8 || v.0 == 9 {
      True -> #(v.0, v.1, 0, v.3)
      False -> v
    }
  })
  == e
}

fn divisors(n: Int, d: Int, acc: Int) -> Int {
  case d > n / d {
    True -> acc
    False -> {
      let extra = case n % d == 0 {
        False -> 0
        True ->
          case d == n / d {
            True -> d
            False -> d + n / d
          }
      }
      divisors(n, d + 1, acc + extra)
    }
  }
}

fn accelerate(
  p: List(Ins),
  pc: Int,
  ip: Int,
  r: List(Int),
) -> Result(#(Int, List(Int)), Nil) {
  let divisor = case pc + 15 <= list.length(p) {
    False -> Error(Nil)
    True -> {
      let x = get(p, pc).3
      let y = get(p, pc + 1).3
      let t = get(p, pc + 2).3
      let n = get(p, pc + 3).2
      let a = get(p, pc + 6).3
      let e = [
        #(9, 1, 0, x),
        #(9, 1, 0, y),
        #(2, x, y, t),
        #(15, t, n, t),
        #(0, t, ip, ip),
        #(1, ip, 1, ip),
        #(0, x, a, a),
        #(1, y, 1, y),
        #(12, y, n, t),
        #(0, ip, t, ip),
        #(9, pc + 1, 0, ip),
        #(1, x, 1, x),
        #(12, x, n, t),
        #(0, t, ip, ip),
        #(9, pc, 0, ip),
      ]
      case distinct([ip, x, y, t, n, a]) && block(p, pc, e) && get(r, n) > 0 {
        True -> {
          let target = get(r, n)
          Ok(#(
            pc + 15,
            r
              |> put(a, divisors(target, 1, get(r, a)))
              |> put(x, target + 1)
              |> put(y, target + 1)
              |> put(t, 1)
              |> put(ip, pc + 14),
          ))
        }
        False -> Error(Nil)
      }
    }
  }
  case divisor, pc + 11 <= list.length(p) {
    Ok(_), _ -> divisor
    _, False -> Error(Nil)
    _, True -> {
      let q = get(p, pc).3
      let t = get(p, pc + 1).3
      let n = get(p, pc + 3).2
      let jump = get(p, pc + 10).1
      let e = [
        #(9, 0, 0, q),
        #(1, q, 1, t),
        #(3, t, 256, t),
        #(12, t, n, t),
        #(0, t, ip, ip),
        #(1, ip, 1, ip),
        #(9, pc + 8, 0, ip),
        #(1, q, 1, q),
        #(9, pc, 0, ip),
        #(8, q, 0, n),
        #(9, jump, 0, ip),
      ]
      case distinct([ip, q, t, n]) && block(p, pc, e) && get(r, n) >= 0 {
        True ->
          Ok(#(
            jump + 1,
            r
              |> put(q, get(r, n) / 256)
              |> put(t, 1)
              |> put(n, get(r, n) / 256)
              |> put(ip, jump),
          ))
        False -> Error(Nil)
      }
    }
  }
}

fn step(p: List(Ins), pc: Int, ip: Int, r: List(Int)) -> #(Int, List(Int)) {
  case accelerate(p, pc, ip, r) {
    Ok(next) -> next
    Error(_) -> {
      let assert Ok(r) = apply(get(p, pc), r)
      #(get(r, ip) + 1, r)
    }
  }
}

fn run19(p: List(Ins), pc: Int, ip: Int, r: List(Int)) -> Int {
  case valid(pc, list.length(p)) {
    False -> get(r, 0)
    True -> {
      let #(next, r) = step(p, pc, ip, put(r, ip, pc))
      run19(p, next, ip, r)
    }
  }
}

fn exit_halts(p: List(Ins), pc: Int, ip: Int, seen: List(Int)) -> Bool {
  case valid(pc, list.length(p)) {
    False -> True
    True -> {
      let v = get(p, pc)
      case !list.contains(seen, pc) && v.0 == 9 && v.3 == ip {
        True -> exit_halts(p, v.1 + 1, ip, [pc, ..seen])
        False -> False
      }
    }
  }
}

fn run21(
  p: List(Ins),
  pc: Int,
  ip: Int,
  r: List(Int),
  watch: Int,
  other: Int,
  flag: Int,
  part: Int,
  states: dict.Dict(List(Int), Nil),
  values: dict.Dict(Int, Nil),
  last: Result(Int, Nil),
) -> Int {
  case valid(pc, list.length(p)) {
    False ->
      panic as "False continuation must reach a repeating checkpoint state"
    True -> {
      let r = put(r, ip, pc)
      case pc == watch {
        True -> {
          let v = get(r, other)
          case dict.has_key(states, r) {
            True -> {
              let assert Ok(v) = last
              v
            }
            False -> {
              let last = case
                v >= 0
                && !dict.has_key(values, v)
                && { last == Error(Nil) || part == 2 }
              {
                True -> Ok(v)
                False -> last
              }
              run21(
                p,
                pc + 1,
                ip,
                put(r, flag, 0),
                watch,
                other,
                flag,
                part,
                dict.insert(states, r, Nil),
                dict.insert(values, v, Nil),
                last,
              )
            }
          }
        }
        False -> {
          let #(next, r) = step(p, pc, ip, r)
          run21(p, next, ip, r, watch, other, flag, part, states, values, last)
        }
      }
    }
  }
}

fn day21(source: String, part: Int) -> Int {
  let #(ip, p) = parse(source)
  let assert True = ip != 0
  let watches =
    p
    |> list.index_map(fn(v, i) { #(v, i) })
    |> list.filter(fn(v) { v.0.0 == 15 && { v.0.1 == 0 } != { v.0.2 == 0 } })
  let assert [#(v, watch)] = watches
  let flag = v.3
  let other = case v.1 == 0 {
    True -> v.2
    False -> v.1
  }
  let assert True =
    watch + 1 < list.length(p)
    && flag != 0
    && flag != ip
    && list.contains(
      [#(0, flag, ip, ip), #(0, ip, flag, ip)],
      get(p, watch + 1),
    )
    && exit_halts(p, watch + 3, ip, [])
  let assert True =
    p
    |> list.index_map(fn(v, j) {
      v.3 != 0
      && { j == watch || !{ ra(v.0) && v.1 == 0 || rb(v.0) && v.2 == 0 } }
    })
    |> list.all(fn(b) { b })
  run21(
    p,
    0,
    ip,
    [0, 0, 0, 0, 0, 0],
    watch,
    other,
    flag,
    part,
    dict.new(),
    dict.new(),
    Error(Nil),
  )
}

pub fn solve(source: String, day: Int, part: Int) -> Int {
  case day {
    16 -> day16(source, part)
    19 -> {
      let #(ip, p) = parse(source)
      run19(p, 0, ip, [part - 1, 0, 0, 0, 0, 0])
    }
    21 -> day21(source, part)
    _ -> panic as "day"
  }
}

pub fn self_test() {
  let divisor =
    "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5"
  let assert 1013 = solve(divisor, 19, 2)
  let division =
    "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5"
  let assert 3_906_250_000 = day21(division, 1)
  let assert 0 = day21(division, 2)
  let assert 1 = day16("Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]", 1)
  let assert True =
    mapping(
      list.map(indexes, fn(i) {
        case i {
          1 -> [0, 1]
          _ -> [i]
        }
      }),
    )
    == indexes
  let assert 8 = solve("#ip 5\naddi 0 7 0\nseti 99 0 5", 19, 2)
  let s = "#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5"
  let assert 1 = day21(s, 1)
  let assert 0 = day21(s, 2)
  let duplicate =
    "#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5"
  let assert 1 = day21(duplicate, 1)
  let assert 2 = day21(duplicate, 2)
}
