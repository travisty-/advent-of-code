import aoc
import aoc/parse
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}

type Coordinate {
  Coordinate(x: Int, y: Int)
}

pub fn main() -> Nil {
  aoc.run("03", part_one, part_two)
}

pub fn part_one(input: String) -> Result(Int, Nil) {
  input
  |> parse.grid
  |> to_coordinates
  |> count_squares
  |> Ok
}

pub fn part_two(input: String) -> Result(Int, Nil) {
  input
  |> parse.grid
  |> to_coordinates
  |> count_rotated_squares
  |> Ok
}

fn to_coordinates(grid: List(List(String))) -> List(Coordinate) {
  list.index_map(grid, fn(line, y) {
    list.index_map(line, fn(char, x) {
      case char {
        "#" -> Ok(Coordinate(x, y))
        _ -> Error(Nil)
      }
    })
  })
  |> list.flatten
  |> result.values
}

fn count_squares(coordinates: List(Coordinate)) -> Int {
  let assert Ok(max_x) =
    coordinates
    |> list.map(fn(coordinate) { coordinate.x })
    |> list.max(int.compare)

  let assert Ok(max_y) =
    coordinates
    |> list.map(fn(coordinate) { coordinate.y })
    |> list.max(int.compare)

  let lookup = set.from_list(coordinates)

  list.map(coordinates, fn(coordinate) {
    let Coordinate(x, y) = coordinate

    let bounds = int.min(max_x - x, max_y - y) + 1

    int.range(1, bounds, [], list.prepend)
    |> list.count(fn(n) {
      let corners = [
        Coordinate(x, y),
        Coordinate(x, y + n),
        Coordinate(x + n, y),
        Coordinate(x + n, y + n),
      ]

      list.all(corners, fn(corner) { set.contains(lookup, corner) })
    })
  })
  |> int.sum
}

fn count_rotated_squares(coordinates: List(Coordinate)) -> Int {
  let lookup = set.from_list(coordinates)

  coordinates
  |> list.combination_pairs
  |> list.filter_map(fn(edge) { into_square(edge, lookup) })
  |> set.from_list
  |> set.size
}

fn into_square(
  edge: #(Coordinate, Coordinate),
  lookup: Set(Coordinate),
) -> Result(Set(Coordinate), Nil) {
  let #(a, b) = edge
  let offset = Coordinate(b.x - a.x, b.y - a.y)

  let corners = [
    a,
    b,
    Coordinate(a.x + offset.y, a.y - offset.x),
    Coordinate(b.x + offset.y, b.y - offset.x),
  ]

  case list.all(corners, fn(corner) { set.contains(lookup, corner) }) {
    True -> Ok(set.from_list(corners))
    False -> Error(Nil)
  }
}
