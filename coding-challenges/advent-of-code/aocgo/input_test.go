package aocgo_test

import (
	"errors"
	"slices"
	"strconv"
	"strings"
	"testing"

	"github.com/natalie-o-perret/coding-challenges/advent-of-code/aocgo"
)

func TestLines(t *testing.T) {
	for _, test := range []struct {
		name  string
		input aocgo.Input
		want  []int
	}{
		{name: "empty"},
		{name: "LF", input: "1\n2\n", want: []int{1, 2}},
		{name: "CRLF", input: "1\r\n2\r\n", want: []int{1, 2}},
		{name: "no final newline", input: "1\n2", want: []int{1, 2}},
	} {
		t.Run(test.name, func(t *testing.T) {
			got, err := test.input.Lines(strconv.Atoi)
			if err != nil || !slices.Equal(got, test.want) {
				t.Fatalf("got %v, %v, want %v", got, err, test.want)
			}
		})
	}

	t.Run("strings and blank lines", func(t *testing.T) {
		got, err := aocgo.Input(" alpha \r\n\r\nbeta\r\n").Lines(func(line string) (string, error) {
			return line, nil
		})
		want := []string{" alpha ", "", "beta"}
		if err != nil || !slices.Equal(got, want) {
			t.Fatalf("got %q, %v, want %q", got, err, want)
		}
	})

	t.Run("parse error", func(t *testing.T) {
		got, err := aocgo.Input("1\r\nbad\r\n3").Lines(strconv.Atoi)
		if got != nil || !errors.Is(err, strconv.ErrSyntax) || !strings.Contains(err.Error(), "line 2:") {
			t.Fatalf("got %v, %v, want a wrapped syntax error on line 2", got, err)
		}
	})
}
