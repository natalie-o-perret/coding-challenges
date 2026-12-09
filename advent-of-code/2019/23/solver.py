import sys
sys.path.insert(0, '../..')
import intcode


def network(program, part2, count=50):
    machines = [intcode.VM(program, [i]) for i in range(count)]
    buffers = [[] for _ in machines]
    nat = last_y = None
    while True:
        activity = False
        for i, vm in enumerate(machines):
            activity |= bool(vm.inputs)
            fed_idle = False
            while True:
                state, value = vm.run()
                if state == 'output':
                    activity = True
                    buffers[i].append(value)
                    if len(buffers[i]) == 3:
                        target, x, y = buffers[i]
                        buffers[i].clear()
                        if target == 255:
                            if not part2:
                                return y
                            nat = (x, y)
                        elif 0 <= target < count:
                            machines[target].inputs.extend((x, y))
                        else:
                            raise ValueError('Invalid packet address')
                elif state == 'blocked':
                    if fed_idle:
                        break
                    vm.inputs.append(-1)
                    fed_idle = True
                elif state == 'halted':
                    raise ValueError('NIC halted')
        if not activity and not any(vm.inputs for vm in machines) and not any(buffers) and nat is not None:
            x, y = nat
            machines[0].inputs.extend(nat)
            if y == last_y:
                return y
            last_y = y


def answer(text, part2):
    return network(intcode.parse(text), part2)


def checks():
    intcode.self_test()
    program = intcode.parse('3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8')
    assert network(program, False, 2) == 0
    assert network(program, True, 2) == 1
    assert network(program, True, 1) == 0
