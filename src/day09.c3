module day09;
import std;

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

fn char possible_cell(char[200][200]* field, int[2] coord, int width, int height)
{
	int row = coord[0];
	int col = coord[1];

	bool up    = row - 1 >= 0 && "|F7".contains_char(field.[row - 1][col]);
	bool down  = row + 1 < height && "|LJ".contains_char(field.[row + 1][col]);
	bool left  = col - 1 >= 0 && "-FL".contains_char(field.[row][col - 1]);
	bool right = col + 1 < width && "-7J".contains_char(field.[row][col + 1]);

	char res = choose(up, down, left, right);
	if (res) return res;

	up = row - 1 >= 0 && "|F7.".contains_char(field.[row - 1][col]);
	down = row + 1 < height && "|LJ.".contains_char(field.[row + 1][col]);
	left = col - 1 >= 0 && "-FL.".contains_char(field.[row][col - 1]);
	right = col + 1 < width && "-7J.".contains_char(field.[row][col + 1]);

	return choose(up, down, left, right);
}

fn String part1(String input)
{
	char[200][200] field;
	int width, height;
	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String line = splitter.next()!!;
		foreach (i, c : line) field[height][i] = c;
		width = line.len;
		height++;
	}

	Deque{int[2]} queue;
	queue.tinit();

	for (int row = 0; row < height; row++)
	{
		for (int col = 0; col < width; col++)
		{
			int[2] coord = { row, col };
			char cell    = possible_cell(&field, coord, width, height);
			if (cell != 0) queue.push(coord);
		}
	}

	while (!queue.is_empty())
	{
		int[2] coord = queue.pop_first()!!;
		int row      = coord[0];
		int col      = coord[1];
		char cell    = possible_cell(&field, coord, width, height);
		if (field[row][col] != '.' || cell == 0) continue;

		field[row][col] = cell;

		int[2][4] neighbors = {
			{ row - 1, col },
			{ row + 1, col },
			{ row, col - 1 },
			{ row, col + 1 },
		};
		foreach (next : neighbors)
		{
			if (next[0] < 0 || next[1] < 0 || next[0] >= height || next[1] >= width) continue;
			char next_cell = possible_cell(&field, next, width, height);
			if (next_cell != 0) queue.push(next);
		}
	}

	long answer;
	for (long row = 0; row < height; row++)
	{
		for (long col = 0; col < width; col++)
		{
			char cell = field[row][col];
			answer += (1 + row + col * 1000) * cost(cell);
		}
	}

	return string::tformat("%d", answer);
}

fn String part2(String input) => "";
