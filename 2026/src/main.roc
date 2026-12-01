app [main!] {
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.OsStr
import pf.Stderr
import pf.Stdout

import Day1

main! : List(OsStr) => Try({}, _)
main! = |args| {
	(day, part, input) = parse_args(args)?
	out = match (day) {
		1 => Day1.run(part, input) |> Str.inspect
		_ => return Err(InvalidDay)
	}
	Stdout.line!(out)?
	Ok({})
}

parse_args : List(OsStr) -> Try((U8, [Part1, Part2], [Sample, Full]), _)
parse_args = |args| {
	match args.map(OsStr.display) {
		[day, part, input] => {
			if (!day.starts_with("day")) return Err(InvalidDay)
			parsed_day = (day.drop_prefix("day") |> U8.from_str)?
			parsed_part = match part {
				"part1" => Part1
				"part2" => Part2
				_ => return Err(InvalidPart)
			}
			parsed_input = match input {
				"sample" => Sample
				"full" => Full
				_ => return Err(InvalidInput)
			}
			Ok((parsed_day, parsed_part, parsed_input))
		}
		_ => {
			Err(NotEnoughParts)
		}
	}
}
