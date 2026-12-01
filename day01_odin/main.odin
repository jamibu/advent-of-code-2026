package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

MAX :: 1000

Counter :: struct {
	number: int,
	count:  u16,
}

main :: proc() {
	filepath := "input.txt"
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil do fmt.panicf("Failed to read file: %s", filepath)
	defer delete(data, context.allocator)

	part1, part2 := solve(data)
	fmt.println("Part1:", part1)
	fmt.println("Part2:", part2)
}

solve :: proc(data: []byte) -> (part1, part2: int) {
	data_string := string(data)
	counts := count_numbers(&data_string)

	dense_counts := [dynamic]Counter{}
	defer delete(dense_counts)
	for counter in counts {
		if counter.count == 0 do continue
		append(&dense_counts, counter)
	}

	highest_count :: proc(a, b: Counter) -> bool {
		return a.count > b.count
	}
	slice.sort_by(dense_counts[:], highest_count)

	part1 = dense_counts[0].number * dense_counts[1].number * dense_counts[2].number
	end := len(dense_counts) - 1
	part2 = dense_counts[end].number * dense_counts[end - 1].number * dense_counts[end - 2].number
	return
}

count_numbers :: proc(data: ^string) -> [MAX]Counter {
	counts := [MAX]Counter{}
	for line in strings.split_lines_iterator(data) {
		num, ok := strconv.parse_int(line)
		if !ok do fmt.panicf("Failed to convert to int: %s", line)

		counts[num].number = num
		counts[num].count += 1
	}

	return counts
}

@(test)
test_solve_example :: proc(t: ^testing.T) {
	// Arrange
	filepath := "example.txt"
	part1_expected := 186276
	part2_expected := 193050

	// Act
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil do fmt.panicf("Failed to read file: %s", filepath)
	defer delete(data, context.allocator)

	part1, part2 := solve(data)

	// Assert
	testing.expect_value(t, part1, part1_expected)
	testing.expect_value(t, part2, part2_expected)
}
