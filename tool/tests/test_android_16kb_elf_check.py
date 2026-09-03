import importlib.util
import struct
import tempfile
import unittest
import zipfile
from pathlib import Path


SCRIPT = Path(__file__).parents[1] / "android_16kb_elf_check.py"


def _load_checker():
    spec = importlib.util.spec_from_file_location("android_16kb_elf_check", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    assert spec.loader is not None
    spec.loader.exec_module(module)
    return module


def _elf64_with_load_alignment(
    alignment: int,
    *,
    program_entry_size: int = 56,
    file_offset: int = 0,
    virtual_address: int = 0,
) -> bytes:
    ident = b"\x7fELF" + bytes([2, 1, 1, 0]) + bytes(8)
    header = struct.pack(
        "<HHIQQQIHHHHHH",
        3,
        183,
        1,
        0,
        64,
        0,
        0,
        64,
        program_entry_size,
        1,
        0,
        0,
        0,
    )
    load_header = struct.pack(
        "<IIQQQQQQ",
        1,
        5,
        file_offset,
        virtual_address,
        0,
        0,
        0,
        alignment,
    )
    return ident + header + load_header


def _elf32_with_load_alignment(alignment: int) -> bytes:
    ident = b"\x7fELF" + bytes([1, 1, 1, 0]) + bytes(8)
    header = struct.pack(
        "<HHIIIIIHHHHHH",
        3,
        164,
        1,
        0,
        52,
        0,
        0,
        52,
        32,
        1,
        0,
        0,
        0,
    )
    load_header = struct.pack("<IIIIIIII", 1, 0, 0, 0, 0, 0, 5, alignment)
    return ident + header + load_header


class Android16KbElfCheckTest(unittest.TestCase):
    def test_reports_under_aligned_elf_from_aab(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libbad.so",
                    _elf64_with_load_alignment(4096),
                )

            report = checker.inspect_archive(aab)

        self.assertEqual(report["elf_count"], 1)
        self.assertEqual(report["violations"][0]["min_load_alignment"], 4096)

    def test_accepts_16kb_aligned_elf_and_records_non_elf_so(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libgood.so",
                    _elf64_with_load_alignment(16384),
                )
                archive.writestr("base/assets/not-an-elf.so", b"metadata")

            report = checker.inspect_archive(aab)

        self.assertEqual(report["violations"], [])
        self.assertEqual(report["non_elf"], ["base/assets/not-an-elf.so"])

    def test_inventories_but_excludes_debug_symbol_elf(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libgood.so",
                    _elf64_with_load_alignment(16384),
                )
                archive.writestr(
                    "BUNDLE-METADATA/debug/arm64-v8a/libbad.so.sym",
                    _elf64_with_load_alignment(4096),
                )

            report = checker.inspect_archive(aab)

        self.assertTrue(report["accepted"])
        self.assertEqual(report["elf_inventory_count"], 2)
        self.assertEqual(
            report["excluded_elf"][0]["path"],
            "BUNDLE-METADATA/debug/arm64-v8a/libbad.so.sym",
        )

    def test_rejects_installable_non_elf_so(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libgood.so",
                    _elf64_with_load_alignment(16384),
                )
                archive.writestr(
                    "base/lib/arm64-v8a/libcorrupt.so",
                    b"not an ELF binary",
                )

            report = checker.inspect_archive(aab)

        self.assertFalse(report["accepted"])
        self.assertEqual(
            report["invalid_installable"],
            [
                {
                    "path": "base/lib/arm64-v8a/libcorrupt.so",
                    "reason": "installable native library is not ELF",
                }
            ],
        )

    def test_parses_elf32_load_alignment(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libdsp.so",
                    _elf32_with_load_alignment(4096),
                )

            report = checker.inspect_archive(aab)

        self.assertFalse(report["accepted"])
        self.assertEqual(report["violations"][0]["load_alignments"], [4096])

    def test_rejects_non_power_of_two_load_alignment(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libinvalid.so",
                    _elf64_with_load_alignment(24576),
                )

            report = checker.inspect_archive(aab)

        self.assertFalse(report["accepted"])
        self.assertEqual(report["parse_errors"][0]["error"], "invalid LOAD alignment")

    def test_rejects_truncated_declared_program_header_entry(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libtruncated.so",
                    _elf64_with_load_alignment(16384, program_entry_size=64),
                )

            report = checker.inspect_archive(aab)

        self.assertFalse(report["accepted"])
        self.assertEqual(
            report["parse_errors"][0]["error"], "truncated program-header table"
        )

    def test_rejects_incongruent_load_offset_and_virtual_address(self):
        checker = _load_checker()
        with tempfile.TemporaryDirectory() as directory:
            aab = Path(directory) / "candidate.aab"
            with zipfile.ZipFile(aab, "w") as archive:
                archive.writestr(
                    "base/lib/arm64-v8a/libincongruent.so",
                    _elf64_with_load_alignment(
                        16384,
                        file_offset=4096,
                        virtual_address=0,
                    ),
                )

            report = checker.inspect_archive(aab)

        self.assertFalse(report["accepted"])
        self.assertEqual(
            report["parse_errors"][0]["error"],
            "LOAD offset and virtual address are incongruent",
        )


if __name__ == "__main__":
    unittest.main()
