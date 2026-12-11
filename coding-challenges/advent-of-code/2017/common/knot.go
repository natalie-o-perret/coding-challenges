package common

func Sparse(lengths []int, size, rounds int) []int {
	if size < 1 || rounds < 0 {
		panic("Invalid knot size or rounds")
	}
	for _, n := range lengths {
		if n < 0 || n > size {
			panic("Invalid knot length")
		}
	}
	values := make([]int, size)
	for i := range values {
		values[i] = i
	}
	position, skip := 0, 0
	for range rounds {
		for _, length := range lengths {
			for i := 0; i < length/2; i++ {
				a, b := (position+i)%size, (position+length-1-i)%size
				values[a], values[b] = values[b], values[a]
			}
			position = (position + length + skip) % size
			skip = (skip + 1) % size
		}
	}
	return values
}

func KnotHash(text string) []byte {
	lengths := make([]int, 0, len(text)+5)
	for _, b := range []byte(text) {
		lengths = append(lengths, int(b))
	}
	lengths = append(lengths, 17, 31, 73, 47, 23)
	values := Sparse(lengths, 256, 64)
	output := make([]byte, 16)
	for i, n := range values {
		output[i/16] ^= byte(n)
	}
	return output
}
