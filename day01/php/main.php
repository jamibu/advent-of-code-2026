#!/usr/bin/env php
<?php

declare(strict_types=1);

function solve(array $lines): array
{
    $counts = array_count_values(array_map(intval(...), $lines));

    arsort($counts);
    $numbers = array_keys($counts);

    $top_three = array_slice($numbers, 0, 3);
    $bottom_three  = array_slice($numbers, -3);

    $part1 = array_product($top_three);
    $part2 = array_product($bottom_three);
    return [$part1, $part2];
}

if (PHP_SAPI === 'cli' && realpath($argv[0] ?? '') === __FILE__) {
    $path = $argv[1] ?? '../input.txt';
    $lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);

    [$part1, $part2] = solve($lines);
    echo "Part1: $part1\n";
    echo "Part2: $part2\n";
}
