Instruction := [Push(U32), Mul(U32), Div(U32), Replace(U32, U32), Oct, Bksp].{
	from_str : Str -> Try(Instruction, [InvalidInstruction])
	from_str = |str| {
		out = match str.to_utf8() {
			['o', 'c', 't'] => Ok(Oct)
			['b', 'k', 's', 'p'] => Ok(Bksp)
			['*', .. as rest] => {
				rest_str = Str.from_utf8_lossy(rest)
				num = U32.from_str(rest_str) ?? return Err(InvalidInstruction)
				Ok(Mul(num))
			}
			['/', .. as rest] => {
				rest_str = Str.from_utf8_lossy(rest)
				num = U32.from_str(rest_str) ?? return Err(InvalidInstruction)
				Ok(Div(num))
			}
			rest => {
				rest_str = Str.from_utf8_lossy(rest)
				match Str.split_on(rest_str, "->") {
					[num_str] => {
						num = U32.from_str(num_str) ?? return Err(InvalidInstruction)
						Ok(Push(num))
					}
					[num_str_1, num_str_2] => {
						num_1 = U32.from_str(num_str_1) ?? return Err(InvalidInstruction)
						num_2 = U32.from_str(num_str_2) ?? return Err(InvalidInstruction)
						Ok(Replace(num_1, num_2))
					}
					_ => Err(InvalidInstruction)
				}
			}
		}
		out
	}

	expect from_str("oct") == Ok(Oct)
	expect from_str("bksp") == Ok(Bksp)
	expect from_str("*10") == Ok(Mul(10))
	expect from_str("/10") == Ok(Div(10))
	expect from_str("10") == Ok(Push(10))
	expect from_str("10->11") == Ok(Replace(10, 11))

	process : U32, Instruction -> Try(U32, _)
	process = |a, i| match i {
		Bksp => {
			if (a == 0) return Ok(0)
			Ok(a // 10)
		}
		Oct => Ok(u32_to_oct(a))
		Mul(b) => Ok(a * b)
		Div(b) => Ok(a // b)
		Push(b) => Ok(append_digits(a, b))
		Replace(b, c) => Ok(replace_digits(a, b, c))
	}

	expect process(1, Mul(10)) == Ok(10)
	expect process(10, Div(2)) == Ok(5)
	expect process(9, Div(2)) == Ok(4)
	expect process(90, Bksp) == Ok(9)

	u32_to_oct : U32 -> U32
	u32_to_oct = |val| {
		if (val == 0) return 0

		var $digits = List.with_capacity(16)
		var $cur_val = val
		while ($cur_val > 0) {
			rem = $cur_val.rem_by(8)
			$cur_val = $cur_val.div_trunc_by(8)
			$digits = $digits.append(rem)
		}

		var $round = $digits.len().to_u32_wrap() - 1
		var $out = 0
		for d in $digits.rev() {
			$out = $out + (d * (10.U32).pow($round))
			if $round > 0 {
				$round = $round - 1
			}
		}

		$out
	}

	expect u32_to_oct(7562) == 16612
	expect u32_to_oct(35631) == 105457

	append_digits : U32, U32 -> U32
	append_digits = |a, b| {
		a_str = U32.to_str(a)
		b_str = U32.to_str(b)
		c_str = a_str.concat(b_str)
		U32.from_str(c_str) ?? 0
	}

	expect append_digits(1, 1) == 11
	expect append_digits(0, 1) == 1

	replace_digits : U32, U32, U32 -> U32
	replace_digits = |initial_v, a, b| {
		if initial_v == 0 {
			if (a == 0) return b
			return initial_v
		}

		var $cur_v = initial_v
		var $digits = List.with_capacity(16)

		while ($cur_v > 0) {
			cur_digit = $cur_v % 10
			$cur_v = $cur_v // 10
			$digits = $digits.append(
				if cur_digit == a {
					b
				} else {
					cur_digit
				},
			)
		}

		var $round = $digits.len().to_u32_wrap() - 1
		var $out = 0
		for d in $digits.rev() {
			$out = $out + (d * (10.U32).pow($round))
			if $round > 0 {
				$round = $round - 1
			}
		}

		$out
	}

	expect replace_digits(123, 2, 5) == 153
	expect replace_digits(12312, 2, 7) == 17317

	trunc_digits : U32, U32 -> U32
	trunc_digits = |v, max_digits| {
		digits = count_digits(v)
		if digits > max_digits {
			num_to_trim = digits - max_digits
			divisor = (10.U32).pow(num_to_trim)
			v // divisor
		} else {
			v
		}
	}

	expect trunc_digits(123456, 3) == 123
	expect trunc_digits(1, 3) == 1

	count_digits : U32 -> U32
	count_digits = |initial_v| {
		if (initial_v == 0) return 1

		var $cur_v = initial_v
		var $num_digits = 0
		while ($cur_v > 0) {
			$num_digits = $num_digits + 1
			$cur_v = $cur_v // 10
		}
		$num_digits
	}

	expect count_digits(1) == 1
	expect count_digits(123) == 3

	is_eq : _

}

parse : Str -> Try(List(Instruction), [InvalidInstruction])
parse = |input|
	input
		.replace_each("[", "")
		.replace_each("]", "")
		.split_on(" ")
		.keep_if(|s| s != "")
		.map_try(Instruction.from_str)

part1 : Str -> Try(U32, _)
part1 = |input| {
	instructions = parse(input)?

	var $output = Dict.with_capacity(128)
	for a in instructions {
		for b in instructions {
			for c in instructions {
				out =
					0
						|> Instruction.process(a)?
						|> Instruction.process(b)?
						|> Instruction.process(c)?
				$output = Dict.insert($output, out, {})
			}
		}
	}

	sum = $output.keys().sum()
	Ok(sum)
}

part2 : Str -> Try(U32, _)
part2 = |input| {
	instructions = parse(input)?
	depth = 5000

	process = |initial_dict, cur_val, cur_depth| {
		if Dict.get(initial_dict, cur_val).is_ok() {
			return initial_dict
		}

		var $dict = initial_dict
		$dict = Dict.insert($dict, cur_val, {})

		for i in instructions {
			next_val = {
				v = Instruction.process(cur_val, i) ?? crash "process err"
				if (Instruction.count_digits(v) > 4)
					cur_val
				else
					v
			}

			if cur_depth < depth {
				$dict = process($dict, next_val, cur_depth + 1)
			}
		}

		$dict
	}

	out = process(Dict.with_capacity(instructions.len() * depth), 0, 0)
	sum = out.keys().sum()

	Ok(sum)
}

expect part1(
	\\[9] [*9] [/2] [1->9] [oct] [bksp]
) == Ok(4268)
expect part1(
	\\[oct] [7] [0->5] [*7] [/3] [1->9] [*6] [bksp] [1]
) == Ok(14845)

expect part2(
	\\[9] [*9] [/2] [1->9] [oct] [bksp]
) == Ok(35332647)
expect part2(
	\\[oct] [7] [0->5] [*7] [/3] [1->9] [*6] [bksp] [1]
) == Ok(14845)

main! = |_args| {}
