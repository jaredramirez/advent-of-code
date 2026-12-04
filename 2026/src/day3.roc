import "./day3/full.txt" as full : Str

Point := { x : U64, y : U64 }.{
	flip : Point -> Point
	flip = |p| { x: p.y, y: p.x }

	is_eq : _
	to_hash : _
}

parse : Str -> Try(
	{ dict : Dict(Point, [Mark, Empty]), max_y : U64, max_x : U64 },
	[InvalidChar(U8), InvalidNumCols({ prev : U64, cur : U64, row : U64 })],
)
parse = |str| {
	lines = str
		.split_on("\n")
		.keep_if(|s| s != "")

	(out_dict, out_max_x) = (
		lines
			.rev()
			.fold_with_index(
				Ok((Dict.empty(), 0)),
				|try, row, y| match try {
					Err(_) => try
					Ok((dict, max_x)) => {
						next_max_x : U64
						next_max_x = if max_x == 0 {
							row.count_utf8_bytes()
						} else {
							if max_x != row.count_utf8_bytes() {
								return Err(
									InvalidNumCols({
										prev: max_x,
										cur: row.count_utf8_bytes(),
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
									|try_dict_inner, char, x| match try_dict_inner {
										Err(e) => Err(e)
										Ok(dict_inner) => match char {
											'#' => Ok(Dict.insert(dict_inner, Point.{ x, y }, Mark))
											'.' => Ok(Dict.insert(dict_inner, Point.{ x, y }, Empty))
											_ => Err(InvalidChar(char))
										}
									},
								)
						)?

						Ok((next_dict, next_max_x))
					}
				},
			)
	)?

	Ok({ dict: out_dict, max_y: lines.len(), max_x: out_max_x })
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
					var $possible_points = List.with_capacity((max_x - x) + (max_y - y))

					for next_x in (x + 1)..<max_x {
						if dict.get({ x: next_x, y }) == Ok(Mark) {
							$possible_points = $possible_points.append((Right, { x: next_x, y }))
						}
					}
					# for next_y in (y + 1)..<max_y {
					# 	if dict.get({ x, y: next_y }) == Ok(Mark) {
					# 		$possible_points = $possible_points.append((Up, { x, y: next_y }))
					# 	}
					# }

					$possible_points
				}

				# dbg "${Str.inspect((x, y))} ${Str.inspect(possible_points)}"

				for (dir_from_origin, point) in possible_points {
					points_to_check =
						match dir_from_origin {
							Right => {
								x_dist = point.x - x
								next_y = y + x_dist
								[{ x, y: next_y }, { x: point.x, y: next_y }]
							}
							# Up => {
							# 	y_dist = point.y - y
							# 	next_x = x + y_dist
							# 	[{ x: next_x, y }, { x: next_x, y: point.y }]
							# }
						}
					if points_to_check.all(|p| dict.get(p) == Ok(Mark)) {
						$num_squares = $num_squares + 1
					}
				}
			}
		}
	}

	dbg $num_squares
	Ok($num_squares)
}

part2 : Str -> U32
part2 = |_input| 0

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

# expect part2(full) == 0

main! = |_args| {}
