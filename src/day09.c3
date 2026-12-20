module day09;

macro char choose(bool up, bool down, bool left, bool right)
{
	switch
	{
		case up && down && !left && !right: return '|';
		case !up && !down && left && right: return '-';
		case up && !down && left && !right: return 'J';
		case up && !down && !left && right: return 'L';
		case !up && down && left && !right: return '7';
		case !up && down && !left && right: return 'F';
		default:                            return 0;
	}
}

macro cost(char cell)
{
	switch (cell)
	{
		case '|': return 2;
		case '-': return 3;
		case 'F': return 5;
		case '7': return 7;
		case 'L': return 11;
		case 'J': return 13;
		default:  return 0;
	}
}

fn char possible_cell_part1(char[200][200]* field, int[2] coord, int size)
{
	int row = coord[0];
	int col = coord[1];

	bool up    = row - 1 >= 0 && "|F7".contains_char(field.[row - 1][col]);
	bool down  = row + 1 < size && "|LJ".contains_char(field.[row + 1][col]);
	bool left  = col - 1 >= 0 && "-FL".contains_char(field.[row][col - 1]);
	bool right = col + 1 < size && "-7J".contains_char(field.[row][col + 1]);

	char res = choose(up, down, left, right);
	if (res) return res;

	up = row - 1 >= 0 && "|F7.".contains_char(field.[row - 1][col]);
	down = row + 1 < size && "|LJ.".contains_char(field.[row + 1][col]);
	left = col - 1 >= 0 && "-FL.".contains_char(field.[row][col - 1]);
	right = col + 1 < size && "-7J.".contains_char(field.[row][col + 1]);

	return choose(up, down, left, right);
}

fn char[200][200] parse(String input, int* size)
{
	char[200][200] field;
	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String line = splitter.next()!!;
		foreach (i, c : line) field[*size][i] = c;
		(*size)++;
	}

	return field;
}

fn String part1(String input)
{
	int size;
	char[200][200] field = parse(input, &size);

	bool running = true;
	while (running)
	{
		running = false;
		for (int row = 0; row < size; row++)
		{
			for (int col = 0; col < size; col++)
			{
				if (field[row][col] != '.') continue;

				int[2] coord = { row, col };
				char cell    = possible_cell_part1(&field, coord, size);
				if (!cell) continue;
				field[row][col] = cell;
				running = true;
			}
		}
	}

	long answer;
	for (long row = 0; row < size; row++)
	{
		for (long col = 0; col < size; col++)
		{
			char cell = field[row][col];
			answer += (1 + row + col * 1000) * cost(cell);
		}
	}

	return string::tformat("%d", answer);
}

struct Dsu
{
	int[2][200][200] parent;
}

fn void Dsu.init(&self)
{
	for (int row = 0; row < self.parent.len; row++)
	{
		for (int col = 0; col < self.parent[row].len; col++) self.parent[row][col] = { -1, -1 };
	}
}

fn int[2] Dsu.get_parent(&self, int[2] p)
{
	int[2] parent = self.parent[p[0]][p[1]];
	if (parent == { -1, -1 }) return p;
	parent = self.get_parent(parent);
	self.parent[p[0]][p[1]] = parent;
	return parent;
}

fn bool Dsu.is_connected(&self, int[2] p1, int[2] p2)
{
	int[2] parent1 = self.get_parent(p1);
	int[2] parent2 = self.get_parent(p2);
	return parent1 == parent2;
}

fn void Dsu.connect(&self, int[2] p1, int[2] p2)
{
	int[2] parent1 = self.get_parent(p1);
	int[2] parent2 = self.get_parent(p2);
	if (parent1 == parent2) return;
	self.parent[parent1[0]][parent1[1]] = parent2;
}

fn bool is_connected(char first, char second, int[2] offset)
{
	String possible1;
	String possible2;
	switch (offset)
	{
		case { 1, 0 }:
			possible1 = "|7F.";
			possible2 = "|JL.";
		case { -1, 0 }:
			possible1 = "|JL.";
			possible2 = "|7F.";
		case { 0, 1 }:
			possible1 = "-FL.";
			possible2 = "-7J.";
		case { 0, -1 }:
			possible1 = "-7J.";
			possible2 = "-FL.";
		default: abort("invalid offset");
	}
	return possible1.contains_char(first) && possible2.contains_char(second) && (first != '.' || second != '.');
}

fn char possible_cell_part2(char[200][200]* field, Dsu* dsu, int[2] coord, int size)
{
	char res = possible_cell_part1(field, coord, size);
	if (res) return res;

	int row = coord[0];
	int col = coord[1];

	// I have to confess: I found this idea on the subreddit. In my defense: this is crazy that adding this one check is
	// enough to fill everything. And there's literally no way of knowing that without just trying it. Lesson learnt I
	// guess: try throwing more random stuff and see what sticks.
	bool up    = row - 1 >= 0 && ("|F7".contains_char(
		field.[row - 1][col]
	) || field.[row - 1][col] == '.' && !dsu.is_connected(coord, { row - 1, col }));
	bool down  = row + 1 < size && ("|LJ".contains_char(
		field.[row + 1][col]
	) || field.[row + 1][col] == '.' && !dsu.is_connected(coord, { row + 1, col }));
	bool left  = col - 1 >= 0 && ("-FL".contains_char(
		field.[row][col - 1]
	) || field.[row][col - 1] == '.' && !dsu.is_connected(coord, { row, col - 1 }));
	bool right = col + 1 < size && ("-7J".contains_char(
		field.[row][col + 1]
	) || field.[row][col + 1] == '.' && !dsu.is_connected(coord, { row, col + 1 }));

	return choose(up, down, left, right);
}

fn String part2(String input)
{
	int size, dots;
	char[200][200] field = parse(input, &size);

	Dsu* dsu = alloc::alloc(tmem, Dsu);
	dsu.init();

	for (int row = 0; row < size; row++)
	{
		for (int col = 0; col < size; col++)
		{
			if (field[row][col] == '.') dots++;
			int[2][4] offsets = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } };
			foreach (offset : offsets)
			{
				int next_row = row + offset[0];
				int next_col = col + offset[1];
				if (next_row < 0 || next_col < 0 || next_row >= size || next_col >= size) continue;
				if (is_connected(
					field[row][col],
					field[next_row][next_col],
					offset,
				)) dsu.connect({ row, col }, { next_row, next_col });
			}
		}
	}

	while (dots > 0)
	{
		for (int row = 0; row < size; row++)
		{
			for (int col = 0; col < size; col++)
			{
				if (field[row][col] != '.') continue;

				int[2] coord = { row, col };
				char cell    = possible_cell_part2(&field, dsu, coord, size);
				if (!cell) continue;
				field[row][col] = cell;
				dots--;
				int[2][4] offsets = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } };
				foreach (offset : offsets)
				{
					int next_row = row + offset[0];
					int next_col = col + offset[1];
					if (next_row < 0 || next_col < 0 || next_row >= size || next_col >= size) continue;
					if (is_connected(
						field[row][col],
						field[next_row][next_col],
						offset,
					)) dsu.connect(coord, { next_row, next_col });
				}
			}
		}
	}

	long answer;
	for (long row = 0; row < size; row++)
	{
		for (long col = 0; col < size; col++)
		{
			char cell = field[row][col];
			answer += (1 + row + col * 1000) * cost(cell);
		}
	}

	return string::tformat("%d", answer);
}
