module day01;
import std;

alias IntPair = Pair{int, int};

fn int compare_asc(IntPair p1, IntPair p2) => p1.second - p2.second;

fn int compare_desc(IntPair p1, IntPair p2) => p2.second - p1.second;

macro String solve(String input, compare)
{
	HashMap{int, int} counts;
	counts.tinit();

	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String id_str = splitter.next()!!;
		int id        = id_str.to_int()!!;
		(*(&counts[id]))++;
	}

	List{IntPair} entries;
	entries.tinit();
	counts.@each(; key, value)
	{
		entries.push({ key, value });
	};

	sort::quicksort(entries.array_view(), compare);

	long answer = 1;
	for (int i = 0; i < 3; i++) answer *= entries[i].first;

	return string::tformat("%d", answer);
}

fn String part1(String input) => solve(input, &compare_desc);

fn String part2(String input) => solve(input, &compare_asc);
