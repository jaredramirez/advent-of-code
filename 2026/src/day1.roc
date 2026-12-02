import "./day1/sample.txt" as sample : Str
import "./day1/full.txt" as full : Str

parse : Str -> Try(List((U32, U32)), [BadNumStr])
parse = |input|
	input
		.split_on("\n")
		.drop_last(1)
		.map_try(U32.from_str)
		.map_ok(
			|list| list
				.fold(
					Dict.empty(),
					|acc, cur| Dict.update(
						acc,
						cur,
						|res_existing| Ok(
							match (res_existing) {
								Ok(v) => v + 1
								Err(_) => 1
							},
						),
					),
				)
				.to_list(),
		)

part1 : Str -> Try(U32, [BadNumStr])
part1 = |input| {
	result = parse(input)?
		.sort_by_reversed(|t| t.1)
		.take_first(3)
		.map(|t| t.0)
		.fold(1, |acc, cur| acc * cur)
	Ok(result)
}

part2 : Str -> Try(U32, [BadNumStr])
part2 = |input| {
	result = parse(input)?
		.sort_by(|t| t.1)
		.take_first(3)
		.map(|t| t.0)
		.fold(1, |acc, cur| acc * cur)
	Ok(result)
}

expect part1(sample) == Ok(186276)
expect part1(full) == Ok(99912526)
expect part2(sample) == Ok(193050)
expect part2(full) == Ok(544753692)

main! = |_args| {}
