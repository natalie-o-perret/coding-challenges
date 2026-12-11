import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

type Rational {
  Rational(n: Int, d: Int)
}

type Job {
  Value(Int)
  Operation(String, String, String)
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> int.absolute_value(a)
    _ -> gcd(b, a % b)
  }
}

fn rational(n: Int, d: Int) -> Rational {
  let assert True = d != 0
  let g = gcd(n, d)
  let sign = case d < 0 {
    True -> -1
    False -> 1
  }
  Rational(sign * n / g, sign * d / g)
}

fn calculate(op: String, a: Rational, b: Rational) -> Rational {
  case op {
    "+" -> rational(a.n * b.d + b.n * a.d, a.d * b.d)
    "-" -> rational(a.n * b.d - b.n * a.d, a.d * b.d)
    "*" -> rational(a.n * b.n, a.d * b.d)
    "/" -> rational(a.n * b.d, a.d * b.n)
    _ -> panic as "Invalid operator"
  }
}

fn value(
  name: String,
  jobs: dict.Dict(String, Job),
  human: Option(Rational),
) -> Rational {
  case name, human {
    "humn", Some(n) -> n
    _, _ -> {
      let assert Ok(job) = dict.get(jobs, name)
      case job {
        Value(n) -> Rational(n, 1)
        Operation(a, op, b) ->
          calculate(op, value(a, jobs, human), value(b, jobs, human))
      }
    }
  }
}

fn depends(name: String, jobs: dict.Dict(String, Job)) -> Bool {
  case name {
    "humn" -> True
    _ -> {
      let assert Ok(job) = dict.get(jobs, name)
      case job {
        Value(_) -> False
        Operation(a, _, b) -> depends(a, jobs) || depends(b, jobs)
      }
    }
  }
}

fn invert(
  name: String,
  wanted: Rational,
  jobs: dict.Dict(String, Job),
) -> Rational {
  case name {
    "humn" -> wanted
    _ -> {
      let assert Ok(Operation(a, op, b)) = dict.get(jobs, name)
      let left = depends(a, jobs)
      let assert True = left != depends(b, jobs)
      case left {
        True -> {
          let known = value(b, jobs, None)
          let next = case op {
            "+" -> calculate("-", wanted, known)
            "-" -> calculate("+", wanted, known)
            "*" -> calculate("/", wanted, known)
            "/" -> calculate("*", wanted, known)
            _ -> panic
          }
          invert(a, next, jobs)
        }
        False -> {
          let known = value(a, jobs, None)
          let next = case op {
            "+" -> calculate("-", wanted, known)
            "-" -> calculate("-", known, wanted)
            "*" -> calculate("/", wanted, known)
            "/" -> calculate("/", known, wanted)
            _ -> panic
          }
          invert(b, next, jobs)
        }
      }
    }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let jobs =
    u.lines(s)
    |> list.map(fn(line) {
      let assert [name, expression] = string.split(line, ": ")
      let job = case string.split(expression, " ") {
        [n] -> Value(u.number(n))
        [a, op, b] -> Operation(a, op, b)
        _ -> panic as "Invalid job"
      }
      #(name, job)
    })
    |> dict.from_list
  let answer = case part {
    1 -> value("root", jobs, None)
    _ -> {
      let assert Ok(Operation(a, _, b)) = dict.get(jobs, "root")
      let left = depends(a, jobs)
      let assert True = left != depends(b, jobs)
      let candidate = case left {
        True -> invert(a, value(b, jobs, None), jobs)
        False -> invert(b, value(a, jobs, None), jobs)
      }
      let assert True =
        value(a, jobs, Some(candidate)) == value(b, jobs, Some(candidate))
      candidate
    }
  }
  let assert 1 = answer.d
  int.to_string(answer.n)
}

pub fn self_test(part: Int) {
  let assert True =
    solve("root: a + b\na: humn * two\nb: 6\ntwo: 2\nhumn: 3", part)
    == case part {
      1 -> "12"
      _ -> "3"
    }
  Nil
}
