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

fn void compute_dists(char[100][100]* field, HashMap{int[2], long}* out, int[2] start)
{
	out.set(start, 0);
	Deque{int[2]} queue;
	queue.tinit();
	queue.push(start);

	while (!queue.is_empty())
	{
		int[2] curr = queue.pop_first()!!;
		int row     = curr[0];
		int col     = curr[1];
		if (field.[row][col] == '#') continue;
		int[2][*] neighbors = {
			{ row - 1, col },
			{ row + 1, col },
			{ row, col - 1 },
			{ row, col + 1 },
		};
		foreach (next : neighbors)
		{
			if (out.has_key(next)) continue;
			out.set(next, out.get(curr)!! + 1);
			queue.push(next);
		}
	}
}

fn int[50] cost_key(int[2][] robots)
{
	int[50] key;
	foreach (i, robot : robots)
	{
		key[i * 2] = robot[0];
		key[i * 2 + 1] = robot[1];
	}
	return key;
}

struct Robots
{
	long cost;
	int[2][] robots;
	HashMap{int[2], long}* dists_to_shelter;
}

fn bool Robots.less(&self, Robots other)
{
	long max1, max2;
	for (sz i = 0; i < self.robots.len; i++)
	{
		max1 = max(max1, self.dists_to_shelter.get(self.robots[i])!!);
		max2 = max(max2, other.dists_to_shelter.get(other.robots[i])!!);
	}

	// A much much much much much much much much much much much much much much much much much much much much much much
	// worse hueristic gave me the star. I did realize that I could use the distance to the nearest shelter here but I
	// didn't think of taking the maximum and just summed them up (fully knowing that that isn't really correct so I just
	// increased the weight of the other term until I got the star). I've never actually implemented A* before (only
	// Djikstra) so I've actually learnt something new for once! This one was written after I got the star and felt the
	// right to look at other people's solutions.
	return self.cost + max1 < other.cost + max2;
}

fn long find_min_cost_broadcast(char[100][100]* field, HashMap{int[2], long}* dists_to_shelter, int[2][] robots)
{
	HashMap{int[50], long} costs;
	costs.tinit();
	costs[cost_key(robots)] = 0;

	PriorityQueue{Robots} queue;
	queue.tinit();
	queue.push({ 0, robots, dists_to_shelter });

	while (!queue.is_empty())
	{
		Robots curr     = queue.pop()!!;
		bool did_finish = true;
		foreach (i, robot : curr.robots)
		{
			if (field.[robot[0]][robot[1]] == 'S') continue;
			did_finish = false;
			break;
		}
		if (did_finish) return costs[cost_key(curr.robots)]!!;

		for (int d = 0; d < 4; d++)
		{
			int[2][] moved = alloc::new_array(tmem, int[2], robots.len);
			foreach (i, robot : curr.robots)
			{
				int[2] next;
				switch (d)
				{
					case 0: next = { robot[0] + 1, robot[1] };
					case 1: next = { robot[0] - 1, robot[1] };
					case 2: next = { robot[0], robot[1] + 1 };
					case 3: next = { robot[0], robot[1] - 1 };
				}
				moved[i] = robot;
				if (field.[next[0]][next[1]] != '#') moved[i] = next;
			}
			int[50] moved_key = cost_key(moved);
			long cost         = curr.cost + 1;
			if (costs.has_key(moved_key) && costs[moved_key]!! <= cost) continue;
			costs[moved_key] = cost;
			queue.push({ cost, moved, dists_to_shelter });
		}
	}

	abort("couldn't find the shelters");
}

fn long find_for_region_part2(String region)
{
	char[100][100] field;
	Splitter splitter = region.tokenize("\n");
	for (sz row = 0; !splitter.at_end(); row++)
	{
		String line = splitter.next()!!;
		mem::copy(field[row][..], (char[])line, line.len);
	}

	List{int[2]} robots;
	robots.tinit();

	HashMap{int[2], long} dists_to_shelter;
	dists_to_shelter.tinit();

	for (int row = 0; row < field.len; row++)
	{
		for (int col = 0; col < field.len; col++)
		{
			if (field[row][col] == '@') robots.push({ row, col });
			if (field[row][col] == 'S') compute_dists(&field, &dists_to_shelter, { row, col });
		}
	}

	return find_min_cost_broadcast(&field, &dists_to_shelter, robots.array_view());
}

fn String part2(String input)
{
	Splitter splitter = input.tokenize("\n\n");
	long answer       = 1;
	while (!splitter.at_end())
	{
		String field = splitter.next()!!;
		long length  = find_for_region_part2(field.trim());
		answer *= length;
	}

	return string::tformat("%d", answer);
}
