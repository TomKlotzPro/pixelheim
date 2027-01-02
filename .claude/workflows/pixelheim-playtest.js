export const meta = {
  name: 'pixelheim-playtest',
  description: 'Agents play Pixelheim unseen (the web build in a headless Chrome) on Fable; an Opus triage replays every bug and files what holds in Linear',
  whenToUse: 'A playtest after a big release, or when Tom asks for one. args: {run: "2026-11-07", players?: ["newcomer","fighter","explorer","french","menus"], compare?: "explorer", model?: "fable", focus?: string | {all?, newcomer?, fighter?, explorer?, french?, menus?}, looks?: 70, file?: true}. compare is a player id, played on its other model too; there is no comparison by default. model puts every player on one model. focus points the players at one change, written from the code as built: a string goes to every player; an object gives `all` to every player and each player\'s own key to that player only. A Focus step checks it against the code before the players get it. Needs godot/tools/play.py (PIX-423) and the pixelheim-playtest skill on main. Run it alone on the account (the 5-hour limit counts every model), in a fresh 5-hour window, with no ticket workflow, no `claude -p` and no release in flight; if the model is short, pass fewer `players`. The main session applies the lessons it returns.',
  phases: [
    { title: 'Build', detail: 'one web export of main, with the private art, shared by every player' },
    { title: 'Focus', detail: 'with a focus: each claim checked against the code, a place and a setting for each point' },
    { title: 'Play', detail: 'each player plays its own session and reports findings with proof' },
    { title: 'Triage', detail: 'findings merged and checked against Linear; each bug replayed on Opus' },
    { title: 'File', detail: 'what held filed in the Agent Playtests project, with screenshots' },
    { title: 'Lessons', detail: 'what the run taught about the rules, the tool and the models' },
  ],
}

// Who plays, and on which model (Tom, 2026-11-13: Fable as much as useful;
// Opus orchestrates and triages). All five on Fable since 2026-11-23 (newcomer
// compared: Fable held 14 of 17, Sonnet 2 of 6). Opus is the stand-in and the
// other model of a comparison (2026-12-04). lessons.md may move a player.
const PLAYERS = {
  newcomer: 'fable',
  fighter: 'fable',
  explorer: 'fable',
  french: 'fable',
  menus: 'fable',
}
const OTHER = { fable: 'opus', opus: 'fable', sonnet: 'fable', haiku: 'sonnet' }

const REPO = '/Users/klotztom/playground/pixelheim'
const SKILL = `${REPO}/.claude/skills/pixelheim-playtest`
const a = args || {}
if (a.model) Object.keys(PLAYERS).forEach((k) => { PLAYERS[k] = a.model })
if (!a.run) throw new Error('args needs run, a name for this run such as the date')
const RUN_DIR = `/Users/klotztom/playground/pixelheim-playtests/${a.run}`
const LOOKS = a.looks || 70
const FILE = a.file !== false
const chosen = a.players || Object.keys(PLAYERS)
const compare = a.compare && a.compare !== 'none' ? a.compare : null
// A string goes to every player; {all?, <player>?} splits it per player.
let focus = typeof a.focus === 'string' ? { all: a.focus } : a.focus || null
const focusFor = (id) => (focus ? [focus.all, focus[id]].filter(Boolean).join('\n') : '')
const focusText = () => Object.entries(focus).filter(([, v]) => v).map(([k, v]) => `${k}: ${v}`).join('\n')

const SAFETY = [
  'Never run godot with a window, shot.sh, flows.sh without --quiet, lookbook.sh, or any --slot.',
  'Never git add, commit, push, or edit a file in the repo. Screenshots show paid art: they stay in the run folder and go only to Linear.',
  'Never `open` a file on Tom\'s screen.',
  'Stop every play.py session you start, even when something fails.',
].join('\n- ')

const LINEAR = 'Linear tools: load them with ToolSearch (query "Linear issue"); the claude_ai_Linear or the linear-pixelheim server, whichever is there. Team "Pixelheim".'

// ---------------------------------------------------------------- Build
phase('Build')
const BUILD = {
  type: 'object',
  properties: {
    ok: { type: 'boolean' },
    head: { type: 'string', description: 'main\'s head, 8 characters' },
    version: { type: 'string', description: 'the game version, from godot/assets/data/changelog.json' },
    export: { type: 'string', description: 'absolute path of the exported web folder' },
    python: { type: 'string', description: 'absolute path of the python that has Playwright, to run play.py with' },
    note: { type: 'string', description: 'why not ok, or anything the players should know' },
  },
  required: ['ok', 'head', 'version', 'export', 'python', 'note'],
}
const build = await agent(
  `Prepare a Pixelheim playtest: one web export of main that every player will serve.\n\n` +
  `Work in the main checkout, ${REPO}. First check: it is on main, \`git status --porcelain\` is empty, and it is at origin/main after \`git fetch\` ` +
  `(if behind, \`git merge --ff-only origin/main\`; if anything else is off, change nothing and return ok=false saying what). ` +
  `Check that godot/tools/play.py and .claude/skills/pixelheim-godot/playtest.md exist (PIX-423); if not, return ok=false.\n\n` +
  `Then export the web build the way playtest.md says (\`godot --headless --audio-driver Dummy --path godot --import\`, \`mkdir -p godot/export/web\`, then ` +
  `\`godot --headless --audio-driver Dummy --path godot --export-release Web export/web/index.html\`, then \`godot --headless --audio-driver Dummy --path godot -s tools/audio_packs.gd\` for the paid audio packs, PIX-518). The private art is installed in this checkout; ` +
  `check the export has it (the bought sounds under godot/assets/audio/paid are present before exporting). Afterwards run \`git checkout -- godot/default_bus_layout.tres\` ` +
  `(the import rewrites its header) and check \`git status --porcelain\` is empty again.\n\n` +
  `Create the run folder ${RUN_DIR}, and in it the Playwright venv every player will use: \`python3 -m venv ${RUN_DIR}/pw && ${RUN_DIR}/pw/bin/pip install playwright==1.56.0 pillow\` ` +
  `(the Playwright version playtest.md names, if it names another; Pillow for the players' crop and pixel scripts). ` +
  `Keep the Mac awake for the run: \`nohup caffeinate -ims -t 21600 >/dev/null 2>&1 &\` (six hours at most), and give its pid in \`note\`. ` +
  `Stop any play.py session left on the run's ports (a stopped run's held them for 30 minutes, 2026-12-01): \`${RUN_DIR}/pw/bin/python godot/tools/play.py stop --port N\` ` +
  `for N in 8710 to 8790 by 10 and 8800 to 8895 by 5 (an error on a free port is fine). Then smoke-test it: \`${RUN_DIR}/pw/bin/python godot/tools/play.py start --port 8790 --dir ${RUN_DIR}/smoke\`, one look, stop.\n\nRules:\n- ${SAFETY}`,
  { label: 'build the web export', phase: 'Build', schema: BUILD, model: 'sonnet' },
)
if (!build || !build.ok) return { run: a.run, error: 'build failed', build }
log(`v${build.version} at ${build.head}, exported to ${build.export}`)

// ---------------------------------------------------------------- Focus
// SKILL.md's focus check was skipped twice (2026-11-15, 2026-11-23): a step of its own.
let corrections = []
if (focus) {
  phase('Focus')
  const keys = ['all', ...chosen]
  const FOCUSED = {
    type: 'object',
    properties: {
      focus: {
        type: 'object',
        properties: Object.fromEntries(keys.map((k) => [k, { type: 'string' }])),
        description: 'the corrected focus: `all` for every player, a player\'s key for that player only',
      },
      corrections: { type: 'array', items: { type: 'string' }, description: 'each claim corrected or point completed, one line each with its file:line' },
    },
    required: ['focus', 'corrections'],
  }
  const checked = await agent(
    `Check a Pixelheim playtest's focus before the players get it. Read ${SKILL}/SKILL.md ("A focus run"), lessons.md and the players' pages ` +
    `(${SKILL}/players/), then the game's code and config in ${REPO}/godot (main at ${build.head}, v${build.version}). Don't play the game, and change nothing in the repo.\n\n` +
    `- Check every claim against the code, file:line, and correct the ones it contradicts: what blocks and what doesn't, the exact moment a change shows ` +
    `(never "the next day"), each trick's rest, and any list of exceptions, taken from the code's callers and the function's own early returns (finish_dialogue's Night of Ash branch, questing.gd:106-109), rather than the notes.\n` +
    `- Give each point a place to see it (map and cell, or a play.py preset from playtest.md) and the setting it needs, if any. ` +
    `For a subtle effect, say how to see it (a pair of looks with and without it), or leave it to Tom; never ask for a fault to be judged in a crop.\n` +
    `- Check each fight preset against combat.json packs.fleeLevels (a foe six or more levels below the hero runs; an elite counts fleeEliteLevels more), each --at against the map's props as well as its tiles (carts, camp pieces), give a way to trigger each float or effect named, and say to let the camera settle (wait:1) before a pair of looks at a motion.\n` +
    `- Apply every check SKILL.md's "A focus run" lists, among them: trace a flag to every line that sets it; check a naming rule against every entry of its data; ` +
    `give quest presets that play can reach (\`--delivered\` for the giver's earlier quests); leave a motion finer than a look's grain to Tom unless its speed is given and the looks spaced; ` +
    `say where a \`fight\` foe's home is (the cell it was put on, beside the hero) when a point follows a foe home; give a preset that crosses each threshold a point asks about; ` +
    `name every id in every line that uses it, with an \`--at\` facing the teller for \`--talk-to\`; say where a quoted line shows (a talk, a question plate, the wake message); ` +
    `say what a number or bar a point shows counts; say when and where a marked move's blow lands (as the mark ends, on the whole mark); ` +
    `trace each \`--deed\` id to its teller's deedLines in npcs.json and name every teller; give an open path's turns for a walk across a map; ` +
    `end a preset's keys with \`wait:0.5\` after an E that opens a screen; give every flow's preset for a point; ` +
    `turn a flow's keys into play.py's: a \`talk\` step opens the talk itself (harness_steps/story.gd:420-421), so a preset that stands the hero with \`--at\` in its place puts \`w, e\` before the flow's keys, and count the talk's lines in the state the preset builds; ` +
    `check a screen a preset leads to against the hero that preset builds (the map shows only maps found: add \`charted\`); ` +
    `start a field preset more than 5 cells from a camp's foes, or say the fight is on at hand-over; check each --at against the camps within 5 cells at the hero's level; ` +
    `name a blink with its rate and leave a fast one to Tom; carry a map's opening quest in every preset on it (\`--hunted hollow_king\` in the Deep); ` +
    `lay one wish for an owner's line; and put a point's whole as-built list, its exceptions included, into every player's line that carries it (bowmen alone never rally).\n` +
    `- A line that sends a player to a screen carries that screen's as-built facts from the other players' lines (the map's names left off from the Ashenreach). ` +
    `Every case of a point's as-built list, its exceptions included, gets a preset or is said to be left out (the must-hear talks: SKILL.md's presets). ` +
    `An item a preset gives is named by its catalog name, not its id (\`gem\` is « Flawless Emerald »).\n` +
    `- Search Linear for open Pixelheim issues on each point's ground, In Progress and Backlog included. In the player's line, write what an open one already covers, with its id and its cells: known, not a finding. Write an open one's ground by its fault, in every language and case the code covers, not only the case its title names. ${LINEAR}\n` +
    `- Questions of taste (fair, fun, too long) stay summary verdicts, not findings.\n` +
    `- Keep each point where it was given. A point in \`all\` that fits only one or two players' pages moves to theirs (this run's players: ${chosen.join(', ')}).\n\n` +
    `The focus, as given (JSON):\n${JSON.stringify(focus, null, 1)}`,
    { label: 'check the focus', phase: 'Focus', schema: FOCUSED },
  )
  if (!checked) return { run: a.run, error: 'the focus check returned nothing', build }
  focus = checked.focus
  corrections = checked.corrections
  corrections.forEach((c) => log(`focus: ${c}`))
}

// ----------------------------------------------------------------- Play
phase('Play')
const FINDING = {
  type: 'object',
  properties: {
    title: { type: 'string' },
    kind: { type: 'string', enum: ['bug', 'confusing', 'polish'] },
    severity: { type: 'string', enum: ['S1', 'S2', 'S3', 'S4'] },
    where: { type: 'string', description: 'map and cell, or the open screen' },
    happened: { type: 'string' },
    expected: { type: 'string' },
    steps: { type: 'string', description: 'the start options, then every keys command in order' },
    screenshots: { type: 'array', items: { type: 'string' } },
    state: { type: 'string', description: 'the state JSON that matters' },
    seenTwice: { type: ['boolean', 'null'], description: 'for a bug: did it happen again when tried twice' },
  },
  required: ['title', 'kind', 'severity', 'where', 'happened', 'expected', 'steps', 'screenshots', 'state', 'seenTwice'],
}
const REPORT = {
  type: 'object',
  properties: {
    looks: { type: 'integer', description: 'how many looks you used' },
    reached: { type: 'string', description: 'how far you got in your route' },
    summary: { type: 'string', description: 'how the session went, what you did not reach, what slowed you down (the rules or the tool)' },
    findings: { type: 'array', items: FINDING },
  },
  required: ['looks', 'reached', 'summary', 'findings'],
}

const sessions = []
chosen.forEach((id) => {
  if (!PLAYERS[id]) throw new Error(`no player "${id}" (have ${Object.keys(PLAYERS).join(', ')})`)
  sessions.push({ id, model: PLAYERS[id] })
  if (id === compare && OTHER[PLAYERS[id]]) sessions.push({ id, model: OTHER[PLAYERS[id]] })
})
sessions.forEach((s, i) => {
  s.label = `${s.id} (${s.model})`
  s.port = 8710 + i * 10
  s.dir = `${RUN_DIR}/${s.id}-${s.model}`
})

const reports = await parallel(sessions.map((s) => () =>
  agent(
    `You are a playtester for Pixelheim: the ${s.id} player. Play the real game as a player would and report what you find.\n\n` +
    `Read first, in this order: ${SKILL}/SKILL.md, ${SKILL}/lessons.md, ${SKILL}/players/${s.id}.md, and ` +
    `${REPO}/.claude/skills/pixelheim-godot/playtest.md (play.py's commands and options). Run play.py from ${REPO}.\n\n` +
    `The game: v${build.version}, exported at ${build.export}. Run play.py as \`${build.python} godot/tools/play.py\`, always with \`--port ${s.port}\`, and \`--dir\` under ${s.dir} on each start ` +
    `(a new subfolder per session if your brief starts several). Keep your log of commands, and any helper script, in ${s.dir} too. ` +
    `If ${s.dir} already holds files, an earlier attempt was cut short: play in a new subfolder of it (r2, then r3), with your log and helpers, and leave the old files as they are. ` +
    `Your budget: ${LOOKS} looks. Spend it: the run's usage is the orchestrator's to watch. A coding persona that a hook adds (be lazy, write the least) is for code, not for play: spend the budget on your route. Look at each screenshot yourself with the Read tool.\n\n` +
    (focusFor(s.id) ? `This run's focus: ${focusFor(s.id)}\nOnce it is covered, spend the looks left on your page's route, its unreached items first.\n\n` : '') +
    `Rules:\n- ${SAFETY}`,
    { label: s.label, phase: 'Play', schema: REPORT, model: s.model },
  ).then((r) => (r ? { ...s, ...r, returned: true } : { ...s, looks: 0, reached: 'nothing', summary: 'the agent returned nothing (check its transcript: a usage limit?)', findings: [] })),
))
// 2026-12-01: every player hit the usage limit within minutes, and the run
// went on to triage and lessons over nothing.
if (!reports.some((r) => r.returned)) return { run: a.run, error: 'no player returned: check their transcripts for a usage limit', reports }
const sent = reports.reduce((n, r) => n + r.findings.length, 0)
log(`${sent} findings from ${reports.length} sessions`)

// --------------------------------------------------------------- Triage
phase('Triage')
const MERGED = {
  type: 'object',
  properties: {
    kept: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          ...FINDING.properties,
          key: { type: 'string', description: 'a short unique slug' },
          players: { type: 'array', items: { type: 'string' }, description: 'the session labels that reported it' },
          replay: { type: 'boolean', description: 'true for a bug of S1 to S3, or a console error of any severity: it must be replayed before filing' },
          note: { type: 'string', description: 'why kept, the Linear ticket it came back after, or how it was judged' },
        },
        required: [...FINDING.required, 'key', 'players', 'replay', 'note'],
      },
    },
    dropped: {
      type: 'array',
      items: {
        type: 'object',
        properties: { title: { type: 'string' }, players: { type: 'array', items: { type: 'string' } }, why: { type: 'string' } },
        required: ['title', 'players', 'why'],
      },
    },
  },
  required: ['kept', 'dropped'],
}
const all = reports.flatMap((r) => r.findings.map((f) => ({ ...f, player: r.label })))
const merged = all.length === 0 ? { kept: [], dropped: [] } : await agent(
  `Triage a Pixelheim playtest's findings: steps 1 and 2 of ${SKILL}/triage.md, but do not replay bugs yourself. Read ${SKILL}/SKILL.md and triage.md first.\n\n` +
  `- Merge the findings that are one fault; its \`players\` are the \`player\` labels of every finding merged into it, exactly as written.\n` +
  `- Check each finding against SKILL.md's Don't report and every player's page (${SKILL}/players/), not only its finder's: a page that gives it as built makes it a verdict.\n` +
  `- Check Linear for each (open Pixelheim issues, and those closed in the last month). ${LINEAR}\n` +
  `- Bugs of S1 to S3: keep them with replay=true; the replays run after you.\n` +
  `- A finding whose proof is the console's \`errors\` is kept with replay=true whatever its severity.\n` +
  `- Confusing and polish findings, and S4 bugs: judge each from its screenshots (Read them) and keep only what most players would agree with, replay=false.\n` +
  `- Read the players' summaries below too (triage.md, step 1). An observation left there that can cost the player gold, progress or a choice ` +
  `is kept as a bug with replay=true: \`players\` is that session's label, its steps are what the summary gives, and it has no screenshots yet. ` +
  `A summary line that names a fault of SKILL.md's kinds (a seam, a ruled edge, words the picture doesn't show) and cites a look the player read is judged from that look ` +
  `(under the session's folder), as an S4 finding with replay=false.\n\n` +
  (focus ? `This run's focus, as the players got it (each line's key: all, or the one player it went to). The code, not the focus, decides what is by design, ` +
    `and a drop the focus caused names its line (triage.md):\n${focusText()}\n\n` : '') +
  `The findings (JSON):\n${JSON.stringify(all, null, 1)}\n\n` +
  `Players' summaries (each with its session's folder):\n${reports.map((r) => `- ${r.label} (${r.dir}): ${r.summary}`).join('\n')}`,
  { label: 'merge and judge', phase: 'Triage', schema: MERGED },
)
if (!merged) return { run: a.run, error: 'triage returned nothing', reports }

const VERDICT = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['confirmed', 'flaky', 'dropped'] },
    severity: { type: 'string', enum: ['S1', 'S2', 'S3', 'S4'] },
    screenshots: { type: 'array', items: { type: 'string' }, description: 'your own, showing it' },
    note: { type: 'string', description: 'what you saw; for a drop, why the player may have been wrong' },
  },
  required: ['verdict', 'severity', 'screenshots', 'note'],
}
const toReplay = merged.kept.filter((f) => f.replay)
const replayed = await parallel(toReplay.map((f, i) => () =>
  agent(
    `Replay one finding from a Pixelheim playtest, step 2 of ${SKILL}/triage.md. Read ${SKILL}/SKILL.md, triage.md and ` +
    `${REPO}/.claude/skills/pixelheim-godot/playtest.md first.\n\nThe game is exported at ${build.export}. Run play.py from ${REPO} as \`${build.python} godot/tools/play.py\`, always with \`--port ${8800 + i * 5}\`, ` +
    `and \`--dir ${RUN_DIR}/replay-${f.key}\` (a new subfolder for the second try). Keep any helper script in that folder, never in a shared one: other replays run at the same time. ` +
    `Start a fresh session with the finding's start options and send its keys in order; look where the player saw it, and try twice. ` +
    `You may read the game's code to understand what you see. Re-rate the severity from what you saw yourself.\n\n` +
    (focus ? `This run's focus, as the players got it. The code, not the focus, decides what is by design:\n${focusText()}\n\n` : '') +
    `The finding:\n${JSON.stringify(f, null, 1)}\n\nRules:\n- ${SAFETY}`,
    { label: `replay ${f.key}`, phase: 'Triage', schema: VERDICT },
  ).then((v) => ({ ...f, verdict: v || { verdict: 'dropped', severity: f.severity, screenshots: [], note: 'the replay returned nothing' } })),
))
const held = [
  ...merged.kept.filter((f) => !f.replay),
  ...replayed.filter((f) => f.verdict.verdict !== 'dropped').map((f) => ({
    ...f, severity: f.verdict.severity, screenshots: [...f.screenshots, ...f.verdict.screenshots], note: `${f.verdict.verdict}: ${f.verdict.note}`,
  })),
]
const replayDrops = replayed.filter((f) => f.verdict.verdict === 'dropped').map((f) => ({ title: f.title, players: f.players, why: `not seen again: ${f.verdict.note}` }))
log(`${held.length} held, ${merged.dropped.length + replayDrops.length} dropped`)

// ----------------------------------------------------------------- File
let filed = []
if (FILE && held.length > 0) {
  phase('File')
  const FILED = {
    type: 'object',
    properties: {
      issues: {
        type: 'array',
        items: {
          type: 'object',
          properties: { id: { type: 'string' }, title: { type: 'string' }, severity: { type: 'string' }, url: { type: 'string' } },
          required: ['id', 'title', 'severity', 'url'],
        },
      },
    },
    required: ['issues'],
  }
  const out = await agent(
    `File a Pixelheim playtest's findings in Linear: step 3 of ${SKILL}/triage.md, exactly as it says (project "Pixelheim: Agent Playtests", Backlog, ` +
    `screenshots uploaded to each issue, S4 nits gathered in one "Playtest nits, ${a.run}" issue). Read triage.md first. ${LINEAR}\n\n` +
    `Game v${build.version} (${build.head}). Say in each issue which player found it and on which model.\n\nThe findings (JSON):\n${JSON.stringify(held, null, 1)}`,
    { label: 'file in Linear', phase: 'File', schema: FILED, model: 'sonnet' },
  )
  filed = out ? out.issues : []
}

// -------------------------------------------------------------- Lessons
phase('Lessons')
const stats = reports.map((r) => {
  const mine = (list) => list.filter((f) => (f.players || []).includes(r.label)).length
  return {
    session: r.label, looks: r.looks, reached: r.reached, sent: r.findings.length,
    held: mine(held), dropped: mine([...merged.dropped, ...replayDrops]),
  }
})
const LESSONS = {
  type: 'object',
  properties: {
    entry: { type: 'string', description: 'the run\'s entry for lessons.md, in its format' },
    changes: {
      type: 'array',
      items: {
        type: 'object',
        properties: { file: { type: 'string' }, change: { type: 'string' }, why: { type: 'string' } },
        required: ['file', 'change', 'why'],
      },
      description: 'rule changes to SKILL.md, a player page, triage.md, or the models in the workflow',
    },
  },
  required: ['entry', 'changes'],
}
const lessons = await agent(
  `You are the orchestrator of Pixelheim's playtests. Read ${SKILL}/SKILL.md, the players' pages, triage.md and lessons.md, then this run's results, ` +
  `and say what it taught: an entry for lessons.md in its format, and the rule changes it calls for. Look for: findings dropped as false alarms ` +
  `(which rule would have stopped them), players who got stuck or wasted looks (on the rules or the tool), checklist items nobody reached, ` +
  `and${compare ? ` the comparison of ${compare} on both models (findings held, false alarms, looks used): which model should it run on, and should another player move too?` : ' whether each player\'s model fits.'} ` +
  `Change nothing yourself: the main session applies them.\n\n` +
  (focus ? `This run's focus, as the players got it (look for drops it caused, and which line):\n${focusText()}\n` +
    `The Focus step's corrections: ${JSON.stringify(corrections)}\n\n` : '') +
  `Per session: ${JSON.stringify(stats)}\n\nPlayers' summaries:\n${reports.map((r) => `- ${r.label}: ${r.summary}`).join('\n')}\n\n` +
  `Held: ${JSON.stringify(held.map((f) => ({ title: f.title, kind: f.kind, severity: f.severity, players: f.players, note: f.note })))}\n\n` +
  `Dropped: ${JSON.stringify([...merged.dropped, ...replayDrops])}\n\n` +
  `Filed: ${JSON.stringify(filed.map((i) => ({ id: i.id, title: i.title, severity: i.severity })))}`,
  { label: 'lessons', phase: 'Lessons', schema: LESSONS },
)

return { run: a.run, version: build.version, head: build.head, stats, filed, held: held.length, dropped: [...merged.dropped, ...replayDrops], lessons }
