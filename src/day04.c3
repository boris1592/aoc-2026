module day04;

fn int find_min_cost(String target)
{
	char[32 * 1024] instructions;
	assert(instructions.len >= target.len);

	for (int length = 1; length < target.len; length++)
	{
		foreach (i, c : target[:length]) instructions[i] = c;

		bool ok = true;
		foreach (i, c : target)
		{
			if (instructions[i % length] == '?') instructions[i % length] = c;
			if (c == '?' || c == instructions[i % length]) continue;
			ok = false;
			break;
		}

		if (ok) return length;
	}

	return target.len;
}

fn String part1(String input)
{
	long total;
	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String line = splitter.next()!!;
		total += find_min_cost(line);
	}

	return string::tformat("%d", total);
}

fn String part2(String input)
{
	DString str;
	str.tinit();

	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end()) str.append_string(splitter.next()!!);

	return string::tformat("%d", find_min_cost(str.str_view()));
}
