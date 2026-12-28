"""Run with: python3 -m unittest"""

import tempfile
import unittest
from pathlib import Path

import board
import logbook


class LogbookTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)

    def test_entries_survive_reopening_the_file(self):
        logbook.FileLog(self.folder).add("Ada", "Left port")
        log = logbook.FileLog(self.folder)
        self.assertEqual([entry[1:] for entry in log.entries()], [("Ada", "Left port")])

    def test_newest_entry_comes_first(self):
        log = logbook.FileLog(self.folder)
        log.add("Ada", "first")
        log.add("Bob", "second")
        self.assertEqual([entry[2] for entry in log.entries()], ["second", "first"])

    def test_summary_of_an_empty_log(self):
        summary = logbook.FileLog(self.folder).summary()
        self.assertEqual(summary, {"storage": "sqlite", "entries": 0, "oldest_entry": None})

    def test_a_folder_that_cannot_be_created_is_reported(self):
        blocker = self.folder / "file"
        blocker.write_text("not a folder")
        with self.assertRaises(logbook.Unavailable):
            logbook.FileLog(blocker / "data")

    def test_entries_are_escaped_on_the_page(self):
        page = board.render_log([("2026-01-01T00:00:00Z", "<Ada>", "a & b")])
        self.assertIn("&lt;Ada&gt;", page)
        self.assertIn("a &amp; b", page)


if __name__ == "__main__":
    unittest.main()
