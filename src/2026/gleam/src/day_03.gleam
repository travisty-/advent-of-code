import aoc
import aoc/parse
import gleam/int
import gleam/list
import gleam/pair
import gleam/result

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

fn to_coordinates(grid: List(List(String))) -> List(#(Int, Int)) {
  list.index_map(grid, fn(line, row) {
    list.index_map(line, fn(char, col) {
      case char {
        "#" -> Ok(#(row, col))
        _ -> Error(Nil)
      }
    })
  })
  |> list.flatten
  |> result.values
}

fn count_squares(coordinates: List(#(Int, Int))) -> Int {
  let assert Ok(row_max) =
    coordinates
    |> list.map(pair.first)
    |> list.max(int.compare)

  let assert Ok(col_max) =
    coordinates
    |> list.map(pair.second)
    |> list.max(int.compare)

  list.map(coordinates, fn(coordinate) {
    let #(row, col) = coordinate

    let bounds = int.min(row_max - row, col_max - col) + 1

    int.range(1, bounds, [], list.prepend)
    |> list.count(fn(n) {
      let corners = [
        #(row, col),
        #(row, col + n),
        #(row + n, col),
        #(row + n, col + n),
      ]

      list.all(corners, fn(corner) { list.contains(coordinates, corner) })
    })
  })
  |> int.sum
}

fn count_rotated_squares(coordinates: List(#(Int, Int))) -> Int {
  coordinates
  |> list.combination_pairs
  |> list.map(fn(pair) { into_square(pair, coordinates) })
  |> list.filter(fn(square) { !list.is_empty(square) })
  |> list.unique
  |> list.length
}

fn into_square(
  pair: #(#(Int, Int), #(Int, Int)),
  coordinates: List(#(Int, Int)),
) -> List(#(Int, Int)) {
  let distance = #(pair.1.0 - pair.0.0, pair.1.1 - pair.0.1)

  let corners =
    [
      pair.0,
      pair.1,
      #(pair.0.0 + distance.1, pair.0.1 - distance.0),
      #(pair.1.0 + distance.1, pair.1.1 - distance.0),
    ]
    |> list.sort(fn(a, b) { int.compare(b.0, a.0) })
    |> list.sort(fn(a, b) { int.compare(b.1, a.1) })

  case list.all(corners, fn(corner) { list.contains(coordinates, corner) }) {
    True -> corners
    False -> []
  }
}
