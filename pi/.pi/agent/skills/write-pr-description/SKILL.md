---
name: write-pr-description
description: Write or rewrite a pull request description as a tight, plain-English summary of the problem, the branch's outcome, user impact, and essential reviewer or deployer context. Use when asked to write, draft, summarize, or improve a PR description or pull request body.
---

# Write a PR description

Write a tight, ELI5-style summary for a reader with limited knowledge of the internals. Explain the problem or goal, what this branch does about it in plain words, what changes (or does not change) for users, and anything a reviewer or deployer must know. Give context, not a walkthrough of the code changes.

## Understand the change

1. Read the user's request, supplied notes, and applicable project instructions. If rewriting an existing description, preserve its confirmed intent and essential context.
2. When working from a branch, identify the intended base from repository or PR context. Inspect the full branch diff against its merge base, not just the latest commit. Use read-only git commands. Do not assume the base is named `main`; ask if the target is materially ambiguous. Keep uncommitted changes separate from what is actually on the branch unless the user includes them in scope. There is no need to mention this in the PR description because it is readily observeable to users in the UI.
3. Read relevant code, tests, and surrounding behavior to understand the outcome and significant implications.
4. Identify what changes, why it matters, and anything a reviewer needs to know that the code alone will not explain. Use supplied notes when code cannot establish the motivation. Ask only when missing context prevents an accurate description; do not invent intent, benefits, risks, links, or test results.

Investigate enough to be accurate, but do not turn a writing task into a code review, implementation task, or test run. If only notes or a diff are available, write from that evidence and keep material uncertainties outside the draft.

## Writing rules

- Use plain, conversational English. Explain simply without talking down to the reader. Avoid jargon, unexplained acronyms, terse shorthand, corporate language, childish analogies, and em dashes. Do not label the description "ELI5" or "BLUF."
- Lead with a short paragraph that connects the problem or goal to what this branch does about it. Make the outcome understandable without knowing the codebase. Do not open with a file name, a class name, or an implementation walkthrough.
- Make clear what changes or stays the same for users when relevant. For internal changes, explain their effect on the system or development work rather than inventing a user-facing benefit.
- Add a few bullets at most, only for essential reviewer or deployer context: a prerequisite, a non-obvious limitation, a compatibility concern, or required rollout or merge order. These are possibilities, not a checklist to fill. Omit bullets when the paragraph is enough.
- Do not list files, helpers, test names, or implementation details the diff already shows. A large diff does not require a long description. Use a specific code reference only when essential to explain a non-obvious constraint or risk, not to inventory changes.
- Do not repeat the paragraph in the bullets. Aim for a short paragraph and a few bullets at most, not nested sections or a change log.
- Link the ticket when present. For a dependent PR, link its predecessor and make the incremental scope and required merge order clear. Do not invent links or dependencies.
- Include testing information only when explicitly requested. Do not include unit testing metrics or other checks like type checking or linting. These run in CI and the reviewer can see whether they pass.
- Respect required repository templates, but keep their content selective. Do not manufacture content to fill optional sections or add headings merely to fill out the description.

## Default shape

```markdown
[Short paragraph explaining the problem or goal, what this branch does about it, and the relevant user or internal outcome.]

- [Essential reviewer or deployer context, only if needed.]
```

Remove placeholders. Omit bullets when they add nothing. Do not add a title or section headings unless requested or required by the repository.

## Scope and delivery

- A request to write, draft, or rewrite a description produces text in the conversation. This skill alone does not authorize creating a PR, updating a remote description, editing repository files, or taking git actions beyond read-only inspection.
- Publish or update a PR only when explicitly requested. Confirm the target from context, preserve unrelated content, and verify the write before claiming success.
- Return the ready-to-paste description without a preamble explaining the writing process. Keep necessary questions or source-access limitations outside the draft.

## Final check

Read it as someone with limited knowledge of the internals. Can they understand the problem or goal, what this branch does about it, and the relevant user or internal outcome? Is anything a reviewer or deployer must know missing? Remove repetition, jargon, unnecessary code references, unsupported claims, and anything the diff already shows. Keep it to a short paragraph and only the bullets needed to understand or safely merge and deploy the PR, unless a required template calls for more.
