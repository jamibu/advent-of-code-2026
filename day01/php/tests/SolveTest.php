<?php

declare(strict_types=1);

use PHPUnit\Framework\TestCase;

require_once __DIR__ . '/../main.php';

final class SolveTest extends TestCase
{
    public function testSolveExample(): void
    {
        // Arrange
        $filepath = '/../example.txt';
        $part1Expected = 186276;
        $part2Expected = 193050;

        // Act
        $lines = file(__DIR__ . '/../../example.txt', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        $this->assertNotFalse($data);

        [$part1, $part2] = solve($lines);

        // Assert
        $this->assertSame($part1Expected, $part1);
        $this->assertSame($part2Expected, $part2);
    }
}
