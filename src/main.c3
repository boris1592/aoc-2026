module aoc_2026;
import std;
import day01;
import day02;
import day03;
import day04;
import day05;
import day06;
import day07;
import day08;
import day09;
import day10;
import day11;
import day12;

alias SolutionFn = fn String(String input);

alias Solution = Pair{SolutionFn, SolutionFn};

const Solution[] TABLE = {
	{ &day01::part1, &day01::part2 },
	{ &day02::part1, &day02::part2 },
	{ &day03::part1, &day03::part2 },
	{ &day04::part1, &day04::part2 },
	{ &day05::part1, &day05::part2 },
	{ &day06::part1, &day06::part2 },
	{ &day07::part1, &day07::part2 },
	{ &day08::part1, &day08::part2 },
	{ &day09::part1, &day09::part2 },
	{ &day10::part1, &day10::part2 },
	{ &day11::part1, &day11::part2 },
	{ &day12::part1, &day12::part2 },
};

fn int main(String[] args)
{
	char[] input_bytes = file::load(tmem, "input")!!;
	String input       = ((String)input_bytes).trim();

	int day           = args[1].to_int()!!;
	Solution solution = TABLE[day - 1];

	@pool()
	{
		String answer = solution.first(input);
		io::printfn("Part 1: %s", answer);
	};

	@pool()
	{
		String answer = solution.second(input);
		io::printfn("Part 2: %s", answer);
	};

	return 0;
}
