module aoc_2026;
import std;
import day01;

alias SolutionFn = fn any(String input);

alias Solution = Pair{SolutionFn, SolutionFn};

const Solution[] TABLE = {
	{ &day01::part1, &day01::part2 },
};

fn int main(String[] args)
{
	char[] input_bytes = file::load(tmem, "input")!!;
	String input       = ((String)input_bytes).trim();

	int day           = args[1].to_int()!!;
	Solution solution = TABLE[day - 1];

	if (solution.first != null) @pool()
	{
		io::print("Part 1: ");
		io::printn(solution.first(input));
	};

	if (solution.second != null) @pool()
	{
		io::print("Part 2: ");
		io::printn(solution.second(input));
	};

	return 0;
}
