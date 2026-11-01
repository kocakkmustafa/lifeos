#!/usr/bin/env python3
"""Fail when an Android App Bundle contains an ELF LOAD segment below 16 KiB."""

from __future__ import annotations

import argparse
import json
import re
import struct
import sys
import zipfile
from pathlib import Path


REQUIRED_ALIGNMENT = 16 * 1024
PT_LOAD = 1
INSTALLABLE_NATIVE_PATH = re.compile(
    r"^[^/]+/lib/(?:armeabi-v7a|arm64-v8a|x86|x86_64|riscv64)/[^/]+\.so$"
)


def _load_alignments(data: bytes) -> list[int]:
    if len(data) < 16 or data[:4] != b"\x7fELF":
        raise ValueError("not ELF")

    elf_class, encoding = data[4], data[5]
    endian = {1: "<", 2: ">"}.get(encoding)
    if endian is None:
        raise ValueError(f"unsupported ELF encoding {encoding}")

    if elf_class == 2:
        header_format = f"{endian}HHIQQQIHHHHHH"
        program_format = f"{endian}IIQQQQQQ"
        offset_index, entry_size_index, count_index = 4, 8, 9
        type_index, file_offset_index, virtual_address_index, align_index = (
            0,
            2,
            3,
            7,
        )
    elif elf_class == 1:
        header_format = f"{endian}HHIIIIIHHHHHH"
        program_format = f"{endian}IIIIIIII"
        offset_index, entry_size_index, count_index = 4, 8, 9
        type_index, file_offset_index, virtual_address_index, align_index = (
            0,
            1,
            2,
            7,
        )
    else:
        raise ValueError(f"unsupported ELF class {elf_class}")

    header_size = struct.calcsize(header_format)
    if len(data) < 16 + header_size:
        raise ValueError("truncated ELF header")
    header = struct.unpack_from(header_format, data, 16)
    program_offset = header[offset_index]
    program_entry_size = header[entry_size_index]
    program_count = header[count_index]
    expected_entry_size = struct.calcsize(program_format)
    if program_entry_size < expected_entry_size:
        raise ValueError("truncated program-header entries")

    alignments: list[int] = []
    for index in range(program_count):
        offset = program_offset + index * program_entry_size
        if offset + program_entry_size > len(data):
            raise ValueError("truncated program-header table")
        entry = struct.unpack_from(program_format, data, offset)
        if entry[type_index] == PT_LOAD:
            alignment = entry[align_index]
            if alignment > 1 and alignment & (alignment - 1):
                raise ValueError("invalid LOAD alignment")
            if alignment > 1 and (
                entry[virtual_address_index] - entry[file_offset_index]
            ) % alignment:
                raise ValueError("LOAD offset and virtual address are incongruent")
            alignments.append(alignment)
    if not alignments:
        raise ValueError("ELF has no LOAD segments")
    return alignments


def inspect_archive(
    archive_path: Path, required_alignment: int = REQUIRED_ALIGNMENT
) -> dict[str, object]:
    entries: list[dict[str, object]] = []
    excluded_elf: list[dict[str, str]] = []
    non_elf: list[str] = []
    invalid_installable: list[dict[str, str]] = []
    parse_errors: list[dict[str, object]] = []

    with zipfile.ZipFile(archive_path) as archive:
        for info in sorted(archive.infolist(), key=lambda item: item.filename):
            if info.is_dir():
                continue
            installable = bool(INSTALLABLE_NATIVE_PATH.fullmatch(info.filename))
            with archive.open(info) as source:
                prefix = source.read(4)
                if prefix != b"\x7fELF":
                    if info.filename.endswith(".so"):
                        non_elf.append(info.filename)
                    if installable:
                        invalid_installable.append(
                            {
                                "path": info.filename,
                                "reason": "installable native library is not ELF",
                            }
                        )
                    continue
                data = prefix + source.read()
            try:
                alignments = _load_alignments(data)
            except ValueError as error:
                parse_errors.append(
                    {
                        "path": info.filename,
                        "error": str(error),
                        "installable": installable,
                    }
                )
                continue
            entry = {
                "path": info.filename,
                "load_alignments": alignments,
                "min_load_alignment": min(alignments),
                "size": info.file_size,
            }
            if installable:
                entries.append(entry)
            else:
                excluded_elf.append(
                    {
                        "path": info.filename,
                        "reason": (
                            "not an installable AAB native-library entry "
                            "(<module>/lib/<abi>/*.so)"
                        ),
                    }
                )

    violations = [
        entry
        for entry in entries
        if entry["min_load_alignment"] < required_alignment
    ]
    return {
        "archive": str(archive_path),
        "required_alignment": required_alignment,
        "elf_inventory_count": len(entries) + len(excluded_elf),
        "elf_count": len(entries),
        "entries": entries,
        "violations": violations,
        "excluded_elf": excluded_elf,
        "non_elf": non_elf,
        "invalid_installable": invalid_installable,
        "parse_errors": parse_errors,
        "accepted": (
            bool(entries)
            and not violations
            and not invalid_installable
            and not any(bool(error["installable"]) for error in parse_errors)
        ),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="Android App Bundle (.aab)")
    parser.add_argument(
        "--json-output", type=Path, help="also write the complete report to this path"
    )
    arguments = parser.parse_args(argv)

    try:
        report = inspect_archive(arguments.archive)
    except (FileNotFoundError, OSError, zipfile.BadZipFile) as error:
        parser.error(str(error))

    rendered = json.dumps(report, indent=2, sort_keys=True)
    print(rendered)
    if arguments.json_output:
        arguments.json_output.write_text(rendered + "\n", encoding="utf-8")
    return 0 if report["accepted"] else 1


if __name__ == "__main__":
    sys.exit(main())
