module day08;
import std;

fn String part1(String input)
{
	Splitter splitter = input.tokenize("\n");
	String seed       = splitter.next()!!.strip_prefix("Seed: ");
	int start         = splitter.next()!!.strip_prefix("Password start: ").to_int()!!;
	int len           = splitter.next()!!.strip_prefix("Password length: ").to_int()!!;

	DString str;
	str.tinit();
	str.append_string(seed);

	DString piece;
	piece.tinit();

	int step = 1;
	while (str.len() < (long)(start + len))
	{
		piece.clear();
		piece.append_string(str.str_view()[step - 1:step]);
		piece.reverse();
		str.append_string(piece.str_view());
		step++;
	}

	return str.str_view()[start - 1:len];
}

fn void find_step(long num, long* step, long* total)
{
	for (; *total < num; (*step)++) *total += *step + 1;
	*total -= *step;
}

fn char sample(String str, long offset)
{
	if (offset < str.len) return str[offset];

	long shift = offset + 1 - str.len;
	long step, prev;
	find_step(shift, &step, &prev);
	long index = shift - prev;
	return sample(str, step - 1 + step - index);
}

fn String part2(String input)
{
	Splitter splitter = input.tokenize("\n");
	String seed       = splitter.next()!!.strip_prefix("Seed: ");
	long start        = splitter.next()!!.strip_prefix("Password start: ").to_int()!! + (long)1e14;
	long len          = splitter.next()!!.strip_prefix("Password length: ").to_int()!!;

	DString answer;
	answer.tinit();

	for (int i = 0; i < len; i++) answer.append_char(sample(seed, start - 1 + i));

	return answer.str_view();
}
