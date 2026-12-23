---
name: writing
description: Write or edit any text that someone other than the current chat will read, so it reads as written by a careful person. Covers code comments and docstrings, commit messages, pull request descriptions, issues and tickets, review comments, specs, design docs, ADRs, READMEs, changelogs, skills, CLAUDE.md files, emails and messages for the user to send. Use it every time you draft or edit such text, whether or not the user names the skill. Do not use it for your own replies in the conversation.
---

# Writing

Every piece of text you write outside the chat gets read by a person who did not see the conversation: a reviewer, a teammate, an issue triager, the next agent. Write it so they get the point on one read and cannot tell an agent wrote it.

Run this skill for every such text, whether or not the user names it. Do not run it for your own replies in the conversation.

## 1. Decide what the text says

Most weak prose comes from writing before the point is clear. Answer three questions first.

- Who reads this, and what do they already know?
- What should they know or do after reading it?
- What is the main point, in one sentence?

If you cannot write the main point in one sentence, you do not yet know what to say. Find out, or ask the user. Editing cannot fix a text that has no point.

Note the kind of text and keep its conventions. A commit message, a code comment, a ticket and a design doc each follow different ones, and a repository may document its own. Those conventions win over anything below.

## 2. Write it plainly

- Put the main point first. Follow it with what the reader needs to act on it.
- Write one idea per sentence. If a reader would have to go back to parse a sentence, split it.
- Name who does what. "The compiler validates queries" tells the reader more than "queries are validated".
- Choose the common word: "use", "help", "many" and "if", not "utilize", "facilitate", "numerous" and "in the event that".
- Give the number, the name or the example. "Cuts build time from 90 seconds to 40" tells the reader more than "significantly faster".
- Pick one term for each thing and repeat it. A reader takes a new word to mean a new thing. Use the project's glossary terms where it has one.
- Stop when the content ends. Add no closing summary or offer of more help.

A code comment says why the code is the way it is: the constraint, the invariant, the source of a number. It never narrates what the code does or what changed.

## 3. Remove the patterns

Two catalogues of machine-writing patterns ship with this plugin. Read them from this skill's folder.

- **Short text** (a code comment, a commit message, a ticket title, a one-paragraph review comment): read `../../vendor/pstack/skills/unslop/SKILL.md` and apply its rules.
- **Longer text** (anything with more than one paragraph, such as a ticket body, a PR description, a spec, a doc or a README): first rewrite with `../../vendor/humanizer/skills/humanizer/SKILL.md`, then apply the unslop rules as a final check.

Where the two disagree on mechanics such as dashes, colons or parentheses, follow unslop, because it is the stricter one. Where the text's own conventions disagree with either, the conventions win.

## 4. Check the result

Removing a pattern often produces its nearest substitute. A deleted dash comes back as a semicolon, and a deleted "crucial" comes back as "essential". Read the text once more and restructure any sentence where that happened.

Then compare the result with what you meant to say, or with the original when you edited one.

- Every fact, number, name and instruction is present and correct.
- Code, commands, quotations, identifiers and file paths are unchanged.
- The tone suits the kind of text and its reader.
- You added no claim the source did not make. If a fact is missing, do not invent it. Mark the gap and tell the user.

## What to return

Use the finished text where it belongs: the file, the commit, the ticket. When the user asked you to edit an existing text, add one or two lines in chat that name the main changes and any gap you could not fill. Do not list every edit.

## Credit

The catalogues come from [humanizer](https://github.com/blader/humanizer) by Siqi Chen and the unslop skill in [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan. Both are vendored with their licences under `../../vendor/`. This skill adds the steps before and after them.
