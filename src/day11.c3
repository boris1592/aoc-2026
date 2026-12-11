module day11;
import std;

enum OperationKind
{
	ADD,
	SUBTRACT,
}

enum ConditionKind
{
	NONE,
	LESS_THAN,
	GREATER_THAN,
}

struct Instruction
{
	OperationKind operation;
	long operand;
	ConditionKind condition;
	long condition_operand;
}

fn long apply(Instruction instruction, long acc)
{
	switch (instruction.condition)
	{
		case LESS_THAN:
			if (acc >= instruction.condition_operand) return acc;
		case GREATER_THAN:
			if (acc <= instruction.condition_operand) return acc;
		case NONE:
	}

	switch (instruction.operation)
	{
		case ADD:      return acc + instruction.operand;
		case SUBTRACT: return instruction.operand - acc;
	}
}

fn Instruction[] parse(String input)
{
	List{Instruction} instructions;
	instructions.tinit();

	Splitter splitter = input.tokenize("\n");
	while (!splitter.at_end())
	{
		String line = splitter.next()!!;
		line = line.strip_prefix("acc = ");
		Instruction instruction;
		if (line.starts_with("acc + "))
		{
			String[] parts = line.strip_prefix("acc + ").tsplit(" ", 2);
			instruction.operation = ADD;
			instruction.operand = parts[0].to_long()!!;
			line = parts.len > 1 ? parts[1] : "";
		}
		else
		{
			String[] parts = line.tsplit(" ", 2);
			instruction.operation = SUBTRACT;
			instruction.operand = parts[0].to_long()!!;
			line = parts[1].strip_prefix("- acc");
			if (line.len > 0) line = line[1..];
		}

		if (line.len > 0)
		{
			line = line.strip_prefix("if acc ");
			switch (line[0])
			{
				case '<': instruction.condition = LESS_THAN;
				case '>': instruction.condition = GREATER_THAN;
			}
			instruction.condition_operand = line[2..].to_long()!!;
		}
		else
		{
			instruction.condition = NONE;
		}

		instructions.push(instruction);
	}

	return instructions.array_view();
}

fn String part1(String input)
{
	Instruction[] instructions = parse(input);
	long acc                   = 2026;
	foreach (instruction : instructions) acc = apply(instruction, acc);
	return string::tformat("%d", acc);
}

struct Segment
{
	long begin;
	long end;
	long weight;
}

struct SegmentEvent
{
	long pos;
	bool is_begin;
	long weight;
}

fn int compare(SegmentEvent e1, SegmentEvent e2)
{
	switch
	{
		case e1.pos < e2.pos:  return -1;
		case e1.pos > e2.pos:  return 1;
		case e1.pos == e2.pos: return (int)e2.is_begin - (int)e1.is_begin;
	}

	unreachable();
}

fn Segment[] merge_segments(Segment[] segments)
{
	List{SegmentEvent} events;
	events.tinit();
	foreach (s : segments)
	{
		events.push({ .pos = s.begin, .is_begin = true, .weight = s.weight });
		events.push({ .pos = s.end, .is_begin = false, .weight = s.weight });
	}

	sort::quicksort(events.array_view(), &compare);

	long weight;
	List{Segment} result;
	result.tinit();
	result.push({ .begin = events[0].pos });

	foreach (e : events)
	{
		if (e.is_begin)
		{
			if (e.pos > result[result.len() - 1].begin)
			{
				result[result.len() - 1].end = e.pos - 1;
				result[result.len() - 1].weight = weight;
				result.push({ .begin = e.pos });
			}

			weight += e.weight;
		}
		else
		{
			if (e.pos >= result[result.len() - 1].begin)
			{
				result[result.len() - 1].end = e.pos;
				result[result.len() - 1].weight = weight;
				result.push({ .begin = e.pos + 1 });
			}

			weight -= e.weight;
		}
	}

	if (result[result.len() - 1].weight == 0) result.pop()!!;
	return result.array_view();
}

fn Segment apply_segment(Instruction instruction, Segment segment)
{
	switch (instruction.operation)
	{
		case ADD:
			segment.begin = segment.begin + instruction.operand;
			segment.end = segment.end + instruction.operand;
		case SUBTRACT:
			segment.begin = instruction.operand - segment.begin;
			segment.end = instruction.operand - segment.end;
			@swap(segment.begin, segment.end);
	}

	return segment;
}

fn Segment[] apply_segments(Instruction instruction, Segment[] segments)
{
	List{Segment} result;
	result.tinit();

	foreach (segment : segments)
	{
		long edge = instruction.condition_operand;
		switch (instruction.condition)
		{
			case LESS_THAN:
				switch
				{
					case segment.end < edge:    result.push(apply_segment(instruction, segment));
					case segment.begin >= edge: result.push(segment);
					default:
						Segment left = { .begin = segment.begin, .end = edge - 1, .weight = segment.weight };
						Segment right = { .begin = edge, .end = segment.end, .weight = segment.weight };
						result.push(apply_segment(instruction, left));
						result.push(right);
				}

			case GREATER_THAN:
				switch
				{
					case segment.end <= edge:  result.push(segment);
					case segment.begin > edge: result.push(apply_segment(instruction, segment));
					default:
						Segment left = { .begin = segment.begin, .end = edge, .weight = segment.weight };
						Segment right = { .begin = edge + 1, .end = segment.end, .weight = segment.weight };
						result.push(left);
						result.push(apply_segment(instruction, right));
				}

			case NONE: result.push(apply_segment(instruction, segment));
		}
	}

	return result.array_view();
}

fn String part2(String input)
{
	Instruction[] instructions = parse(input);

	Segment[] segments = { { .begin = -long::max / 2, .end = long::max / 2, .weight = 1 } };
	foreach (instruction : instructions)
	{
		segments = apply_segments(instruction, segments);
		segments = merge_segments(segments);
	}

	long answer = 0;
	foreach (s : segments)
	{
		if (s.begin <= 2026 && s.end >= 2026) answer += s.weight;
	}

	return string::tformat("%d", answer);
}
