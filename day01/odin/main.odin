package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"

MAX :: 1000

Counter :: struct {
	number: int,
	count:  u16,
}

main :: proc() {
	filepath := "../input.txt"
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

	top_three := [3]Counter{}
	bottom_three := [3]Counter{{0, max(u16)}, {0, max(u16)}, {0, max(u16)}}
	for counter in counts {
		if counter.count == 0 do continue

		highest_count :: proc(a, b: Counter) -> bool {
			return a.count > b.count
		}
		update_selected(&top_three, counter, highest_count)

		lowest_count :: proc(a, b: Counter) -> bool {
			return a.count < b.count
		}
		update_selected(&bottom_three, counter, lowest_count)
	}

	part1 = top_three[0].number * top_three[1].number * top_three[2].number
	part2 = bottom_three[0].number * bottom_three[1].number * bottom_three[2].number
	return
}

// Making it so you can pass the comparator in is definitely unneccessary in this case
// In prod I would just have two functions update_top_three, update_bottom_three since
// those are the only cases we care about. This approach is more fun though.
//
// Doing this optimisation instead of sorting also doesn't matter at this N, but again,
// it's more fun.
update_selected :: proc(
	selected_three: ^[3]Counter,
	counter: Counter,
	comparator: proc(a, b: Counter) -> bool,
) {
	// E.g. replacing the smallest in an array of top three if the counter is higher
	if comparator(selected_three[2], counter) do return
	selected_three[2] = counter

	// Swapping to retain order
	if comparator(selected_three[1], counter) do return
	selected_three[2] = selected_three[1]
	selected_three[1] = counter

	if comparator(selected_three[0], counter) do return
	selected_three[1] = selected_three[0]
	selected_three[0] = counter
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
	filepath := "../example.txt"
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
