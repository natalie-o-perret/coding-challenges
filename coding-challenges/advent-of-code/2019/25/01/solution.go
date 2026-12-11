package main

import (
	"fmt"
	"github.com/natalie-o-perret/coding-challenges/advent-of-code/2019/intcode"
	"math/big"
	"os"
	"regexp"
	"strings"
)

var passwordPattern = regexp.MustCompile(`typing (\d+) on the keypad`)

func password(text string) string {
	match := passwordPattern.FindStringSubmatch(text)
	if match == nil {
		return ""
	}
	return match[1]
}

func section(text, heading string) []string {
	lines := strings.Split(strings.ReplaceAll(text, "\r", ""), "\n")
	var values []string
	for i, line := range lines {
		if line == heading {
			for _, item := range lines[i+1:] {
				if !strings.HasPrefix(item, "- ") {
					break
				}
				values = append(values, item[2:])
			}
			break
		}
	}
	return values
}

type roomInfo struct {
	name         string
	doors, items []string
}

func room(text string) roomInfo {
	start := -1
	name := ""
	offset := 0
	for _, line := range strings.Split(text, "\n") {
		if strings.HasPrefix(line, "== ") && strings.HasSuffix(line, " ==") {
			start = offset
			name = line[3 : len(line)-3]
		}
		offset += len(line) + 1
	}
	if start < 0 {
		panic("missing room description")
	}
	return roomInfo{name, section(text[start:], "Doors here lead:"), section(text[start:], "Items here:")}
}

func exchange(vm *intcode.VM, command string) (string, intcode.State) {
	if command != "" {
		for _, c := range command + "\n" {
			vm.Inputs = append(vm.Inputs, int64(c))
		}
	}
	var out strings.Builder
	// shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
	for out.Len() < 100000 {
		event := vm.RunLimited(1000000)
		if event.State != intcode.Output {
			return out.String(), event.State
		}
		if event.Value < 0 || event.Value >= 128 {
			panic("non-ASCII adventure output")
		}
		out.WriteByte(byte(event.Value))
	}
	return out.String(), intcode.Running
}

func contains(values []string, value string) bool {
	for _, v := range values {
		if v == value {
			return true
		}
	}
	return false
}

func safeItem(snapshot *intcode.VM, item string) bool {
	trial := snapshot.Clone()
	if _, state := exchange(trial, "take "+item); state != intcode.Blocked {
		return false
	}
	text, state := exchange(trial, "inv")
	if state != intcode.Blocked || !contains(section(text, "Items in your inventory:"), item) {
		return false
	}
	if _, state = exchange(trial, "drop "+item); state != intcode.Blocked {
		return false
	}
	text, state = exchange(trial, "inv")
	return state == intcode.Blocked && !contains(section(text, "Items in your inventory:"), item)
}

func route(graph map[string]map[string]string, start, target string) []string {
	type node struct {
		name string
		path []string
	}
	queue := []node{{start, nil}}
	seen := map[string]bool{start: true}
	for head := 0; head < len(queue); head++ {
		entry := queue[head]
		if entry.name == target {
			return entry.path
		}
		for direction, neighbour := range graph[entry.name] {
			if !seen[neighbour] {
				seen[neighbour] = true
				path := append(append([]string(nil), entry.path...), direction)
				queue = append(queue, node{neighbour, path})
			}
		}
	}
	panic("disconnected adventure map")
}

func solve(source string) string {
	initial := intcode.New(intcode.Parse(source))
	text, state := exchange(initial, "")
	if code := password(text); code != "" {
		return code
	}
	if state != intcode.Blocked {
		panic("adventure did not request a command")
	}
	first := room(text).name
	snapshots := map[string]*intcode.VM{first: initial.Clone()}
	descriptions := map[string]string{first: text}
	graph := map[string]map[string]string{first: {}}
	queue := []string{first}
	type itemAt struct{ room, item string }
	var items []itemAt
	checkpoint, pressure := "", ""
	for head := 0; head < len(queue); head++ {
		current := queue[head]
		info := room(descriptions[current])
		for _, item := range info.items {
			if safeItem(snapshots[current], item) {
				items = append(items, itemAt{current, item})
			}
		}
		for _, direction := range info.doors {
			if !contains([]string{"north", "south", "east", "west"}, direction) {
				panic("unknown adventure direction")
			}
			trial := snapshots[current].Clone()
			reply, status := exchange(trial, direction)
			if code := password(reply); code != "" {
				return code
			}
			if status != intcode.Blocked {
				panic("movement did not return to a prompt")
			}
			if strings.Contains(reply, "Alert!") {
				checkpoint, pressure = current, direction
				continue
			}
			destination := room(reply).name
			graph[current][direction] = destination
			if snapshots[destination] == nil {
				snapshots[destination] = trial
				descriptions[destination] = reply
				graph[destination] = map[string]string{}
				queue = append(queue, destination)
			}
		}
	}
	if checkpoint == "" {
		panic("pressure floor not found")
	}
	vm, current := initial.Clone(), first
	travel := func(target string) {
		for _, direction := range route(graph, current, target) {
			reply, status := exchange(vm, direction)
			if status != intcode.Blocked {
				panic("failed to follow explored route")
			}
			current = room(reply).name
		}
		if current != target {
			panic("route reached the wrong room")
		}
	}
	for _, entry := range items {
		travel(entry.room)
		if _, state := exchange(vm, "take "+entry.item); state != intcode.Blocked {
			panic("could not collect safe item")
		}
	}
	travel(checkpoint)
	inventory, status := exchange(vm, "inv")
	held := section(inventory, "Items in your inventory:")
	if status != intcode.Blocked || len(held) != len(items) {
		panic("inventory mismatch")
	}
	for _, entry := range items {
		if !contains(held, entry.item) {
			panic("inventory mismatch")
		}
	}
	limit := new(big.Int).Lsh(big.NewInt(1), uint(len(held)))
	for mask := new(big.Int); mask.Cmp(limit) < 0; mask.Add(mask, big.NewInt(1)) {
		trial := vm.Clone()
		for i, item := range held {
			if mask.Bit(i) == 0 {
				if _, state := exchange(trial, "drop "+item); state != intcode.Blocked {
					panic("could not prepare inventory subset")
				}
			}
		}
		reply, _ := exchange(trial, pressure)
		if code := password(reply); code != "" {
			return code
		}
	}
	panic("no inventory subset passed the pressure floor")
}

func main() {
	intcode.SelfTest()
	if password("typing 98765 on the keypad") != "98765" || password("Room 42") != "" {
		panic("password test")
	}
	if room("== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n").name != "Dock" {
		panic("room test")
	}
	if _, state := exchange(intcode.New([]int64{1105, 1, 0}), ""); state != intcode.Running {
		panic("trap test")
	}
	input, err := os.ReadFile("../input.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Go: " + solve(string(input)))
}
