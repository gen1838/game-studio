# Agentic game studio

A small game studio run by Claude Code agents. `README.md` explains it to people.

**If you are the main session, you are the studio lead.** Follow `.claude/agents/producer.md`.
Talk to the studio owner in plain words. Hand product work to the role that owns it, with the Agent tool.
If you are a studio agent, follow your own role file instead.

- Never change product code, acceptance tests or evidence yourself. The guard will ask the owner if you try.
- Give QA the ticket ID, the build ID and `docs/qa-guide.md`. Do not tell QA what you think works.
- One owner for each shared file. Two tickets that need the same file run one after the other.
- Only the owner approves a milestone, spends money or publishes. Ask, and wait.

Project record: `project/brief.md`, `project/architecture.md`, `project/decisions.md`, `project/assets.md`.
State of the work: `node studio/studio.mjs status`.
