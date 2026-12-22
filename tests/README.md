# Tests for the CAKE Voice Linter

These tests prove that each of the 28 rules in `styles/AITells/` and the 6 in `styles/Punctuation/` fires on the text it should catch and stays quiet on clean proposal prose.

## Run it

From the repository folder:

```bash
bash tests/run.sh
```

You need Vale 3 (`brew install vale`) and Python 3. Nothing else. On a fresh clone the script runs `vale sync` once to fetch the two community packages, which needs an internet connection.

A good run ends with one line:

```
PASSED: 34 rules, 70 checks (68 fixtures + 2 samples), 0 failures
```

A bad run ends with `FAILED:` and a list naming each fixture that broke, the rule, and the words that fired. The exit code is 0 on success and 1 on failure.

## What it checks

1. Every rule file has a fail fixture, a pass fixture and an entry in `expected.json`.
2. Each `fixtures/<Rule>.fail.md` raises that rule at least `fail_min` times.
3. Each `fixtures/<Rule>.pass.md` raises that rule zero times. Other rules may fire on a pass fixture; the test only looks at the rule under test.
4. `samples/before.md` raises at least the baseline below, in total and per rule.
5. `samples/after.md` raises zero alerts, apart from the known exceptions listed in `KNOWN-ISSUES.md`. Any new alert fails the run.

## Baseline for v1.3.0, Dec 22, 2026, Vale 3.32.0

`samples/before.md` raises 52 alerts. 50 come from AITells:

| Rule | Alerts |
|---|---|
| Vocabulary | 21 |
| Phrases | 8 |
| Transitions | 4 |
| BoldLabelBullets | 3 |
| Acronyms | 2 |
| ClaimWithoutProof | 2 |
| NotXButY | 2 |
| Triplets | 2 |
| ColonHeadlines | 1 |
| EmDash | 1 |
| RhetoricalQuestions | 1 |
| EvenParagraphs | 1 |
| NothingToCheck | 1 |
| RepeatedOpenings | 1 |

The other 2 come from write-good: Passive 1, So 1.

`samples/after.md` raises 1 alert today, from write-good's passive-voice check. It is recorded in `KNOWN-ISSUES.md`.

## When a rule changes

1. Run `bash tests/run.sh` and read what broke.
2. If the rule now catches more, the run still passes and prints a note. Raise `fail_min` for that rule in `expected.json` if the new count is right.
3. If the rule now catches less, fix the rule or rewrite the fail fixture so it holds a sentence the rule is meant to catch. Do not lower `fail_min` just to get a green run.
4. If a pass fixture starts firing, decide whether the rule is too broad or the fixture really is bad prose. Fix one of them, never both at once.

## Adding a new rule

1. Add `styles/AITells/<Rule>.yml`, or `styles/Punctuation/<Rule>.yml` for a comma or colon rule.
2. Add `tests/fixtures/<Rule>.fail.md` with two to four sentences of made-up proposal prose that should trigger it.
3. Add `tests/fixtures/<Rule>.pass.md` with clean prose on the same subject that should not.
4. Add `"<Rule>": {"fail_min": N}` to `expected.json` (under `rules`, or `punctuation_rules`), where N is the number of hits you wrote into the fail fixture.
5. Run the suite. It fails if any of the three files is missing.

## The Word checker

The suite does not test the `check` folder. After you change `check-draft.jxa`, run it on a Word file with headings, bullets, a table, tracked changes, and a footnote, and read the report. Then make the same change in `check-draft.ps1`. That file needs a run on Windows, because nothing here can test it.

## Patterns have to work in two places

The Sound Human skill in the paid kit runs these same rules in Python 3.9, because Claude and ChatGPT cannot run Vale. When you write or change a pattern:

- Put any look-behind of varying length at the very front of the pattern, never in the middle.
- Do not use atomic groups, `(?>...)`. Say where the word ends instead, as SerialComma does.
- Use `extends: script` only when a rule has to count or average. The Python reader skips a script it does not know, and says nothing.

## House rules for fixtures

- Invented companies and agencies only. Buttercream Federal and the Office of Public Fountains are the house examples. Never a real contractor.
- Pass fixtures follow the same voice rules as everything else CAKE ships: no em-dashes or en-dashes, plain words, "proposal manager" spelled out.
- Fail fixtures may break any rule, since that is their job.
