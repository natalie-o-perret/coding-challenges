package aoc2021

import (
	"math/big"
	"strings"
)

type packetReader struct {
	bits   []byte
	cursor int
}

func (r *packetReader) read(n int) int {
	require(n > 0 && r.cursor+n <= len(r.bits), "truncated packet")
	value := 0
	for i := 0; i < n; i++ {
		value = value*2 + int(r.bits[r.cursor])
		r.cursor++
	}
	return value
}

func (r *packetReader) packet() (int, *big.Int) {
	versions, kind := r.read(3), r.read(3)
	if kind == 4 {
		value := new(big.Int)
		for {
			more, group := r.read(1), r.read(4)
			value.Lsh(value, 4)
			value.Add(value, big.NewInt(int64(group)))
			if more == 0 {
				return versions, value
			}
		}
	}
	children := []*big.Int{}
	child := func() {
		version, value := r.packet()
		versions = plus(versions, version)
		children = append(children, value)
	}
	if r.read(1) == 0 {
		length := r.read(15)
		end := r.cursor + length
		require(end <= len(r.bits), "operator exceeds transmission")
		for r.cursor < end {
			child()
		}
		require(r.cursor == end, "subpacket crosses operator boundary")
	} else {
		count := r.read(11)
		for i := 0; i < count; i++ {
			child()
		}
	}
	require(len(children) > 0 && (kind < 5 || len(children) == 2), "invalid operator arity")
	value := new(big.Int).Set(children[0])
	switch kind {
	case 0:
		for _, n := range children[1:] {
			value.Add(value, n)
		}
	case 1:
		for _, n := range children[1:] {
			value.Mul(value, n)
		}
	case 2:
		for _, n := range children[1:] {
			if n.Cmp(value) < 0 {
				value.Set(n)
			}
		}
	case 3:
		for _, n := range children[1:] {
			if n.Cmp(value) > 0 {
				value.Set(n)
			}
		}
	case 5, 6, 7:
		comparison := children[0].Cmp(children[1])
		truth := kind == 5 && comparison > 0 || kind == 6 && comparison < 0 || kind == 7 && comparison == 0
		value.SetInt64(0)
		if truth {
			value.SetInt64(1)
		}
	default:
		panic("unknown operator")
	}
	return versions, value
}

func Day16(source string, part int) string {
	text := strings.ToUpper(strings.TrimSpace(source))
	require(text != "", "empty packet")
	reader := packetReader{}
	for _, c := range text {
		digit := strings.IndexRune("0123456789ABCDEF", c)
		require(digit >= 0, "invalid hexadecimal digit")
		for shift := 3; shift >= 0; shift-- {
			reader.bits = append(reader.bits, byte((digit>>shift)&1))
		}
	}
	versions, value := reader.packet()
	for _, bit := range reader.bits[reader.cursor:] {
		require(bit == 0, "nonzero trailing packet data")
	}
	if part == 1 {
		return answer(versions)
	}
	return value.String()
}
