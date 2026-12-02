import "./day2/full.txt" as full : Str

Color := [Red, Orange, Yellow, Green, Blue, Violet].{
	from_char : U8 -> Try(Color, [InvalidColor(U8)])
	from_char = |byte| {
		match byte {
			'r' => Ok(Red)
			'o' => Ok(Orange)
			'y' => Ok(Yellow)
			'g' => Ok(Green)
			'b' => Ok(Blue)
			'v' => Ok(Violet)
			_ => Err(InvalidColor(byte))
		}
	}

	next : Color -> Color
	next = |c| match c {
		Red => Orange
		Orange => Yellow
		Yellow => Green
		Green => Blue
		Blue => Violet
		Violet => Red
	}

	iter_endless : Iter(Color)
	iter_endless = Iter.custom(Red, Err(Unknown), |c| Ok((c, Color.next(c))))

	is_eq : _
}

parse : Str -> List(Color)
parse = |input|
	input
		.to_utf8()
		.keep_oks(Color.from_char)

step_until : Iter(Color), Color -> Try({ dist : U64, iter : Iter(Color) }, [NextColorNotFound])
step_until = |initial_iter, target_color| {
	var $iter = initial_iter
	var $dist = 0

	while (True) {
		match $iter.next() {
			One({ item: next_color, rest }) => {
				$iter = rest
				$dist = $dist + 1
				if (next_color == target_color) return Ok({ dist: $dist, iter: $iter })
			}
			Skip({ rest }) => {
				$iter = rest
			}
			Done => return Err(NextColorNotFound)
		}
	}
}

part1 : Str -> Try(U64, [NextColorNotFound])
part1 = |prog_str| {
	prog = parse(prog_str)

	var $iter = Color.iter_endless.drop_first(1)
	var $dist = 0

	for next_color in prog {
		out = step_until($iter, next_color)?
		$dist = $dist + out.dist
		$iter = out.iter
	}

	Ok($dist)
}

part2 : Str -> Try(U32, [InvalidColor(U8)])
part2 = |input| {
	_ = parse(input)
	Ok(1)
}

expect part1("obbvb") == Ok(16)
expect part1("roygbv") == Ok(11)
expect part1("vbgyor") == Ok(30)
expect part1("vvvvvv") == Ok(35)
expect part1(full) == Ok(3958)

# expect part2(full) == Ok(544753692)

main! = |_args| {}
