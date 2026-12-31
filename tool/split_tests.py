#!/usr/bin/env python3
"""Divides the CI test files into parts of about equal measured run time.

Usage: python3 -I tool/split_tests.py --part I --of N < file_list
Reads one test file path per line, prints the files of part I (1-based).

Every part computes the same division from the same list, and every file of
the list lands in exactly one part, with or without a weight. The table only
decides how even the parts are: an outdated one makes the spread worse, never
wrong. Weights: tool/split_tests_weights.tsv ("seconds<TAB>path").
"""
import argparse
import pathlib
import sys

TABLE = pathlib.Path(__file__).resolve().with_name('split_tests_weights.tsv')
# A file that is not in the table: about the average of the unlisted ones.
DEFAULT_SECONDS = 2


def read_weights(path):
    weights = {}
    for line in path.read_text(encoding='utf-8').splitlines():
        if not line.strip() or line.startswith('#'):
            continue
        seconds, name = line.split('\t')
        weights[name] = int(seconds)
    return weights


def split(files, weights, parts):
    """Heaviest first, each into the lightest part so far."""
    loads = [0] * parts
    out = [[] for _ in range(parts)]
    for name in sorted(set(files), key=lambda f: (-weights.get(f, DEFAULT_SECONDS), f)):
        i = loads.index(min(loads))
        out[i].append(name)
        loads[i] += weights.get(name, DEFAULT_SECONDS)
    return [sorted(p) for p in out], loads


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--part', type=int, required=True)
    ap.add_argument('--of', type=int, required=True)
    ap.add_argument('--weights', type=pathlib.Path, default=TABLE)
    args = ap.parse_args()
    if not 1 <= args.part <= args.of:
        sys.exit(f'split_tests: no part {args.part} of {args.of}')
    files = [l for l in sys.stdin.read().splitlines() if l]
    weights = read_weights(args.weights)
    gone = sorted(set(weights) - set(files))
    if gone:
        print(f'split_tests: {len(gone)} table entries without a file, first: {gone[0]}',
              file=sys.stderr)
    parts, loads = split(files, weights, args.of)
    mine = parts[args.part - 1]
    if not mine:
        sys.exit(f'split_tests: part {args.part} of {args.of} is empty')
    print(f'split_tests: part {args.part}/{args.of}, weight {loads[args.part - 1]} s '
          f'(all parts: {" ".join(map(str, loads))})', file=sys.stderr)
    print('\n'.join(mine))


if __name__ == '__main__':
    main()
