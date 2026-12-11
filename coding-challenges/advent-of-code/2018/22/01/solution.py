from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
spec = spec_from_file_location('day22', Path(__file__).resolve().parents[1] / 'solver.py')
solver = module_from_spec(spec)
spec.loader.exec_module(solver)

def solve(source):
    return solver.solve(source, risk_only=True)[0]

if __name__ == '__main__':
    solver.check()
    print(f'Python: {solve(Path("../input.txt").read_text())}')
