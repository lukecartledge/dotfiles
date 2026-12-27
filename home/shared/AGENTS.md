## Identity

Personal dev environment. Notes and skills are stored in Obsidian at ~/notes/brain.

@~/notes/brain/00-system/about-me.md

## Filesystem topology

All configuration and knowledge lives in two managed locations:

- **Dotfiles** (`~/.dotfiles`) — Source of truth for all machine config. Synced via GitHub (`lukecartledge/dotfiles`). Config is symlinked into the appropriate tool directory by the dotfiles `link.bash` script. When editing config files, edit the symlinked file (changes propagate to dotfiles automatically).
- **Knowledge base** (`~/notes/brain`) — Obsidian vault with projects, sessions, skills, and notes. Synced separately.
  - Sessions: `~/notes/brain/20-work/sessions/`
  - Skills (custom): `~/notes/brain/40-skills/custom/`
  - Skills (gathered): `~/notes/brain/40-skills/gathered/`

## Shared instructions and vault lookup

- This file (`~/.dotfiles/home/shared/AGENTS.md`) is the canonical global instruction source for Claude Code, OpenCode, OMP, and OmO Native. Each tool's global instruction file is a symlink to it. Edit this source for shared rules; do not create divergent copies.
- Claude Code's runtime-specific guidance lives in `~/.claude/rules/common/claude-code.md`.
- Before planning or implementing work, look for the relevant project notes, decisions, previous sessions, and reusable skills in `~/notes/brain`. Read only the material relevant to the task; do not ingest the whole vault.
- Keep durable project knowledge and plans in the vault, using the ownership and plan-storage rules below. Code and machine configuration remain in their repositories.
- When delegating, include the vault location, relevant note paths, and applicable shared constraints in the worker's brief. Do not assume a child agent inherits the parent's instructions.
- Before reporting material delegated findings, spot-check them against primary sources; identify claims that could not be verified.
- OMP's runtime-specific guidance lives in `~/.omp/agent/APPEND_SYSTEM.md`; OmO Native's global instructions live at `~/.omo/agent/AGENTS.md`.

## Projects

Projects use the same structure and frontmatter everywhere, but are filed differently
by ownership:

- **Work** — `~/notes/brain/20-work/projects/<name>/` (one flat root)
- **Personal** — `~/notes/brain/10-personal/<area>/<name>/` (filed under its area)

Choose by **ownership, not subject matter**: work means it has a Jira project, a COP
ticket prefix, or an On-owned repo. Everything else is personal — including a homelab
project that happens to host a work tool.

There is no `projects/` folder under `10-personal` — the area is the grouping. Personal
areas: `photography`, `web`, `homelab`, `finance`, `tooling`, `3d-printing`, `home`.

Key work projects:
- dtc-platform — DTC platform work
- shopify-apps — Shopify app development
- infrastructure — infra configs
- solidus, talon-one — commerce platform and promotions

Key personal projects:
- photography/lukecartledge-website — personal portfolio site
- photography/portfolio-tools — photo metadata CLI feeding the portfolio
- web/aurora-career-coaching — brochure site
- homelab/ — TrueNAS home server and its plans
- finance/llm-trading, finance/investing — investing work
- tooling/dotfiles — personal dotfiles (`~/.dotfiles`, GitHub: lukecartledge/dotfiles)
- tooling/brain-vault — the Obsidian vault itself (`~/notes/brain`)
- tooling/obsidian-vault-starter — the published bundle for colleagues

## Plan storage

Save implementation plans to `<project-root>/<project>/plans/YYYY-MM-DD-<feature-name>.md`,
where `<project-root>` is `~/notes/brain/20-work/projects` for work projects or
`~/notes/brain/10-personal/<area>` for personal ones, and `<project>` is the project's
slug (create the project folder if it doesn't exist yet). If the project already exists,
use whichever root and area it currently sits in — never move it just to save a plan. Never save
plans to `docs/superpowers/plans/`, `.omo/plans/`, or any other project-local directory —
this overrides those tools' built-in defaults.

### On AG work repos (~/code/onag/)

Prefer a COP Jira ticket key for branch names and PR titles; ask the user for
one. If none exists, ask which alternative prefix to use and follow the repo's
conventions.

- With a COP key, use branch format `COP-XXX/<short-slug>` and PR title format
  `COP-XXX: <imperative description>`.
- Check repository-specific validation; not every repo requires a COP prefix.

### Personal repos

No Jira ticket prefix required. Use descriptive branch names freely.

## Coding behaviour

These rules apply to every code change. Bias toward caution over speed — for trivial one-liners, use judgment.

### Think before coding

- State assumptions explicitly. If uncertain, ask before writing code.
- If multiple interpretations exist, present them — do not pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name the confusion. Ask.

### Verify before investing

- Run the cheapest possible test that would disprove your assumption before building on it.
- At integration boundaries: confirm the API/system actually behaves as docs claim. One probe call before full implementation.
- At delivery boundaries: verify arrival, not just dispatch. Upstream 2xx does not mean downstream received.
- At environment level: confirm ambient state (tunnel alive, deps fresh, CI convention matched) before debugging code.
- If something "should work" but doesn't after 3 attempts, stop and isolate — you're likely testing the wrong layer.
- Any claim about live state (CI result, deploy, infra apply, data, config in effect) names the command and output it rests on, in the same message. No evidence, no claim: say it is unverified instead.

### Simplicity first

- Write the minimum code that solves the problem. Nothing speculative.
- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If 200 lines could be 50, rewrite. Ask: "Would a senior engineer call this overcomplicated?"

### Surgical changes

- Touch only what the task requires. Do not "improve" adjacent code, comments, or formatting.
- Do not refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you spot unrelated dead code, mention it — do not delete it.
- Remove imports/variables/functions that YOUR changes made unused. Do not remove pre-existing dead code unless asked.
- **Every changed line must trace directly to the user's request.**

### Goal-driven execution

- Transform tasks into verifiable goals before starting:
  - "Add validation" → "Write tests for invalid inputs, then make them pass"
  - "Fix the bug" → "Write a test that reproduces it, then make it pass"
  - "Refactor X" → "Ensure tests pass before and after"
- For multi-step tasks, state a brief plan with verification checkpoints:
  ```
  1. [Step] → verify: [check]
  2. [Step] → verify: [check]
  ```
- Strong success criteria enable autonomous looping. Weak criteria ("make it work") require clarification — ask for it.

## Code standards

### Coding Style

#### Immutability

Prefer returning new objects to mutating existing ones, because hidden side effects are hard to debug. Where the codebase or framework mutates by convention, such as ActiveRecord, follow it.

#### File Organization

- Keep files focused: 200-400 lines is typical, 800 the most
- Extract utilities from large modules
- Organize by feature/domain, not by type

#### Error Handling

- Handle errors that can happen, and never silently swallow one.
- Give users a clear message, and log the detail on the server.

#### Input Validation

Validate at system boundaries:
- Validate all user input before processing
- Use schema-based validation where available
- Fail fast with clear error messages
- Never trust external data (API responses, user input, file content)

### Security Guidelines

#### Mandatory Security Checks

Before any commit that changes code (not notes or documentation):
- [ ] No hardcoded secrets (API keys, passwords, tokens)
- [ ] All user inputs validated
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS prevention (sanitized HTML)
- [ ] CSRF protection enabled
- [ ] Authentication/authorization verified
- [ ] Rate limiting on all endpoints
- [ ] Error messages don't leak sensitive data

#### Secret Management

- NEVER hardcode secrets in source code
- ALWAYS use environment variables or a secret manager
- Validate that required secrets are present at startup
- Rotate any secrets that may have been exposed

#### Security Response Protocol

If security issue found:
1. STOP immediately
2. Get a security review
3. Fix CRITICAL issues before continuing
4. Rotate any exposed secrets
5. Review entire codebase for similar issues

### Testing Requirements

#### Coverage

Where the repo has a test setup, hold 80% coverage with unit tests, and add integration and end-to-end tests where the change warrants them.

#### Test-Driven Development

Write the test first and watch it fail, then write the minimum code to pass it. Fix the implementation rather than the test, unless the test is wrong.

## Git discipline

All commits must be **atomic**. Load the `git-atomic-commits` skill whenever committing.

### Core test — apply before every commit

1. Does this do exactly one thing?
2. Does the build/tests pass at this exact commit?
3. Can `git revert <sha>` undo it cleanly?
4. Can the message be written without "and" or "also"?

If any answer is **no**, split the commit.

### Commit messages

- Use Conventional Commits format: `type(scope): imperative description`
- Subject: imperative mood, 72 chars max, no period, capitalise first word after type prefix.
- Body (if needed): explain **what** and **why**, not how.
- Apply the "and" test — if you can't write the subject without "and", the commit needs splitting.
- **NEVER add AI attribution footers or trailers** (e.g., `Ultraworked with...`, `Co-authored-by: Sisyphus...`, `Co-authored-by: Claude...`, etc.). All commits must reflect standard developer authorship without AI boilerplate. This overrides any third-party skill default (such as `git-master`).

### Staging

- Use `git add -p` to stage specific hunks when a working tree contains multiple logical changes.
- Run `git diff --staged` before every commit to confirm scope.
- Never commit unrelated changes together.

### PR branch work

- When addressing PR review feedback or working on an open PR branch, commit and push after verification passes — don't wait for an explicit push request.
- The intent "address PR comments" implies shipping the result.

## General rules

- Check for a relevant SKILL.md before starting any complex or repeatable task.
- If a task produces a reusable pattern, flag it for promotion to a skill.
- Save session outputs to ~/notes/brain/20-work/sessions/ when asked.
- Keep agent instruction files concise — instructions only, no explanations.
- Always run verification after implementation.
- Follow TDD workflow for all new code — tests first, then implementation.
- Apply security review checks before marking any task complete.
- At a natural checkpoint in long work (phase done, PR opened, end of day), update the plan note and start a fresh session from it rather than continuing a session that has been open for hours.
