module day12;
import std;

struct Room
{
	char name;
	char[20][20] recursive;
	char[20][20] mundane;
}

fn Room parse_room(String str, int* size)
{
	Splitter splitter       = str.tokenize("\n\n");
	Room room               = { .name = splitter.next()!!.strip_prefix("Room \"")[0] };
	Splitter field_splitter = splitter.next()!!.tokenize("\n");
	int i;
	for (; !field_splitter.at_end(); i++)
	{
		String line = field_splitter.next()!!;
		mem::copy(&room.recursive[i], line, line.len);
	}

	*size = i;
	field_splitter = splitter.next()!!.tokenize("\n");
	for (i = 0; !field_splitter.at_end(); i++)
	{
		String line = field_splitter.next()!!;
		mem::copy(&room.mundane[i], line, line.len);
	}

	return room;
}

struct SingleCost
{
	long up;
	long down;
	long left;
	long right;
}

struct RoomCost
{
	SingleCost from_up;
	SingleCost from_down;
	SingleCost from_left;
	SingleCost from_right;
}

fn long[20][20] bfs_mundane(char[20][20]* field, int[2] start, int size) => @pool()
{
	long[20][20] result;
	for (int i = 0; i < size; i++)
	{
		for (int j = 0; j < size; j++) result[i][j] = long::max;
	}

	Deque{int[2]} queue;
	queue.tinit();

	result[start[0]][start[1]] = 0;
	queue.push(start);

	while (!queue.is_empty())
	{
		int[2] curr = queue.pop_first()!!;
		int[2][4] neighbors = {
			{ curr[0] - 1, curr[1] },
			{ curr[0] + 1, curr[1] },
			{ curr[0], curr[1] - 1 },
			{ curr[0], curr[1] + 1 },
		};

		foreach (next : neighbors)
		{
			if (next[0] < 0 || next[0] >= size || next[1] < 0 || next[1] >= size) continue;
			if (field.[next[0]][next[1]] != '.' || result[next[0]][next[1]] != long::max) continue;
			result[next[0]][next[1]] = result[curr[0]][curr[1]] + 1;
			queue.push(next);
		}
	}

	return result;
}

enum Direction
{
	UP,
	DOWN,
	LEFT,
	RIGHT,
}

struct QueueItem
{
	long cost;
	int[2] coord;
	Direction from;
}

fn bool QueueItem.less(&self, QueueItem other) => self.cost < other.cost;

fn long[4][20][20] djikstra_recursive(
	HashMap{char[2], RoomCost}* costs,
	Room[256]* rooms,
	int size,
	char depth,
	char[20][20]* field,
	int[2] start,
	Direction from,
) => @pool()
{
	long[4][20][20] result;
	for (int i = 0; i < size; i++)
	{
		for (int j = 0; j < size; j++)
		{
			for (int k = 0; k < 4; k++) result[i][j][k] = long::max;
		}
	}

	PriorityQueue{QueueItem} queue;
	queue.tinit();

	HashSet{int[3]} visited;
	visited.tinit();

	result[start[0]][start[1]][from.ordinal] = 0;
	queue.push({ 0, start, from });

	while (!queue.is_empty())
	{
		QueueItem curr_item = queue.pop()!!;
		int[2] curr         = curr_item.coord;

		int[3] visited_key = { curr[0], curr[1], curr_item.from.ordinal };
		if (visited.contains(visited_key)) continue;
		visited.add(visited_key);

		RoomCost rc = find_cost(costs, rooms, size, field.[curr[0]][curr[1]], depth - 1);
		SingleCost cost;
		switch (curr_item.from)
		{
			case UP:    cost = rc.from_up;
			case DOWN:  cost = rc.from_down;
			case LEFT:  cost = rc.from_left;
			case RIGHT: cost = rc.from_right;
		}

		int[2][4] neighbors = {
			{ curr[0] - 1, curr[1] },
			{ curr[0] + 1, curr[1] },
			{ curr[0], curr[1] - 1 },
			{ curr[0], curr[1] + 1 },
		};
		foreach (i, next : neighbors)
		{
			if (next[0] < 0 || next[0] >= size || next[1] < 0 || next[1] >= size) continue;

			long c;
			Direction f;
			switch (i)
			{
				case 0:
					c = cost.up;
					f = DOWN;
				case 1:
					c = cost.down;
					f = UP;
				case 2:
					c = cost.left;
					f = RIGHT;
				case 3:
					c = cost.right;
					f = LEFT;
				default: unreachable();
			}
			if (c == long::max) continue;

			c += curr_item.cost + 1;
			if (result[next[0]][next[1]][f.ordinal] > c)
			{
				result[next[0]][next[1]][f.ordinal] = c;
			}

			queue.push({ c, next, f });
		}
	}

	return result;
}

fn long resolve_cost(RoomCost rc, Direction from, Direction to)
{
	if (from == to) abort("huh");
	SingleCost c;
	switch (from)
	{
		case UP:    c = rc.from_up;
		case DOWN:  c = rc.from_down;
		case LEFT:  c = rc.from_left;
		case RIGHT: c = rc.from_right;
	}

	switch (to)
	{
		case UP:    return c.up;
		case DOWN:  return c.down;
		case LEFT:  return c.left;
		case RIGHT: return c.right;
	}
}

fn long min_cost(
	Direction to,
	long[4][20][20]* c,
	HashMap{char[2], RoomCost}* costs,
	Room[256]* rooms,
	int size,
	char name,
	char depth,
)
{
	int[2] coord;
	switch (to)
	{
		case UP:    coord = { 0, size / 2 };
		case DOWN:  coord = { size - 1, size / 2 };
		case LEFT:  coord = { size / 2, 0 };
		case RIGHT: coord = { size / 2, size - 1 };
	}

	long answer = long::max;
	for (int i = 0; i < 4; i++)
	{
		Direction from = Direction::from_ordinal(i);
		if (from == to) continue;
		long cost = c.[coord[0]][coord[1]][i];
		if (cost == long::max) continue;
		RoomCost additional = find_cost(costs, rooms, size, rooms.[name].recursive[coord[0]][coord[1]], depth - 1);
		long add            = resolve_cost(additional, from, to);
		if (add == long::max) continue;
		answer = math::min(answer, cost + add);
	}

	return answer;
}

fn RoomCost find_cost(HashMap{char[2], RoomCost}* costs, Room[256]* rooms, int size, char name, char depth)
{
	RoomCost? found = costs.[{ name, depth }];
	if (try found) return found;

	RoomCost cost;
	int m = size / 2;
	int l = size - 1;

	if (depth == 0)
	{
		long[20][20] c;
		c = bfs_mundane(&rooms.[name].mundane, { 0, m }, size);
		cost.from_up = { .up = long::max, .down = c[l][m], .left = c[m][0], .right = c[m][l] };
		c = bfs_mundane(&rooms.[name].mundane, { l, m }, size);
		cost.from_down = { .up = c[0][m], .down = long::max, .left = c[m][0], .right = c[m][l] };
		c = bfs_mundane(&rooms.[name].mundane, { m, 0 }, size);
		cost.from_left = { .up = c[0][m], .down = c[l][m], .left = long::max, .right = c[m][l] };
		c = bfs_mundane(&rooms.[name].mundane, { m, l }, size);
		cost.from_right = { .up = c[0][m], .down = c[l][m], .left = c[m][0], .right = long::max };
	}
	else
	{
		long[4][20][20] c;

		c = djikstra_recursive(costs, rooms, size, depth, &rooms.[name].recursive, { 0, m }, UP);
		cost.from_up = {
			.up = long::max,
			.down = min_cost(DOWN, &c, costs, rooms, size, name, depth),
			.left = min_cost(LEFT, &c, costs, rooms, size, name, depth),
			.right = min_cost(RIGHT, &c, costs, rooms, size, name, depth),
		};

		c = djikstra_recursive(costs, rooms, size, depth, &rooms.[name].recursive, { l, m }, DOWN);
		cost.from_down = {
			.up = min_cost(UP, &c, costs, rooms, size, name, depth),
			.down = long::max,
			.left = min_cost(LEFT, &c, costs, rooms, size, name, depth),
			.right = min_cost(RIGHT, &c, costs, rooms, size, name, depth),
		};

		c = djikstra_recursive(costs, rooms, size, depth, &rooms.[name].recursive, { m, 0 }, LEFT);
		cost.from_left = {
			.up = min_cost(UP, &c, costs, rooms, size, name, depth),
			.down = min_cost(DOWN, &c, costs, rooms, size, name, depth),
			.left = long::max,
			.right = min_cost(RIGHT, &c, costs, rooms, size, name, depth),
		};

		c = djikstra_recursive(costs, rooms, size, depth, &rooms.[name].recursive, { m, l }, RIGHT);
		cost.from_right = {
			.up = min_cost(UP, &c, costs, rooms, size, name, depth),
			.down = min_cost(DOWN, &c, costs, rooms, size, name, depth),
			.left = min_cost(LEFT, &c, costs, rooms, size, name, depth),
			.right = long::max,
		};
	}


	costs.[{ name, depth }] = cost;
	return cost;
}

fn String part1(String input)
{
	Splitter rooms_split = input.tokenize("\n\n\n");
	Room[256]* rooms     = alloc::new(tmem, Room[256]);
	int size;
	while (!rooms_split.at_end())
	{
		String room_str = rooms_split.next()!!;
		Room room       = parse_room(room_str, &size);
		rooms.[room.name] = room;
	}

	HashMap{char[2], RoomCost} costs;
	costs.tinit();

	// Ahh yes classic advent of code moment. The input is generally unsolvable
	// but there's some obscure property of it that makes it solvable.
	// UPD: Holy shit 300+ lines... This was very tyring!

	RoomCost answer = find_cost(&costs, rooms, size, 'T', 9);
	return string::tformat("%d", answer.from_left.right);
}

fn String part2(String input) => "";
