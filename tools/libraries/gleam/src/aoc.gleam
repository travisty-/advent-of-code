import argv
import gleam/dynamic/decode.{type Dynamic}
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile

const data = "../data"

/// How long `--time` keeps calling each part, in nanoseconds.
const budget = 1_000_000_000

type Unit {
  Nanosecond
}

@external(erlang, "erlang", "monotonic_time")
fn monotonic_time(unit: Unit) -> Int

pub fn input(name: String) -> String {
  read("inputs/" <> name <> ".txt")
}

pub fn example(name: String) -> String {
  read("examples/" <> name <> ".txt")
}

/// Runs both parts against the input and prints each answer with its time.
/// A part that returns `Error(Nil)` has no answer yet and is printed as `✖`.
/// With `--time` in the arguments, each part is called repeatedly and
/// the mean time is printed.
pub fn run(
  name: String,
  part_one: fn(String) -> Result(a, Nil),
  part_two: fn(String) -> Result(b, Nil),
) -> Nil {
  let input = input(name)
  let benchmark = list.contains(argv.load().arguments, "--time")
  io.println("Part 1: " <> time(fn() { part_one(input) }, benchmark))
  io.println("Part 2: " <> time(fn() { part_two(input) }, benchmark))
}

fn time(part: fn() -> Result(a, Nil), benchmark: Bool) -> String {
  let start = monotonic_time(Nanosecond)
  let result = part()
  let elapsed = monotonic_time(Nanosecond) - start
  case result, benchmark {
    Error(Nil), _ -> "✖"
    Ok(answer), False -> show(answer) <> " (" <> format_duration(elapsed) <> ")"
    Ok(answer), True -> {
      let #(total, samples) = sample(part, start, 1)
      show(answer)
      <> " ("
      <> format_duration(total / samples)
      <> " @ "
      <> int.to_string(samples)
      <> " samples)"
    }
  }
}

/// Calls `part` until the budget since `start` is spent, and returns the time
/// taken and the number of calls. `samples` counts the calls already made.
fn sample(part: fn() -> a, start: Int, samples: Int) -> #(Int, Int) {
  let total = monotonic_time(Nanosecond) - start
  case total >= budget {
    True -> #(total, samples)
    False -> {
      let _ = part()
      sample(part, start, samples + 1)
    }
  }
}

fn format_duration(nanoseconds: Int) -> String {
  case nanoseconds {
    n if n < 1000 -> scale(n, 1, "ns")
    n if n < 1_000_000 -> scale(n, 1000, "µs")
    n if n < 1_000_000_000 -> scale(n, 1_000_000, "ms")
    n -> scale(n, 1_000_000_000, "s")
  }
}

/// Formats a duration in the given unit, rounded to one decimal.
fn scale(nanoseconds: Int, unit: Int, suffix: String) -> String {
  let tenths = { nanoseconds * 10 + unit / 2 } / unit
  int.to_string(tenths / 10) <> "." <> int.to_string(tenths % 10) <> suffix
}

@external(erlang, "gleam_stdlib", "identity")
fn to_dynamic(value: a) -> Dynamic

/// Formats an answer for printing. A `String` is shown as it is, so the
/// printed answer can be submitted as it appears.
fn show(answer: a) -> String {
  case decode.run(to_dynamic(answer), decode.string) {
    Ok(text) -> text
    Error(_) -> string.inspect(answer)
  }
}

fn read(file: String) -> String {
  let file = data <> "/" <> file
  let assert Ok(text) = simplifile.read(file) as { "cannot read " <> file }
  text
}
