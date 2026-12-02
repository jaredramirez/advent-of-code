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

	to_str : Color -> Str
	to_str = |byte| {
		match byte {
			Red => "r"
			Orange => "o"
			Yellow => "y"
			Green => "g"
			Blue => "b"
			Violet => "v"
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

	prev : Color -> Color
	prev = |c| match c {
		Red => Violet
		Orange => Red
		Yellow => Orange
		Green => Yellow
		Blue => Green
		Violet => Blue
	}

	furthest : Color -> List(Color)
	furthest = |c| match c {
		Red => furthest_map.red
		Orange => furthest_map.orange
		Yellow => furthest_map.yellow
		Blue => furthest_map.blue
		Green => furthest_map.green
		Violet => furthest_map.violet

	}

	furthest_map : { red : List(Color), orange : List(Color), yellow : List(Color), green : List(Color), blue : List(Color), violet : List(Color) }
	furthest_map = {
		red: build_furthest(Red),
		orange: build_furthest(Orange),
		yellow: build_furthest(Yellow),
		green: build_furthest(Green),
		blue: build_furthest(Blue),
		violet: build_furthest(Violet),
	}

	build_furthest : Color -> List(Color)
	build_furthest = |initial_color| {
		var $out = List.with_capacity(6).append(initial_color)
		var $cur_color = initial_color.prev()
		while (initial_color != $cur_color) {
			$out = $out.append($cur_color)
			$cur_color = $cur_color.prev()
		}
		$out
	}

	expect furthest_map.red == [Red, Violet, Blue, Green, Yellow, Orange]
	expect furthest_map.green == [Green, Yellow, Orange, Red, Violet, Blue]

	iter_endless : Iter(Color)
	iter_endless = Iter.custom(Red, Err(Unknown), |c| Ok((c, Color.next(c))))

	is_eq : _
	to_hash : _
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

part2 : Str -> Try(U64, [NextColorNotFound])
part2 = |prog_str| {
	prog = parse(prog_str)

	var $freq_dict : Dict(Color, U32)
	var $freq_dict = List.fold(
		prog,
		Dict.empty(),
		|acc, cur| {
			Dict.update(acc, cur, |res_existing| Ok(res_existing.ok_or(0) + 1))
		},
	)

	var $cur_color = Color.Red
	var $opt_prog = Str.with_capacity(prog_str.count_utf8_bytes())
	var $num_assigned = 0.U64
	while (True) {
		furtherst_colors = $cur_color.furthest()
		for furtherst_color in furtherst_colors {
			remaining_slots = $freq_dict.get(furtherst_color) ?? 0
			if remaining_slots > 0 {
				$opt_prog = $opt_prog.concat(furtherst_color.to_str())
				$cur_color = furtherst_color
				$num_assigned = $num_assigned + 1
				$freq_dict = $freq_dict.insert(furtherst_color, remaining_slots - 1)
				break
			}
		}
		if ($num_assigned == prog.len()) break
	}

	dist = part1($opt_prog)?

	Ok(dist)
}

expect part1("obbvb") == Ok(16)
expect part1("roygbv") == Ok(11)
expect part1("vbgyor") == Ok(30)
expect part1("vvvvvv") == Ok(35)
expect part1(full) == Ok(3958)

expect part2("vrvbvg") == Ok(33)
expect part2("groovyyoyo") == Ok(55)
expect part2("roygbvroygbvroygbv") == Ok(103)
expect part2(full) == Ok(6511)

main! = |_args| {}
