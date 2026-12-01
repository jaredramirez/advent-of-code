app [main!] {
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pf.OsStr
import pf.Stderr
import pf.Stdout

import "part1_sample.txt" as part1_sample : Str
import "part1_full.txt" as part1_full : Str

import "part2_sample.txt" as part2_sample : Str
import "part2_full.txt" as part2_full : Str

main! : List(OsStr) => Try({}, _)
main! = |args|
	match args.map(OsStr.display) {
		["part1", "sample"] => {
			out = part1(part1_sample)
			Stdout.line!(out)?
			Ok({})
		}
		["part1", "full"] => {
			out = part1(part1_full)
			Stdout.line!(out)?
			Ok({})
		}
		["part2", "sample"] => {
			out = part1(part2_sample)
			Stdout.line!(out)?
			Ok({})
		}
		["part2", "full"] => {
			out = part1(part2_full)
			Stdout.line!(out)?
			Ok({})
		}
		_ => {
			Stderr.line!("Usage: main.roc <1|2>")?
			Err(Exit(1))
		}
	}

part1 : Str -> Str
part1 = |input| Str.inspect(Str.count_utf8_bytes(input))

part2 : Str -> Str
part2 = |input| Str.inspect(Str.count_utf8_bytes(input))
