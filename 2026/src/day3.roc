import "./day3/full.txt" as full : Str

Point := { x : I64, y : I64 }.{
	flip : Point -> Point
	flip = |p| { x: p.y, y: p.x }

	plus : Point, Point -> Point
	plus = |a, b| { x: a.x + b.x, y: a.y + b.y }

	is_eq : _
	to_hash : _
}

parse : Str -> Try(
	{ dict : Dict(Point, [Mark, Empty]), max_y : I64, max_x : I64 },
	[InvalidChar(U8), InvalidNumCols({ prev : I64, cur : I64, row : I64 })],
)
parse = |str| {
	lines = str
		.split_on("\n")
		.keep_if(|s| s != "")

	(out_dict, out_max_x) = (
		lines
			.rev()
			.fold_with_index(
				Ok((Dict.empty(), 0.I64)),
				|try, row, y_u64| {
					y = y_u64.to_i64_wrap()
					match try {
						Err(_) => try
						Ok((dict, max_x)) => {
							row_count = row.count_utf8_bytes().to_i64_wrap()

							next_max_x : I64
							next_max_x = if max_x == 0 {
								row_count
							} else {
								if max_x != row_count {
									return Err(
										InvalidNumCols({
											prev: max_x,
											cur: row_count,
											row: y,
										}),
									)
								} else {
									max_x
								}
							}

							next_dict : Dict(Point, [Mark, Empty])
							next_dict = (
								row
									.to_utf8()
									.fold_with_index(
										Ok(dict),
										|try_dict_inner, char, x_u64| {
											x = x_u64.to_i64_wrap()
											match try_dict_inner {
												Err(e) => Err(e)
												Ok(dict_inner) => match char {
													'#' => Ok(Dict.insert(dict_inner, Point.{ x, y }, Mark))
													'.' => Ok(Dict.insert(dict_inner, Point.{ x, y }, Empty))
													_ => Err(InvalidChar(char))
												}
											}
										},
									)
							)?

							Ok((next_dict, next_max_x))
						}
					}
				},
			)
	)?

	Ok({ dict: out_dict, max_y: lines.len().to_i64_wrap(), max_x: out_max_x })
}

part1 : Str -> Try(U32, _)
part1 = |input| {
	{ dict, max_y, max_x } = parse(input)?

	# approach:
	# * points are organized like a cartesian grid
	# * traverse the square point by point, left-to-right bottom-to-top
	# * for each point, collect other Marks in the same row or col, only to the right and up
	# * iterate over possible squares with targeted lookups based on other square locations

	var $num_squares = 0.U32

	for x in 0..<max_x {
		for y in 0..<max_y {
			if dict.get({ x, y }) == Ok(Mark) {
				possible_points = {
					var $possible_points = List.with_capacity(((max_x - x) + (max_y - y)).to_u64_wrap())

					for next_x in (x + 1)..<max_x {
						if dict.get({ x: next_x, y }) == Ok(Mark) {
							$possible_points = $possible_points.append({ x: next_x, y })
						}
					}

					$possible_points
				}

				for point in possible_points {
					x_dist = point.x - x
					next_y = y + x_dist
					points_to_check =
						[{ x, y: next_y }, { x: point.x, y: next_y }]
					if points_to_check.all(|p| dict.get(p) == Ok(Mark)) {
						$num_squares = $num_squares + 1
					}
				}
			}
		}
	}

	Ok($num_squares)
}

part2 : Str -> Try(U32, _)
part2 = |input| {
	{ dict, max_y, max_x } = parse(input)?

	# ensure well-formed
	if max_x != max_y {
		return Err(GridNotSquare({ got_x: max_x, got_y: max_y }))
	}
	if max_x.mod_by(2) != 1 {
		return Err(GridHasNoCenter(max_x))
	}

	var $num_squares = 0.U32

	for y in 0..<max_y {
		for x in 0..<max_x {
			bottom_left_point = { x, y }

			if dict.get(bottom_left_point) == Ok(Mark) {
				max_dist = max_x
				var $x_budget = max_dist
				for next_y in y..<(y + max_dist) {
					for next_x in (x + 1)..<$x_budget {
						top_left_point = { x: next_x, y: next_y }

						if dict.get(top_left_point) == Ok(Mark) {
							x_diff = I64.abs(bottom_left_point.x - top_left_point.x)
							y_diff = I64.abs(bottom_left_point.y - top_left_point.y)

							top_right_point = top_left_point + { x: y_diff, y: -x_diff }
							bottom_right_point = bottom_left_point + { x: y_diff, y: -x_diff }

							if dict.get(top_right_point) == Ok(Mark) and dict.get(bottom_right_point) == Ok(Mark) {
								$num_squares = $num_squares + 1
							}
						}
					}

					$x_budget = $x_budget - 1
				}
			}
		}
	}

	Ok($num_squares)
}

expect parse(
	\\#..#
	\\.##.
) == Ok({
	dict: Dict.from_list([
		# bottom row
		({ x: 0, y: 0 }, Empty),
		({ x: 1, y: 0 }, Mark),
		({ x: 2, y: 0 }, Mark),
		({ x: 3, y: 0 }, Empty),
		# top row
		({ x: 0, y: 1 }, Mark),
		({ x: 1, y: 1 }, Empty),
		({ x: 2, y: 1 }, Empty),
		({ x: 3, y: 1 }, Mark),
	]),
	max_x: 4,
	max_y: 2,
})

expect part1(
	\\#...#
	\\.....
	\\.....
	\\.....
	\\#...#
) == Ok(1)
expect part1(
	\\.#..#
	\\.....
	\\.....
	\\.#..#
	\\.....
) == Ok(1)
expect part1(
	\\.....
	\\.....
	\\.##..
	\\.##..
	\\.....
) == Ok(1)
expect part1(
	\\#.###
	\\.##.#
	\\##.##
	\\.#.#.
	\\.##.#
) == Ok(1)
expect part1(
	\\#..#
	\\.##.
	\\.##.
	\\#..#
) == Ok(2)
expect part1(
	\\#...#..
	\\.......
	\\..#...#
	\\.......
	\\#...#..
	\\.......
	\\..#...#
) == Ok(2)
expect part1(
	\\#.#.#
	\\.....
	\\#.#.#
	\\.....
	\\#.#.#
) == Ok(5)
expect part1(
	\\#####
	\\#####
	\\#####
	\\#####
	\\#####
) == Ok(30)
expect part1(full) == Ok(418)

expect part2(
	\\#...#
	\\.....
	\\.....
	\\.....
	\\#...#
) == Ok(1)
expect part2(
	\\.#...
	\\....#
	\\.....
	\\#....
	\\...#.
) == Ok(1)
expect part2(
	\\..#..
	\\.....
	\\#...#
	\\.....
	\\..#..
) == Ok(1)
expect part2(
	\\....#..
	\\.......
	\\#......
	\\.......
	\\......#
	\\.......
	\\..#....
) == Ok(1)
expect part2(
	\\#..#..#
	\\.......
	\\.......
	\\#..#..#
	\\.......
	\\.......
	\\#..#..#
) == Ok(6)
expect part2(
	\\..#....
	\\....#..
	\\.#....#
	\\...#...
	\\#....#.
	\\..#....
	\\....#..
) == Ok(6)
expect part2(
	\\#.###
	\\.##.#
	\\##.##
	\\.#.#.
	\\.##.#
) == Ok(5)
expect part2(
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
) == Ok(196)
expect part2(full) == Ok(2544)

main! = |_args| {}
