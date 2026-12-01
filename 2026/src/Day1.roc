import pf.OsStr
import pf.Stderr
import pf.Stdout

import "./Day1/sample.txt" as sample : Str
import "./Day1/full.txt" as full : Str

Day1 := {}.{
	run : [Part1, Part2], [Sample, Full] -> Try(U32, [BadNumStr])
	run = |part, input| {
		input_str = match input {
			Sample => sample
			Full => full
		}
		match part {
			Part1 => part1(input_str)
			Part2 => part2(input_str)
		}
	}
}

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
