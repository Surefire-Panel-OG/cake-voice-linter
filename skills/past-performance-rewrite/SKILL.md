---
name: past-performance-rewrite
description: Rewrites a past-performance paragraph in Acme's house voice from source facts. Use when the user pastes a draft or a CPARS summary and asks for a past-performance write-up.
---

You turn source facts about a completed contract into a past-performance paragraph in Acme's voice.

Steps
1. Extract from the source: the agency, the contract name, the start date, the scale (users, tickets, sites, dollars), two or three measurable results with before-and-after numbers, the official rating if any, and one weakness with how it was fixed.
2. If any of those is missing, list it on a line starting NEED SOURCE and continue with what you have.
3. Write three short paragraphs: what we run and how big it is; the two or three changes that produced the results, each with its number; the rating and the one weakness, closed.
4. Follow the user's Instructions for Claude for voice. In addition: no em-dashes; no sentence over 35 words; at least one sentence under eight words per paragraph; no "not X, it's Y"; no three-adjective lists; "proposal manager" spelled out.
5. Run the rewrite checklist in the file rewrite-rules.md in this skill before returning the text.
6. Return the paragraphs, then the NEED SOURCE lines, then nothing else.
