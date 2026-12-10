module day02;

fn long mod6(char color)
{
	switch (color)
	{
		case 'r': return 0;
		case 'o': return 1;
		case 'y': return 2;
		case 'g': return 3;
		case 'b': return 4;
		case 'v': return 5;
		default:  unreachable("bad color");
	}
}

fn long next_pos(long pos, long mod)
{
	long new_pos = (pos / 6) * 6 + mod;
	if (new_pos <= pos) new_pos += 6;
	return new_pos;
}

fn String part1(String input)
{
	long pos;
	foreach (char c : input) pos = next_pos(pos, mod6(c));
	return string::tformat("%d", pos);
}

fn String part2(String input)
{
	int[6] count;
	foreach (char c : input) count[mod6(c)]++;

	long pos;
	for (int i = 0; i < input.len; i++)
	{
		long best_mod, best_pos;
		for (int mod = 0; mod < 6; mod++)
		{
			if (count[mod] <= 0 || next_pos(pos, mod) <= best_pos) continue;
			best_mod = mod;
			best_pos = next_pos(pos, mod);
		}

		count[best_mod]--;
		pos = best_pos;
	}

	return string::tformat("%d", pos);
}
