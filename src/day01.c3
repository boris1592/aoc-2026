module day01;
import std;

alias IntPair = Pair{int, int};

fn int compare_asc(IntPair p1, IntPair p2) => p1.second - p2.second;

fn int compare_desc(IntPair p1, IntPair p2) => p2.second - p1.second;

macro any solve(String input, compare)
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

	int answer = 1;
	for (int i = 0; i < 3; i++) answer *= entries[i].first;

	return alloc::clone(tmem, answer);
}

fn any part1(String input) => solve(input, &compare_desc);

fn any part2(String input) => solve(input, &compare_asc);
