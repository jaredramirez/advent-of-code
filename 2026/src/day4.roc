import "./day4/full.txt" as full : Str

Val := [R, O, Y, G, B, V, W].{
	from_char : U8 -> Try(Val, [InvalidColor(U8)])
	from_char = |byte| {
		match byte {
			'r' => Ok(R)
			'o' => Ok(O)
			'y' => Ok(Y)
			'g' => Ok(G)
			'b' => Ok(B)
			'v' => Ok(V)
			'?' => Ok(W)
			_ => Err(InvalidColor(byte))
		}
	}

	is_eq : _
}

parse : Str -> Try(List(List(Val)), [InvalidColor(U8)])
parse = |input|
	input
		.split_on("\n")
		.keep_if(|s| s != "")
		.map_try(
			|line| line
				.to_utf8()
				.map_try(Val.from_char),
		)

part1 : Str -> Try(U64, _)
part1 = |input| {
	instructions = parse(input)?

	var $num_instruction = 0.U64

	for instruction in instructions {
		instruction_len = instruction.len()

		for slot_size in 1..=instruction_len {
			var $slot = instruction.sublist({ start: 0, len: slot_size })
			slot_len = $slot.len()

			chunks = instruction.chunks_of($slot.len()).drop_first(1)

			var $saw_mismatch = False
			for chunk in chunks {
				for i in 0..<slot_len {
					slot_val = $slot.get(i)?
					chunk_val = chunk.get(i) ?? W

					if slot_val == W {
						$slot = $slot.set(i, chunk_val)?
					} else if (chunk_val == W) {
						# do nothing
					} else if slot_val != chunk_val {
						$saw_mismatch = True
						break
					}
				}
			}

			if $saw_mismatch {
				# mismatch
				# continue loop
				if slot_size == instruction_len {
					crash "not solvable"
				}
			} else {
				# fill in wilds
				for j in 0..<slot_len {
					if j != 0 {
						cur_i = slot_len - 1 - j
						prev_i = cur_i + 1

						cur = $slot.get(cur_i)?

						if cur == W {
							prev = $slot.get(prev_i)?
							$slot = $slot.set(cur_i, prev)?
						}
					}
				}

				first = $slot.get(0)?
				if $slot.all(|v| v == first) {
					$num_instruction = $num_instruction + 1
				} else {
					$num_instruction = $num_instruction + $slot.len()
				}

				break
			}
		}
	}

	# dbg ("$num_instruction", $num_instruction)
	Ok($num_instruction)
}

part2 : Str -> Try(U64, _)
part2 = |input| {
	joined_input = input
		.split_on("\n")
		|> Str.join_with("")
	out = part1(joined_input)
	# dbg ("out", out)
	out
}

expect parse(
	\\v??
	\\v?v?b???
) == Ok([
	[V, W, W],
	[V, W, V, W, B, W, W, W],
])

expect part1(
	\\rgbrgbrgbr
) == Ok(3)
expect part1(
	\\?rv
) == Ok(2)
expect part1(
	\\o??v???y
) == Ok(5)
expect part1(
	\\??bg?v??
) == Ok(4)
expect part1(
	\\??b?????
) == Ok(1)
expect part1(
	\\o?g?b?
) == Ok(3)
expect part1(full) == Ok(7968)

expect part2(
	\\rro??
	\\?g
	\\?g???
	\\??r?????
	\\??g?
	\\??
	\\yy?v?o
	\\???v
	\\b?g??
	\\?y??v?or
	\\????r?o
	\\??
	\\?????
	\\?r??v?r
) == Ok(16)
expect part2(full) == Ok(1978)

main! = |_args| {}
