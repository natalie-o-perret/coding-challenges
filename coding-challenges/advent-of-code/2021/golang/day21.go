package aoc2021

import (
	"math/big"
	"regexp"
)

type quantumState struct{ p1, p2, s1, s2 int }

func Day21(source string, part int) string {
	input := lines(source)
	require(len(input) == 2, "expected two players")
	positions := [2]int{}
	for i, line := range input {
		fields := regexp.MustCompile(`^Player (\d+) starting position: (\d+)$`).FindStringSubmatch(line)
		require(fields != nil && number(fields[1]) == i+1, "invalid player")
		positions[i] = number(fields[2])
		require(positions[i] >= 1 && positions[i] <= 10, "invalid position")
	}
	if part == 1 {
		scores := [2]int{}
		rolls, die, turn := 0, 1, 0
		for scores[0] < 1000 && scores[1] < 1000 {
			move := 0
			for i := 0; i < 3; i++ {
				move += die
				die = die%100 + 1
			}
			rolls += 3
			positions[turn] = (positions[turn]+move-1)%10 + 1
			scores[turn] += positions[turn]
			turn = 1 - turn
		}
		return answer(times(min(scores[0], scores[1]), rolls))
	}
	memo := map[quantumState][2]*big.Int{}
	var wins func(quantumState) [2]*big.Int
	wins = func(state quantumState) [2]*big.Int {
		if state.s2 >= 21 {
			return [2]*big.Int{big.NewInt(0), big.NewInt(1)}
		}
		if result, ok := memo[state]; ok {
			return result
		}
		result := [2]*big.Int{new(big.Int), new(big.Int)}
		for i, multiplicity := range []int64{1, 3, 6, 7, 6, 3, 1} {
			position := (state.p1+i+3-1)%10 + 1
			other := wins(quantumState{state.p2, position, state.s2, state.s1 + position})
			result[0].Add(result[0], new(big.Int).Mul(big.NewInt(multiplicity), other[1]))
			result[1].Add(result[1], new(big.Int).Mul(big.NewInt(multiplicity), other[0]))
		}
		memo[state] = result
		return result
	}
	result := wins(quantumState{positions[0], positions[1], 0, 0})
	if result[0].Cmp(result[1]) > 0 {
		return result[0].String()
	}
	return result[1].String()
}
