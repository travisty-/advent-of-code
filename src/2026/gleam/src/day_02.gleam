import aoc
import aoc/parse
import gleam/int
import gleam/list
import gleam/order

const start = 0

pub fn main() -> Nil {
  aoc.run("02", part_one, part_two)
}

pub fn part_one(input: String) -> Result(Int, Nil) {
  parse.chars(input)
  |> list.map(position)
  |> total_distance
  |> Ok
}

pub fn part_two(input: String) -> Result(Int, Nil) {
  parse.chars(input)
  |> list.map(position)
  |> list.sort(max_distance)
  |> total_distance
  |> Ok
}

fn position(color: String) -> Int {
  case color {
    "r" -> 0
    "o" -> 1
    "y" -> 2
    "g" -> 3
    "b" -> 4
    "v" -> 5
    _ -> panic
  }
}

fn total_distance(positions: List(Int)) -> Int {
  [start, ..positions]
  |> list.window_by_2
  |> list.map(fn(step) { distance(step.0, step.1) })
  |> int.sum
}

fn max_distance(a: Int, b: Int) -> order.Order {
  int.compare(distance(start, b), distance(start, a))
}

fn distance(current: Int, next: Int) -> Int {
  case next > current {
    True -> next - current
    False -> next - current + 6
  }
}
