module day06;
import std;

alias IntHashSet = HashSet{int};

fn HashMap{int, IntHashSet} parse(String input)
{
	HashMap{int, IntHashSet} g;
	g.tinit();

	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String line   = splitter.next()!!;
		sz dash_index = line.index_of("-")!!;
		int from      = line[..dash_index - 1].to_int()!!;
		if (!g.has_key(from)) g[from].tinit();

		Splitter to_splitter = line[dash_index + 1..].tokenize(",");
		while (!to_splitter.at_end())
		{
			int to = to_splitter.next()!!.to_int()!!;
			if (!g.has_key(to)) g[to].tinit();
			g[from].add(to);
			g[to].add(from);
		}
	}

	return g;
}

fn void bfs(HashMap{int, IntHashSet}* g, HashMap{int, int}* d, int from)
{
	Deque{int} q;
	q.tinit();
	q.push(from);
	d.set(from, 0);

	while (!q.is_empty())
	{
		int curr = q.pop_first()!!;
		g.get(curr)!!.@each(; next)
		{
			do BLOCK:
			{
				if (d.has_key(next)) break BLOCK;
				d.set(next, d.get(curr)!! + 1);
				q.push(next);
			};
		};
	}
}

fn String part1(String input)
{
	HashMap{int, IntHashSet} g = parse(input);

	List{int} corners;
	corners.tinit();
	foreach (k : g.key_iter())
	{
		if (g[k].len() == 2) corners.push(k);
	}

	assert(corners.len() == 4);

	HashMap{int, int}[4] ds;
	for (int i = 0; i < 4; i++)
	{
		ds[i].tinit();
		bfs(&g, &ds[i], corners[i]);
	}

	foreach (k : g.key_iter())
	{
		bool ok = true;
		for (int i = 0; i < 3; i++)
		{
			if (ds[i].get(k)!! == ds[i + 1].get(k)!!) continue;
			ok = false;
			break;
		}

		if (ok) return string::tformat("%d", k);
	}

	unreachable();
}

fn Type extract_from_hash_set(HashSet{Type}* set)<Type>
{
	assert(set.len() == 1);
	HashSetIterator{Type} iter = set.iter();
	Type val                   = iter.next()!!;
	set.clear();
	return val;
}

fn int[2] mutate(int[2] orig, int side, int transpose, int flipx, int flipy)
{
	if (transpose) @swap(orig[0], orig[1]);
	if (flipx) orig[0] = side - 1 - orig[0];
	if (flipy) orig[1] = side - 1 - orig[1];
	return orig;
}

fn String part2(String input)
{
	HashMap{int, IntHashSet} g = parse(input);

	int corner;
	foreach (k : g.key_iter())
	{
		if (g[k].len() != 2) continue;
		corner = k;
		break;
	}

	int side;
	for (; side < g.len(); side++)
	{
		if (side * side == (int)g.len()) break;
	}
	assert(side * side == (int)g.len());

	int[50][50] coords;
	coords[0][0] = corner;
	HashSetIterator{int} iter = g[corner].iter();
	coords[0][1] = iter.next()!!;
	coords[1][0] = iter.next()!!;

	g[corner].clear();
	g[coords[0][1]].remove(corner);
	g[coords[1][0]].remove(corner);

	Deque{int[2]} q;
	q.tinit();
	q.push({ 1, 1 });
	q.push({ 0, 2 });
	q.push({ 2, 0 });

	while (!q.is_empty())
	{
		int[2] curr = q.pop_first()!!;
		if (coords[curr[0]][curr[1]] || curr[0] >= side || curr[1] >= side) continue;

		int[2] upper = { curr[0] - 1, curr[1] };
		int[2] left  = { curr[0], curr[1] - 1 };
		int[2] lower = { curr[0] + 1, curr[1] };
		int[2] right = { curr[0], curr[1] + 1 };

		if (upper[0] < 0)
		{
			int prev = coords[left[0]][left[1]];
			int this = extract_from_hash_set{int}(&g[prev]);

			coords[curr[0]][curr[1]] = this;
			g[this].remove(prev);
			q.push(right);

			continue;
		}

		if (left[1] < 0)
		{
			int prev = coords[upper[0]][upper[1]];
			int this = extract_from_hash_set{int}(&g[prev]);

			coords[curr[0]][curr[1]] = this;
			g[this].remove(prev);
			q.push(lower);

			continue;
		}

		int prev_upper  = coords[upper[0]][upper[1]];
		int prev_left   = coords[left[0]][left[1]];
		IntHashSet sect = g[prev_upper].tintersection(&g[prev_left]);
		int this        = extract_from_hash_set{int}(&sect);

		coords[curr[0]][curr[1]] = this;
		g[prev_upper].remove(this);
		g[prev_left].remove(this);
		g[this].remove(prev_upper);
		g[this].remove(prev_left);

		q.push(right);
		q.push(lower);
	}

	const int[2][3] TARGETS = { { 47, 30 }, { 29, 59 }, { 56, 35 } };
	const int TARGET_ID     = 2026;

	int[2][3] anchors;
	int[2] target;
	for (int i = 0; i < side; i++)
	{
		for (int j = 0; j < side; j++)
		{
			if (coords[i][j] == TARGET_ID) target = { i, j };
			if (!coords[i][j] || coords[i][j] > 3) continue;
			anchors[coords[i][j] - 1] = { i, j };
		}
	}

	for (int transpose = 0; transpose < 2; transpose++)
	{
		for (int flipx = 0; flipx < 2; flipx++)
		{
			for (int flipy = 0; flipy < 2; flipy++)
			{
				int[2][3] anchors_mut = anchors;
				foreach (&anchor : anchors_mut) *anchor = mutate(*anchor, side, transpose, flipx, flipy);
				int[2] target_mut = mutate(target, side, transpose, flipx, flipy);

				int dy12 = anchors_mut[0][0] - anchors_mut[1][0];
				int dx12 = anchors_mut[0][1] - anchors_mut[1][1];
				int dy13 = anchors_mut[0][0] - anchors_mut[2][0];
				int dx13 = anchors_mut[0][1] - anchors_mut[2][1];

				int target_dy12 = TARGETS[0][0] - TARGETS[1][0];
				int target_dx12 = TARGETS[0][1] - TARGETS[1][1];
				int target_dy13 = TARGETS[0][0] - TARGETS[2][0];
				int target_dx13 = TARGETS[0][1] - TARGETS[2][1];

				int scale = target_dy12 / dy12;
				if (dy12 * scale == target_dy12 && dx12 * scale == target_dx12 && dy13 * scale == target_dy13
					&& dy13 * scale == target_dy13)
				{
					return string::tformat(
						"%d,%d",
						(target_mut[0] - anchors_mut[0][0]) * scale + TARGETS[0][0],
						(target_mut[1] - anchors_mut[0][1]) * scale + TARGETS[0][1],
					);
				}
			}
		}
	}

	unreachable();
}
