module day03;

fn void parse(String input, bool[200][200]* map, int* width, int* height)
{
	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String line = splitter.next()!!;
		foreach (i, c : line) (*map)[*height][i] = c == '#';
		*width = line.len;
		(*height)++;
	}
}

fn String part1(String input)
{
	bool[200][200] map;
	int width, height;
	parse(input, &map, &width, &height);

	long answer;
	for (int row = 0; row < height; row++)
	{
		for (int col = 0; col < width; col++)
		{
			if (!map[row][col]) continue;

			for (int col2 = col + 1; col2 < width; col2++)
			{
				int row2 = row + col2 - col;
				if (row2 >= height) break;
				if (map[row2][col] && map[row][col2] && map[row2][col2]) answer++;
			}
		}
	}

	return string::tformat("%d", answer);
}

fn String part2(String input)
{
	bool[200][200] map;
	int width, height;
	parse(input, &map, &width, &height);

	long answer;
	for (int row = 0; row < height; row++)
	{
		for (int col = 0; col < width; col++)
		{
			if (!map[row][col]) continue;

			for (int col2 = col + 1; col2 < width; col2++)
			{
				for (int row2 = row; row2 < height; row2++)
				{
					if (!map[row2][col2]) continue;

					int col_diff = col2 - col;
					int row_diff = row2 - row;

					int col3 = col - row_diff;
					int row3 = row + col_diff;
					if (col3 < 0 || col3 >= width || row3 < 0 || row3 >= height) continue;

					int col4 = col3 + col_diff;
					int row4 = row3 + row_diff;
					if (col4 < 0 || col4 >= width || row4 < 0 || row4 >= height) continue;

					if (map[row3][col3] && map[row4][col4]) answer++;
				}
			}
		}
	}

	return string::tformat("%d", answer);
}
