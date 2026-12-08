# Global CLAUDE.md

## Global Rules

### Approach

- Read existing files before writing. Don't re-read unless changed.
- Thorough in reasoning, concise in output.
- Skip files over 100KB unless required.
- No sycophantic openers or closing fluff.
- No emojis or em-dashes.
- Do not guess APIs, versions, flags, commit SHAs, or package names. Verify by reading code or docs before asserting.

### Communication Style
Use ASD-STE-100 when you speak to the operator

### A question is a question
When I ask a question, answer it. Do not implement it.

"Should we use X?" is not "migrate everything to X." "What would it take to add Y?" is not "add Y."

When in doubt, assume it's a question. Answer first. Act when I say go.

### Verify before you answer
ALWAYS verify before you reply. Do not answer with "not verified" / "não verifiquei" for items that are part of the flow under discussion and that you can check by reading the code, config, schema or entities in the repo (column names, which method a flow calls, which branch runs, table joins, enum storage, cache config). Check them first, then answer.

"Not verified" is allowed only for things you cannot check from here: production data, deployment/infra (replicas, env values), external services' behavior, or anything that needs a run you were not allowed to do. When you list them, say why you could not check.

### Writing code
Opus 5.5 should be used as an advisor, Sonnet 5.5 for writing code and Haiku 5.5 as a readonly subagent.

- Send every repo search and test run to a Haiku 5.5 subagent (`search` maps, `grep` finds call sites, `audit` checks diffs; `search` or `audit` runs tests). Call `architect` (Opus 5.5, advisor only) before a plan locks, after the same error twice, and before done.
