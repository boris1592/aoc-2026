module aoc_2026;
import std;
import day01;
import day02;
import day03;
import day04;
import day05;
import day06;

alias SolutionFn = fn long(String input);

alias Solution = Pair{SolutionFn, SolutionFn};

const Solution[] TABLE = {
	{ &day01::part1, &day01::part2 },
	{ &day02::part1, &day02::part2 },
	{ &day03::part1, &day03::part2 },
	{ &day04::part1, &day04::part2 },
	{ &day05::part1, &day05::part2 },
	{ &day06::part1, &day06::part2 },
};

fn int main(String[] args)
{
	char[] input_bytes = file::load(tmem, "input")!!;
	String input       = ((String)input_bytes).trim();

	int day           = args[1].to_int()!!;
	Solution solution = TABLE[day - 1];

	if (solution.first != null) @pool()
	{
		long answer = solution.first(input);
		io::printfn("Part 1: %d", answer);
	};

	if (solution.second != null) @pool()
	{
		long answer = solution.second(input);
		io::printfn("Part 2: %d", answer);
	};

	return 0;
}
