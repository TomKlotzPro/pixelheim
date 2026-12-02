"""Tests for the playtest workflow (.claude/workflows/pixelheim-playtest.js,
PIX-581): a run whose players all return nothing stops after the Play
phase, before triage and lessons. On 2026-12-01 all five hit the usage limit
within minutes, and the run went on over nothing.

The script runs in node with its tools stubbed: the build returns, each
player returns what the test says.

    python3 -m unittest discover -s godot/tools -p 'test_*.py'
"""
import json
import os
import shutil
import subprocess
import unittest

WORKFLOW = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".claude", "workflows", "pixelheim-playtest.js")

# Runs the workflow's body with stubbed tools; prints its result and the
# labels of the agents it asked, in order.
RUN = """
const fs = require('fs')
const [path, answers] = process.argv.slice(1)
const body = fs.readFileSync(path, 'utf8').replace('export const meta', 'const meta')
const AsyncFunction = (async () => {}).constructor
const labels = []
const agent = async (prompt, opts) => {
  labels.push(opts.label)
  if (opts.label === 'build the web export') return { ok: true, head: 'abcd1234', version: '0.421.0', export: '/web', python: '/py', note: '' }
  return JSON.parse(answers)[opts.label] || null
}
const parallel = (thunks) => Promise.all(thunks.map((thunk) => thunk()))
new AsyncFunction('args', 'agent', 'parallel', 'phase', 'log', body)({ run: 'test', players: ['newcomer', 'menus'] }, agent, parallel, () => {}, () => {})
  .then((out) => console.log(JSON.stringify({ out, labels })))
"""


def run(answers):
    done = subprocess.run(["node", "-e", RUN, WORKFLOW, json.dumps(answers)], capture_output=True, text=True, check=True)
    return json.loads(done.stdout)


@unittest.skipUnless(shutil.which("node"), "no node to run the workflow in")
class EmptyRunTest(unittest.TestCase):
    def test_no_player_returned_stops_before_triage(self):
        got = run({})
        self.assertEqual(got["out"]["error"], "no player returned: check their transcripts for a usage limit")
        self.assertEqual(got["labels"], ["build the web export", "newcomer (fable)", "menus (fable)"])
        self.assertIn("a usage limit?", got["out"]["reports"][0]["summary"])

    def test_one_player_returned_goes_on_to_the_lessons(self):
        report = {"looks": 70, "reached": "the dawn", "summary": "fine", "findings": []}
        got = run({"menus (fable)": report})
        self.assertNotIn("error", got["out"])
        self.assertEqual(got["labels"][-1], "lessons")


if __name__ == "__main__":
    unittest.main()
