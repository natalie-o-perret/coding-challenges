import sys
sys.path.insert(0, '../..')
import intcode


def instructions(run):
    code = []
    for i, sensor in enumerate('ABC'):
        target = 'J' if i == 0 else 'T'
        code.append(('NOT', sensor, target))
        if i:
            code.append(('OR', 'T', 'J'))
    code.append(('AND', 'D', 'J'))
    if run:
        code += [('NOT', 'E', 'T'), ('NOT', 'T', 'T'), ('OR', 'H', 'T'), ('AND', 'T', 'J')]
    return code


def validate(code, run):
    assert len(code) <= 15
    for mask in range(512):
        registers = {c: bool(mask & (1 << i)) for i, c in enumerate('ABCDEFGHI')}
        registers.update(T=False, J=False)
        expected = registers['D'] and not all(registers[c] for c in 'ABC') and (not run or registers['E'] or registers['H'])
        for op, source, target in code:
            a, b = registers[source], registers[target]
            registers[target] = not a if op == 'NOT' else a and b if op == 'AND' else a or b
        assert registers['J'] == expected


def script(run):
    code = instructions(run)
    validate(code, run)
    return ''.join(' '.join(row) + '\n' for row in code) + ('RUN\n' if run else 'WALK\n')


def answer(text, part2):
    outputs = intcode.execute(intcode.parse(text), map(ord, script(part2)))
    if not outputs or outputs[-1] <= 255:
        raise ValueError('Springdroid failed: ' + ''.join(chr(c) for c in outputs if 0 <= c < 256))
    return outputs[-1]


def checks():
    intcode.self_test()
    validate(instructions(False), False)
    validate(instructions(True), True)
    assert answer('3,0,1001,0,256,0,4,0,99', False) == 334
    assert answer('3,0,1001,0,256,0,4,0,99', True) == 334
