module day05;
import std;

enum ButtonKind
{
	PUSH,
	POP,
	MULTIPLY,
	DIVIDE,
	REPLACE,
	OCTAL,
}

struct Button
{
	ButtonKind kind;
	long num1;
	long num2;
}

fn Button parse(String s)
{
	switch
	{
		case s == "[oct]":     return { .kind = OCTAL };
		case s == "[bksp]":    return { .kind = POP };
		case s.contains("->"): return { .kind = REPLACE, .num1 = s[1..1].to_int()!!, .num2 = s[4..4].to_int()!! };
		case s.contains("*"):  return { .kind = MULTIPLY, .num1 = s[2..s.len - 2].to_int()!! };
		case s.contains("/"):  return { .kind = DIVIDE, .num1 = s[2..s.len - 2].to_int()!! };
		default:               return { .kind = PUSH, .num1 = s[1..s.len - 2].to_int()!! };
	}
}

fn Button[] parse_input(String input)
{
	List{Button} list;
	list.tinit();

	Splitter splitter = input.tokenize(" ");
	while (!splitter.at_end())
	{
		Button btn = parse(splitter.next()!!);
		list.push(btn);
	}

	return list.array_view();
}

fn long act(long input, Button btn)
{
	switch (btn.kind)
	{
		case PUSH:     return (input * 10) + btn.num1;
		case POP:      return input / 10;
		case MULTIPLY: return input * btn.num1;
		case DIVIDE:   return input / btn.num1;

		case REPLACE:
			char[32] digits;
			int digit;
			for (; input > 0 || digit == 0 && input == 0; digit++)
			{
				digits[digit] = (char)(input % 10);
				if (digits[digit] == btn.num1) digits[digit] = (char)btn.num2;
				input /= 10;
			}

			long result;
			for (; digit >= 0; digit--)
			{
				result *= 10;
				result += digits[digit];
			}

			return result;

		case OCTAL:
			char[32] digits;
			int digit;
			for (; input > 0; digit++)
			{
				digits[digit] = (char)(input % 8);
				input /= 8;
			}

			long result;
			for (; digit >= 0; digit--)
			{
				result *= 10;
				result += digits[digit];
			}

			return result;
	}
}

fn void search_part1(HashSet{long}* visited, long* result, Button[] buttons, long number, int depth)
{
	if (visited.add(number)) *result += number;

	if (depth <= 0) return;

	foreach (i, btn : buttons)
	{
		long acted = act(number, btn);
		search_part1(visited, result, buttons, acted, depth - 1);
	}
}

fn String part1(String input)
{
	Button[] buttons = parse_input(input);
	HashSet{long} numbers;
	numbers.tinit();
	long answer;
	search_part1(&numbers, &answer, buttons, 0, 3);
	return string::tformat("%d", answer);
}

fn void search_part2(HashSet{long}* visited, long* result, Button[] buttons, long number)
{
	if (visited.contains(number)) return;

	visited.add(number);
	*result += number;

	foreach (i, btn : buttons)
	{
		long acted = act(number, btn);
		if (acted > 9999) continue;
		search_part2(visited, result, buttons, acted);
	}
}

fn String part2(String input)
{
	Button[] buttons = parse_input(input);
	HashSet{long} numbers;
	numbers.tinit();
	long answer;
	search_part2(&numbers, &answer, buttons, 0);
	return string::tformat("%d", answer);
}
