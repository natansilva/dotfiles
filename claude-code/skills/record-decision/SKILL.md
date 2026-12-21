---
name: record-decision
description: "Writes a structured decision document (mini-RFC) from the current conversation (Contexto, Problema, Alternativas, Decisão, Pendências, Referências), saved to a directory the user chooses. Use when the user asks to save or register a decision or discussion as a doc — e.g. 'grava isso como uma decisão', 'registra essa discussão', 'cria um mini-RFC disso', 'documenta essa decisão'. Do NOT use for incident postmortems or step-by-step tutorials."
allowed-tools: Read, Write, Glob, AskUserQuestion
---

# Record Decision — write a mini-RFC from the current conversation

## What this skill does

Reviews the current conversation and writes a structured decision document
(mini-RFC) to a directory the user picks. The output document itself is
written in Portuguese — the author's working language — even though these
instructions are in English.

## Steps

1. Ask the user which directory to save the document in, unless they
   already gave one in their invocation message. Do not assume a default
   path. Expand `~` and resolve relative paths against the current working
   directory.
2. Reread the conversation and extract **only what was actually discussed
   and verified** — do not invent alternatives, facts, or a decision that
   didn't come up. If the conversation never reached a clear decision, ask
   the user before writing the "Decisão" section rather than forcing one.
3. Use [template.md](template.md) for the section structure and tone —
   short, technical, grounded in evidence (code read, commands run, docs
   fetched), not speculation.
4. Run `Glob` on `<chosen directory>/*.md` to check the existing naming
   convention and avoid colliding with a slug already used on the same
   date.
5. Filename: `decisao-YYYY-MM-DD-<slug-kebab-case>.md` — today's date, slug
   derived from the conversation's central topic (or from what the user
   suggested in their invocation message, if anything).
6. Include a line near the top identifying the source repo/project of the
   discussion (inferred from the current working directory) — the chosen
   directory may live outside the project the discussion came from.
7. Write the file with `Write`. Do not read it back afterward — a
   successful `Write` call is confirmation enough.
8. Report the file path back to the user.
