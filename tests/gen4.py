"""Exercise whole-game boundaries and the pinned Gen4 split without a GPU."""

import io
import runpy
import tempfile
import unittest

split = runpy.run_path("prepare-gen4.py")["split"]


def game(number):
    # An unaligned run of zeroes begins inside the final move.
    return number.to_bytes(32, "little") + b"\x01\0\0\0" + bytes(4)


class SplitTest(unittest.TestCase):
    def setUp(self):
        split.__globals__.update(GAMES=3, POSITIONS=3)
        self.train = io.BytesIO()
        self.validation = io.BytesIO()

    def process(self, data):
        with tempfile.TemporaryFile() as source:
            source.write(data)
            source.flush()
            return split(source, self.train, self.validation)

    def test_whole_games_and_duplicates(self):
        self.assertEqual(self.process(game(53) + game(1) + game(53)), [1, 2])
        self.assertEqual(self.train.getvalue(), game(1))
        self.assertEqual(self.validation.getvalue(), game(53) * 2)

    def test_missing_terminator(self):
        with self.assertRaisesRegex(SystemExit, "truncated"):
            self.process(game(53) + game(1) + game(2)[:-1])

    def test_wrong_counts(self):
        with self.assertRaisesRegex(SystemExit, "counts"):
            self.process(game(53) + game(1))


if __name__ == "__main__":
    unittest.main()
