import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub const sample = "[1518-11-03 00:09] wakes up\n[1518-11-01 00:00] Guard #10 begins shift\n[1518-11-01 00:05] falls asleep\n[1518-11-01 00:07] wakes up\n[1518-11-02 00:00] Guard #99 begins shift\n[1518-11-02 00:08] falls asleep\n[1518-11-02 00:09] wakes up\n[1518-11-03 00:00] Guard #99 begins shift\n[1518-11-03 00:08] falls asleep"

type Event {
  Event(stamp: String, date: String, hour: Int, minute: Int, text: String)
}

type State {
  State(
    counts: Dict(Int, List(Int)),
    guard: Int,
    asleep: Int,
    date: String,
    previous: String,
  )
}

fn number(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_utf_codepoints(s), fn(c) {
      let c = string.utf_codepoint_to_int(c)
      c >= 48 && c <= 57
    })
  let assert Ok(n) = int.parse(s)
  n
}

fn parse(line: String) -> Event {
  let assert [stamp, text] = string.split(string.trim(line), "] ")
  let assert True = string.starts_with(stamp, "[") && string.length(stamp) == 17
  let stamp = string.drop_start(stamp, 1)
  let assert [date, time] = string.split(stamp, " ")
  let assert [year, month, day] = string.split(date, "-")
  let assert [hour, minute] = string.split(time, ":")
  let assert True =
    string.length(year) == 4
    && string.length(month) == 2
    && string.length(day) == 2
    && string.length(hour) == 2
    && string.length(minute) == 2
  let year = number(year)
  let month = number(month)
  let day = number(day)
  let hour = number(hour)
  let minute = number(minute)
  let leap = year % 4 == 0 && { year % 100 != 0 || year % 400 == 0 }
  let days = case month {
    2 ->
      case leap {
        True -> 29
        False -> 28
      }
    4 | 6 | 9 | 11 -> 30
    _ -> 31
  }
  let assert True =
    year > 0
    && month >= 1
    && month <= 12
    && day > 0
    && day <= days
    && hour < 24
    && minute < 60
  Event(stamp, date, hour, minute, text)
}

pub fn solve(source: String, part: Int) -> Int {
  let events =
    source
    |> string.split("\n")
    |> list.filter(fn(l) { string.trim(l) != "" })
    |> list.map(parse)
    |> list.sort(fn(a, b) { string.compare(a.stamp, b.stamp) })
  let assert True = events != []
  let state =
    list.fold(events, State(dict.new(), 0, -1, "", ""), fn(s, e) {
      let assert True = s.previous != e.stamp
      let s = State(..s, previous: e.stamp)
      case string.split(e.text, " ") {
        ["Guard", id, "begins", "shift"] -> {
          let assert True = string.starts_with(id, "#") && s.asleep == -1
          let id = number(string.drop_start(id, 1))
          let assert True = id > 0 && id <= 1_000_000_000
          let ms = result.unwrap(dict.get(s.counts, id), list.repeat(0, 60))
          State(..s, guard: id, counts: dict.insert(s.counts, id, ms))
        }
        ["falls", "asleep"] -> {
          let assert True = s.guard > 0 && s.asleep == -1 && e.hour == 0
          State(..s, asleep: e.minute, date: e.date)
        }
        ["wakes", "up"] -> {
          let assert True =
            s.asleep >= 0
            && e.hour == 0
            && e.date == s.date
            && s.asleep < e.minute
          let assert Ok(ms) = dict.get(s.counts, s.guard)
          let ms =
            list.index_map(ms, fn(n, m) {
              case m >= s.asleep && m < e.minute {
                True -> n + 1
                False -> n
              }
            })
          State(..s, counts: dict.insert(s.counts, s.guard, ms), asleep: -1)
        }
        _ -> panic as "Invalid event"
      }
    })
  let assert True = state.asleep == -1
  let entries =
    dict.to_list(state.counts) |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
  let #(selected, _) =
    list.fold(entries, #(0, -1), fn(best, entry) {
      let total = list.fold(entry.1, 0, fn(a, b) { a + b })
      case total > best.1 {
        True -> #(entry.0, total)
        False -> best
      }
    })
  let #(_, guard, minute) =
    list.fold(entries, #(-1, 0, 0), fn(best, entry) {
      case part == 1 && entry.0 != selected {
        True -> best
        False ->
          list.index_fold(entry.1, best, fn(best, count, m) {
            case count > best.0 {
              True -> #(count, entry.0, m)
              False -> best
            }
          })
      }
    })
  guard * minute
}
