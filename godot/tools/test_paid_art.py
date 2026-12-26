"""paid_art.sh's git check (PIX-558): a file staged under a paid folder, or a
paid file's bytes staged under another name, fails it. Run against a copy of
the index, so nothing is staged for real.

    python3 -m unittest godot/tools/test_paid_art.py
"""
import os
import shutil
import subprocess
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
EMPTY = "e69de29bb2d1d6434b8b29ae775ad8c2e48c5391"  # the empty blob


def git(*args, **more):
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, check=True, **more).stdout.strip()


class PaidArtCheckTest(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.folder)
        index = os.path.join(self.folder, "index")
        shutil.copy(git("rev-parse", "--path-format=absolute", "--git-path", "index"), index)
        self.env = {**os.environ, "GIT_INDEX_FILE": index}

    def stage(self, blob, path):
        # The entry alone: the blob is never written to the repository.
        git("update-index", "--add", "--cacheinfo", "100644,%s,%s" % (blob, path), env=self.env)

    def check(self):
        return subprocess.run(["bash", os.path.join(HERE, "paid_art.sh"), "--check"],
                              env=self.env, capture_output=True, text=True)

    def test_a_clean_index_passes(self):
        done = self.check()
        self.assertEqual(done.returncode, 0, done.stderr)

    def test_a_file_staged_under_a_paid_folder_fails(self):
        self.stage(EMPTY, "godot/assets/audio/paid/test.wav")
        done = self.check()
        self.assertEqual(done.returncode, 1)
        self.assertIn("paid art is staged or tracked", done.stderr)
        self.assertNotIn("isn't git-ignored", done.stderr, "the folder is ignored: only the staged file is wrong")

    def test_a_paid_files_bytes_under_another_name_fail(self):
        paid = os.path.join(ROOT, "godot", "assets", "puny", "medieval", "punyworld-atlas.png")
        if not os.path.exists(paid):
            self.skipTest("the paid packs aren't installed here")
        self.stage(git("hash-object", paid), "godot/assets/town-test.png")
        done = self.check()
        self.assertEqual(done.returncode, 1)
        self.assertIn("a staged or tracked file is a copy of paid art", done.stderr)
        self.assertIn("godot/assets/town-test.png", done.stderr)


if __name__ == "__main__":
    unittest.main()
