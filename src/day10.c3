module day10;
import std;

fn long find_cost_to_closest_shelter(char[100][100]* field, int[2] start)
{
	int[100][100] cost;
	Deque{int[2]} queue;
	queue.tinit();
	queue.push(start);

	while (!queue.is_empty())
	{
		int[2] curr = queue.pop_first()!!;
		int row     = curr[0];
		int col     = curr[1];
		if (field.[row][col] == '#') continue;
		if (field.[row][col] == 'S') return cost[row][col];
		int[2][*] neighbors = {
			{ row - 1, col },
			{ row + 1, col },
			{ row, col - 1 },
			{ row, col + 1 },
		};
		foreach (next : neighbors)
		{
			if (next == start || cost.[next[0]][next[1]] != 0) continue;
			cost[next[0]][next[1]] = cost[row][col] + 1;
			queue.push(next);
		}
	}

	abort("couldn't find a shelter");
}

fn long find_for_region_part1(String region)
{
	char[100][100] field;
	Splitter splitter = region.tokenize("\n");
	for (sz row = 0; !splitter.at_end(); row++)
	{
		String line = splitter.next()!!;
		mem::copy(field[row][..], (char[])line, line.len);
	}

	long answer;
	for (int row = 0; row < field.len; row++)
	{
		for (int col = 0; col < field.len; col++)
		{
			if (field[row][col] != '@') continue;
			answer += find_cost_to_closest_shelter(&field, { row, col });
		}
	}

	return answer;
}

fn String part1(String input)
{
	Splitter splitter = input.tokenize("\n\n");
	long answer       = 1;
	while (!splitter.at_end())
	{
		String field = splitter.next()!!;
		answer *= find_for_region_part1(field.trim());
	}

	return string::tformat("%d", answer);
}

fn long find_for_region_part2(String region)
{
	return 0;
}

fn String part2(String input)
{
	Splitter splitter = input.tokenize("\n\n");
	long answer       = 1;
	while (!splitter.at_end())
	{
		String field = splitter.next()!!;
		answer *= find_for_region_part2(field.trim());
	}

	return string::tformat("%d", answer);
}
