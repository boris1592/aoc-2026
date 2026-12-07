module day07;
import std;

enum PositionKind
{
	EXACT,
	OFFSET,
	BETWEEN,
}

struct Position
{
	PositionKind kind;
	String name1;
	String name2;
	long[2] pos;
}

fn void calculate(HashMap{String, Position}* positions, String curr)
{
	Position pos = positions.get(curr)!!;
	switch (pos.kind)
	{
		case OFFSET:
			calculate(positions, pos.name1);
			Position anchor = positions.get(pos.name1)!!;
			assert(anchor.kind == EXACT);

			positions.set(
				curr,
				{
					.kind = EXACT,
					.pos = {
						anchor.pos[0] + pos.pos[0],
						anchor.pos[1] + pos.pos[1],
					},
				},
			);

		case BETWEEN:
			calculate(positions, pos.name1);
			Position anchor1 = positions.get(pos.name1)!!;
			assert(anchor1.kind == EXACT);

			calculate(positions, pos.name2);
			Position anchor2 = positions.get(pos.name2)!!;
			assert(anchor2.kind == EXACT);

			positions.set(
				curr,
				{
					.kind = EXACT,
					.pos = {
						(anchor1.pos[0] + anchor2.pos[0]) / 2,
						(anchor1.pos[1] + anchor2.pos[1]) / 2,
					},
				},
			);

		case EXACT:
	}
}

// This one sparks joy
fn String part1(String input)
{
	HashMap{String, Position} positions;
	positions.tinit();

	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String line = splitter.next()!!;
		sz split    = line.index_of(" ")!!;
		String name = line[..split - 1];
		line = line[split + 1..];

		switch
		{
			case line.starts_with("is at "):
				line = line.strip_prefix("is at ");
				Splitter s = line.tokenize(",");
				positions[name] = {
					.kind = EXACT,
					.pos = {
						string::to_integer{long}(s.next()!!)!!,
						string::to_integer{long}(s.next()!!)!!,
					},
				};

			case line.starts_with("is between "):
				line = line.strip_prefix("is between ");
				Splitter s = line.tokenize(" ");
				String name1 = s.next()!!;
				s.next()!!;
				String name2 = s.next()!!;
				positions[name] = {
					.kind = BETWEEN,
					.name1 = name1,
					.name2 = name2,
				};

			default:
				line = line.strip_prefix("is ");
				Splitter s = line.tokenize(" ");
				String offset = s.next()!!;
				Splitter s2 = offset.tokenize(",");
				s.next()!!;
				positions[name] = {
					.kind = OFFSET,
					.name1 = s.next()!!,
					.pos = {
						string::to_integer{long}(s2.next()!!)!!,
						string::to_integer{long}(s2.next()!!)!!,
					},
				};
		}
	}

	calculate(&positions, "SHOVEL");
	Position pos = positions["SHOVEL"]!!;
	assert(pos.kind == EXACT);

	return string::tformat("%d,%d", pos.pos[0], pos.pos[1]);
}

// This one does not spark joy
fn String part2(String input) => "Can we have at least one year WITHOUT z3 ?";
