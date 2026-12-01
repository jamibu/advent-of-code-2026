package main

import "core:fmt"
import "core:os"
import "core:sort"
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

	top_three, bottom_three := find_top_bottom_three(counts[:])

	part1 = top_three[0].number * top_three[1].number * top_three[2].number
	part2 = bottom_three[0].number * bottom_three[1].number * bottom_three[2].number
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

// Micro-optimisation that does not matter at this N but is fun
// O(n) instead of an O(nlogn) sort to find top 3
// Keep track of top/bottom 3, compare the last one, then swap in place to keep ordered
find_top_bottom_three :: proc(counts: []Counter) -> (top_three, bottom_three: [3]Counter) {
	top_three = [3]Counter{}
	bottom_three = [3]Counter{{0, max(u16)}, {0, max(u16)}, {0, max(u16)}}
	for counter in counts {
		if counter.count == 0 do continue

		update_top_three(&top_three, counter)
		update_bottom_three(&bottom_three, counter)
	}
	return
}

update_top_three :: proc(top_three: ^[3]Counter, counter: Counter) {
	if top_three[2].count > counter.count do return
	top_three[2] = counter

	if top_three[1].count > counter.count do return
	top_three[2] = top_three[1]
	top_three[1] = counter

	if top_three[0].count > counter.count do return
	top_three[1] = top_three[0]
	top_three[0] = counter
}

update_bottom_three :: proc(bottom_three: ^[3]Counter, counter: Counter) {
	if bottom_three[2].count < counter.count do return
	bottom_three[2] = counter

	if bottom_three[1].count < counter.count do return
	bottom_three[2] = bottom_three[1]
	bottom_three[1] = counter

	if bottom_three[0].count < counter.count do return
	bottom_three[1] = bottom_three[0]
	bottom_three[0] = counter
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
