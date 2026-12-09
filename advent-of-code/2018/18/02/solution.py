from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
spec = spec_from_file_location('day18', Path(__file__).resolve().parents[1] / 'solver.py')
solver = module_from_spec(spec)
spec.loader.exec_module(solver)

def solve(source):
    return solver.solve(source, 1_000_000_000)

if __name__ == '__main__':
    solver.check()
    print(f'Python: {solve(Path("../input.txt").read_text())}')
