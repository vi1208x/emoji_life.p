#!/usr/bin/env python3
"""
Emoji Life — Conway's Game of Life in the terminal with emojis.

Usage:
    python3 emoji_life.py --width 40 --height 20 --fps 6
Ctrl-C to quit.
"""
import sys
import time
import random
import argparse

EMOJIS = ["🟩", "🟦", "🟨", "🟥", "🟪", "🟧", "🟫", "⚪"]

def make_grid(w, h, density=0.25):
    return [[random.random() < density for _ in range(w)] for _ in range(h)]

def neighbors(grid, x, y):
    h = len(grid)
    w = len(grid[0])
    cnt = 0
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx == 0 and dy == 0:
                continue
            nx, ny = (x + dx) % w, (y + dy) % h
            if grid[ny][nx]:
                cnt += 1
    return cnt

def step(grid):
    h = len(grid)
    w = len(grid[0])
    new = [[False]*w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            n = neighbors(grid, x, y)
            if grid[y][x]:
                new[y][x] = (n == 2 or n == 3)
            else:
                new[y][x] = (n == 3)
    return new

def render(grid, palette):
    lines = []
    for row in grid:
        line = "".join(palette[random.randint(0, len(palette)-1)] if cell else "  " for cell in row)
        lines.append(line)
    return "\n".join(lines)

def clear_screen():
    # Move cursor to top-left; do not always clear to reduce flicker
    sys.stdout.write("\033[H")

def main():
    parser = argparse.ArgumentParser(description="Emoji Life — Conway's Game of Life in terminal")
    parser.add_argument("--width", "-w", type=int, default=48, help="grid width (cells)")
    parser.add_argument("--height", "-h", type=int, default=18, help="grid height (cells)")
    parser.add_argument("--fps", "-f", type=float, default=6.0, help="frames per second")
    parser.add_argument("--density", "-d", type=float, default=0.28, help="initial alive density 0..1")
    args = parser.parse_args()

    grid = make_grid(args.width, args.height, density=args.density)
    palette = EMOJIS[:]

    # Initial clear
    sys.stdout.write("\033[2J")  # clear screen
    try:
        while True:
            clear_screen()
            print(render(grid, palette))
            grid = step(grid)
            # occasionally shuffle palette for visual variety
            if random.random() < 0.02:
                random.shuffle(palette)
            time.sleep(max(0, 1.0 / max(0.1, args.fps)))
    except KeyboardInterrupt:
        print("\nBye! 👋")

if __name__ == "__main__":
    main()
