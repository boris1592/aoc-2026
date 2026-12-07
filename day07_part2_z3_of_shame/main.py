from z3 import Real, Solver, sat

solver = Solver()

with open('input') as file:
    for line in file:
        line = line.strip()
        if len(line) == 0:
            continue

        [name, line] = line.split(' ', maxsplit=1)
        if 'is at' in line:
            [x, y] = line.removeprefix('is at ').split(',')
            solver.add(Real(f'x_{name}') == int(x))
            solver.add(Real(f'y_{name}') == int(y))
            continue

        if 'is between' in line:
            [name1, _, name2] = line.removeprefix('is between ').split(' ')
            solver.add(Real(f'x_{name}') == (Real(f'x_{name1}') + Real(f'x_{name2}')) / 2)
            solver.add(Real(f'y_{name}') == (Real(f'y_{name1}') + Real(f'y_{name2}')) / 2)
            continue

        assert('is' in line)
        [offset, _, name2] = line.removeprefix('is ').split(' ')
        [dx, dy] = offset.split(',')
        solver.add(Real(f'x_{name}') == Real(f'x_{name2}') + int(dx))
        solver.add(Real(f'y_{name}') == Real(f'y_{name2}') + int(dy))

assert(solver.check() == sat)
m = solver.model()
# print(f'SHOVEL: {m[Real("x_SHOVEL")]},{m[Real("y_SHOVEL")]}')
print(f'X: {m[Real("x_X")]},{m[Real("y_X")]}')
