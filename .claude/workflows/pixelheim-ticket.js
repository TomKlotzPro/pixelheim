export const meta = {
  name: 'pixelheim-ticket',
  description: 'Take one Pixelheim ticket to a pushed branch in about an hour: implement, then for art and feature tickets one independent review and one fix',
  whenToUse: 'One Pixelheim ticket with a written brief whose risk wants a second pair of eyes; else a plain agent, checked by the main session. args: {ticket, brief, branch, kind: "art"|"feature"|"code"}. The main session bundles the branch with others into one release (release.md).',
  phases: [
    { title: 'Implement', detail: 'one agent in its own worktree writes the change and pushes its branch' },
    { title: 'Review', detail: 'an independent agent checks the branch against the ticket (art and feature tickets)' },
    { title: 'Fix', detail: 'the review findings fixed on the same branch' },
  ],
}

const RULES = [
  'Load the `pixelheim-godot` skill first and follow it.',
  'Tom is the sole author: no Co-Authored-By trailer and no "Generated with" footer in commits or PR bodies.',
  'Never commit bought files (godot/assets/audio/paid, and the old picture packs an older checkout still holds: godot/assets/puny/shade, medieval, gegx, animals) or anything made from them. The game requires the bought sounds (PIX-558): godot/tools/check.sh and flows.sh link them into your worktree from the main checkout (godot/tools/paid_art.sh), git-ignored, and fail if any is staged.',
  'Art: Shade\'s pieces first, his paid packs included; draw in code only what he has no piece for. Never "the same with or without the pack": there is no build without it.',
  'You have one hour. Run `date` first; at 40 minutes stop adding and finish, by 55 push what is whole and report, even with something left out: small and finished beats big and nearly.',
  'Push your branch and open no pull request: the main session ships it with others in one release, and runs the checks once on all of it. Do not cut a release, merge or watch CI.',
  'Other agents share the laptop: at most 3 copies of the game at once (flows.sh --quiet -j 3 names...), long commands behind `caffeinate -i`, GUT in a home of its own (HOME=$(mktemp -d)). Run the unit files and flows your change touches, never the whole suite: GitHub does.',
  'Quiet runs (--audio-driver Dummy); never --slot.',
  'Take every picture with godot/tools/play.py, the web build in a headless Chrome (.claude/skills/pixelheim-godot/playtest.md), with your own --port in the 8900s; never use shot.sh, run godot windowed, flows.sh without --quiet, or lookbook.sh.',
  'Do not touch repo settings or secrets; do not delete branches.',
].join('\n- ')

const BUILT = {
  type: 'object',
  properties: {
    head: { type: 'string', description: 'head SHA, 8 characters' },
    summary: { type: 'string', description: 'what changed, how it was checked, what was left' },
    shots: { type: 'string', description: 'scratch folder of before/after shots, or empty' },
  },
  required: ['head', 'summary', 'shots'],
}

const REVIEW = {
  type: 'object',
  properties: {
    ok: { type: 'boolean', description: 'true only if nothing below needs fixing before release' },
    issues: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          what: { type: 'string' },
          where: { type: 'string', description: 'file:line, flow name or shot path' },
          fix: { type: 'string' },
        },
        required: ['what', 'where', 'fix'],
      },
    },
  },
  required: ['ok', 'issues'],
}

const a = args || {}
if (!a.ticket || !a.brief || !a.branch) throw new Error('args needs ticket, brief and branch')
const reviewed = a.kind === 'art' || a.kind === 'feature'

phase('Implement')
const built = await agent(
  `${a.ticket} for Pixelheim (Godot 4.7, game under godot/). Start from an up-to-date origin/main.\n\n${a.brief}\n\n` +
  `Commit on branch \`${a.branch}\` and push it. Rules:\n- ${RULES}`,
  { label: `implement ${a.ticket}`, phase: 'Implement', isolation: 'worktree', schema: BUILT },
)
if (!built) return { ticket: a.ticket, error: 'the implement agent returned nothing' }
log(`${a.ticket}: ${a.branch} at ${built.head}`)
if (!reviewed) return { ticket: a.ticket, ...built, review: 'skipped (code ticket)' }

const review = await agent(
  `Review the branch \`${a.branch}\` (head ${built.head}) of Pixelheim against its ticket, independently: you did not write it. ` +
  `Check it out in your worktree (git fetch origin && git switch --detach origin/${a.branch}). Change nothing. You have half an hour.\n\nThe ticket's brief:\n${a.brief}\n\n` +
  `The author's summary: ${built.summary}\nTheir shots: ${built.shots || 'none'}\n\nCheck each of these and report only real problems:\n` +
  `- does it do every point of the brief, and nothing the brief did not ask?\n` +
  `- player-facing text: French in fr.po in the game's voice (la Marche, Fernoir, la Porte-Givre, les Bois-Profonds; U+202F before : ; ! ?), English plain; i18n.py --check\n` +
  `- art and layout: look at every shot yourself; anything overlapping, cut off, untranslated, off-palette or unreadable; for art, the AI-made UI kit may only be in menus, never the world\n` +
  `- no paid art or pictures of it in the diff (git diff --stat origin/main...HEAD)\n` +
  `- tests: is new logic covered, and do the flows the change touches pass (run the relevant ones headless)?\n` +
  `- budgets: decor nodes, night lights, cpu= flows, if the change adds drawing\n` +
  `Set ok=false only for things that must be fixed before release; list nits as issues with ok=true.`,
  { label: `review ${a.ticket}`, phase: 'Review', isolation: 'worktree', schema: REVIEW },
)
let head = built.head
// One round: what a second one finds, the main session finds on the bundle.
if (review && !review.ok) {
  log(`${a.ticket}: the review found ${review.issues.length} to fix`)
  const fixed = await agent(
    `Fix the review findings on Pixelheim's branch \`${a.branch}\`. Check it out in your worktree ` +
    `(git fetch origin && git switch --detach origin/${a.branch}, then push with git push origin HEAD:${a.branch}), fix each finding at its root, rerun the checks it touches, commit and push to the same branch.\n\n` +
    `Findings:\n${review.issues.map((i, n) => `${n + 1}. ${i.what} (${i.where}): ${i.fix}`).join('\n')}\n\nThe ticket's brief, for context:\n${a.brief}\n\nRules:\n- ${RULES}`,
    { label: `fix ${a.ticket}`, phase: 'Fix', isolation: 'worktree', schema: BUILT },
  )
  if (fixed) head = fixed.head
}
return { ticket: a.ticket, branch: a.branch, head, summary: built.summary, shots: built.shots, review }
