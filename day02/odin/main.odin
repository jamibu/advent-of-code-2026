package main

import "core:fmt"
import "core:log"
import "core:os"
import "core:testing"

main :: proc() {
	context.logger = log.create_console_logger()
	defer log.destroy_console_logger(context.logger)

	filepath := "../input.txt"
	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil do fmt.panicf("Failed to read file: %s", filepath)
	defer delete(data, context.allocator)

	part1 := solve(data)
	fmt.println("Part1:", part1)
	part2 := solve_part2(data)
	fmt.println("Part2:", part2)
}

solve :: proc(data: []byte) -> u32 {
	coord_map := make(map[u8]u32)
	defer delete(coord_map)
	coord_map['r'] = 0
	coord_map['o'] = 1
	coord_map['y'] = 2
	coord_map['g'] = 3
	coord_map['b'] = 4
	coord_map['v'] = 5

	current_char: u8 = 'r'
	current_coord: u32 = 0
	next_coord: u32
	dist: u32

	for next_char in data {
		next_coord = coord_map[next_char] or_break

		dist += calc_distance(current_coord, next_coord)

		current_char = next_char
		current_coord = next_coord
	}

	return dist
}

calc_distance :: proc(current_coord, next_coord: u32, num_coords: u32 = 6) -> u32 {
	dist := (next_coord - current_coord + num_coords) % num_coords
	return dist == 0 ? num_coords : dist
}

solve_part2 :: proc(data: []byte) -> u32 {
	rearranged := rearrange(data)
	defer delete(rearranged)

	return solve(rearranged[:])
}

rearrange :: proc(data: []byte) -> [dynamic]u8 {
	coord_counts := make(map[u8]u32)
	defer delete(coord_counts)

	rearranged := [dynamic]u8{}

	for char in data {
		coord_counts[char] += 1
	}

	add_n_coords(&rearranged, coord_counts['r'], 'r')
	add_n_coords(&rearranged, coord_counts['v'], 'v')
	add_n_coords(&rearranged, coord_counts['b'], 'b')
	add_n_coords(&rearranged, coord_counts['g'], 'g')
	add_n_coords(&rearranged, coord_counts['y'], 'y')
	add_n_coords(&rearranged, coord_counts['o'], 'o')

	return rearranged
}

add_n_coords :: proc(array: ^[dynamic]u8, n: u32, char: u8) {
	for _ in 0 ..< n {
		append(array, char)
	}
}

@(test)
test_solve_example_part1 :: proc(t: ^testing.T) {
	Test :: struct {
		program:  string,
		expected: u32,
	}

	tests :: [?]Test{{"obbvb", 16}, {"roygbv", 11}, {"vbgyor", 30}, {"vvvvvv", 35}}

	for test, i in tests {
		bytes := transmute([]byte)(test.program)
		part1 := solve(bytes)

		log.infof("Running test %i, %v", i, test)
		testing.expectf(
			t,
			part1 == test.expected,
			"Test %i failed. Program: %s, Expected: %d, Got: %d.",
			i,
			test.program,
			test.expected,
			part1,
		)
	}
}

@(test)
test_solve_example_part2 :: proc(t: ^testing.T) {
	Test :: struct {
		program:  string,
		expected: u32,
	}

	tests :: [?]Test {
		{"rybryb", 32},
		{"vrvbvg", 33},
		{"groovyyoyo", 55},
		{"roygbvroygbvroygbv", 103},
	}

	for test, i in tests {
		bytes := transmute([]byte)(test.program)
		part2 := solve_part2(bytes)

		log.infof("Running test %i, %v", i, test)
		testing.expectf(
			t,
			part2 == test.expected,
			"Test %i failed. Program: %s, Expected: %d, Got: %d.",
			i,
			test.program,
			test.expected,
			part2,
		)
	}
}
