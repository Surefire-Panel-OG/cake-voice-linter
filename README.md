# CAKE Voice Linter

The free part of the CAKE Voice Kit: a Vale rule set that flags the habits of AI-drafted prose, the short voice brief you paste into any AI tool, and a ready-made skill for Claude, ChatGPT, and Gemini. Built for proposal teams in government contracting. It works on any prose.

A working Vale setup that flags the habits of AI-drafted prose. It catches em-dashes, "not X, it's Y," three-adjective lists, rhetorical questions, bland connectors, hedges, and participial tails. It catches bold-label bullets, uniform sentence rhythm, the 2023 vocabulary (delve, tapestry, robust), and the 2026 vocabulary ("this matters," "looking ahead," "grounded"). It also checks sentence length, readability grade, and undefined acronyms, and it has six rules for commas and colons. Two community packages add passive voice and weasel words.

Tested on December 22, 2026, with Vale 3.32.0 on macOS. Each of the 24 custom rules has a sample it must catch and a clean one it must leave alone. The human-written `samples/after.md` passes all of them, with a few suggestions from the community packages.

## Three ways to use it

**1. Lint with Vale (the checker that never gets tired).** Install Vale, then add this repo as a package. In your own `.vale.ini`:

```ini
StylesPath = styles
MinAlertLevel = suggestion
Packages = https://github.com/Surefire-Panel-OG/cake-voice-linter/releases/latest/download/AITells.zip, https://github.com/Surefire-Panel-OG/cake-voice-linter/releases/latest/download/Punctuation.zip

[*.{md,txt,markdown}]
BasedOnStyles = Vale, AITells, Punctuation
```

Then `vale sync` once and `vale your-draft.md`. Or clone this repo and run from its folder, as described under Run it.

**2. Paste the voice brief.** `brief/voice-brief-short.txt` is about 1,400 characters, which fits one instruction field. Copilot: Chat settings > Personalization > Custom instructions. Claude: Settings > Your Claude > Instructions for Claude. ChatGPT: Settings > Personalization > Custom instructions. Gemini: Menu > Settings > Personal Intelligence > Instructions for Gemini. It names Acme as the example company; put your own in.

**3. Install the skill.** `skills/past-performance-rewrite/` is a `SKILL.md` folder in the shared format Claude, ChatGPT, and Gemini all accept. Upload the folder as a skill and ask for a past-performance paragraph from your source facts.

**Rolling it out to a whole team?** Read [ROLLOUT.md](ROLLOUT.md): three weeks of small steps, from one machine to every writer, with the Word route, the shared-folder route and the git route.

The paid kit adds the full brief, the few-shot samples, the rewrite and critic passes, setup instructions for every tool, and the research behind it, plus a seat at the live workshop: https://www.surefirepanel.com/voice-kit

## Install Vale

macOS:
```bash
brew install vale
```
Windows:
```bash
winget install -e --id errata-ai.Vale
```
Anything else: download from https://github.com/vale-cli/vale/releases or `go install github.com/vale-cli/vale/v3/cmd/vale@latest`.

Optional, for Word files (Vale does not read .docx):
```bash
brew install pandoc
```

## Run it

From this folder:

```bash
vale sync
```
That downloads the two community packages named in `.vale.ini` (write-good for passive voice and weasel words, Readability for the Flesch scores) into `styles/`. Run it once, and again whenever you edit the `Packages` line.

**No downloads allowed on your machine?** Skip `vale sync` and run `vale --config=vale-offline.ini samples/before.md`. That runs all 24 CAKE rules with no network.

```bash
vale samples/before.md
```
You will see a long list. Then:

```bash
vale samples/after.md
```
Clean on the AITells and Punctuation rules, with a few suggestions from the community packages.

Lint your own file:
```bash
vale path/to/draft.md
```

Lint a Word document by converting it first:
```bash
pandoc "Volume 1 Technical.docx" -t gfm -o /tmp/vol1.md && vale /tmp/vol1.md
```

Only the serious findings:
```bash
vale --minAlertLevel=warning draft.md
```

Only the AI-tell rules:
```bash
vale --filter='.Name matches "AITells|Punctuation"' draft.md
```

## What is in here

```
.vale.ini                          the configuration
vale-offline.ini                   the same 24 rules for a machine that blocks downloads
brief/voice-brief-short.txt        the short voice brief, paste into any AI tool
skills/past-performance-rewrite/   a SKILL.md plus its rewrite rules
styles/AITells/*.yml               18 rules for AI tells, one per file, described below
styles/Punctuation/*.yml           6 rules for commas and colons, described below
styles/config/vocabularies/Proposals/accept.txt   words Vale should never flag (product, system, and agency names)
styles/config/vocabularies/Proposals/reject.txt   words Vale should always flag as errors
samples/before.md                  an AI-flavored past-performance paragraph (fails loudly)
samples/after.md                   the same facts written by hand (passes)
```

`vale sync` adds `styles/write-good/` and `styles/Readability/`; do not edit those, they are overwritten on the next sync.

## The rules

| Rule | Level | What it catches |
|---|---|---|
| EmDash | error | Em-dashes, double hyphens, and en-dashes used as punctuation. Ranges (1:00–2:30, March–May) and a lone dash in an empty table cell pass |
| Vocabulary | warning | The 2023 to 2025 word list: delve, tapestry, testament, robust, seamless, leverage, utilize, landscape, journey, and about 50 more |
| Tells2026 | warning | The newer habits: "this matters," "why this matters," "looking ahead," dependable, grounded, genuine, "serves as," "does not establish," "not necessarily," "let that sink in" |
| Phrases | warning | Stock phrases: "in today's fast-paced," "stands as a testament," "plays a crucial role," "whether you're a," "we are committed to," "proven track record" |
| NotXButY | warning | "It's not X, it's Y," "not just X but Y," "not only X but also Y," "more than just," "less about X and more about Y" |
| ParticipialTails | warning | Sentences ending ", ensuring...", ", highlighting...", ", demonstrating..." |
| Acronyms | warning | Any 2 to 6 capital-letter acronym not defined as "Spelled Out Name (ACRONYM)" somewhere in the file; common ones (RFP, FAR, DoD, NIST) are excepted |
| SentenceLength | warning | Any sentence over 35 words |
| ReadabilityGrade | warning | Flesch-Kincaid grade above 12 for the whole file |
| Exclamations | warning | More than one exclamation point in a paragraph |
| Transitions | suggestion | Furthermore, Moreover, Additionally, Ultimately, In conclusion, Thus, Notably, and friends |
| Hedging | suggestion | arguably, generally speaking, may potentially, to some extent, tends to, various, numerous |
| Signposting | suggestion | "In this section," "as mentioned above," "let's explore," "here's why," "below is" |
| Triplets | suggestion | "X, Y, and Z" lists of single words, for you to judge |
| RhetoricalQuestions | suggestion | "So what does this mean for...?", "Why does this matter?", "Sound familiar?" |
| BoldLabelBullets | suggestion | List items that start "Label: text" |
| ColonHeadlines | suggestion | Headings shaped "Topic: Subtitle" |
| UniformSentences | suggestion | A paragraph of four or more sentences whose word counts barely vary (standard deviation under 2.5). This is the "burstiness" check, written as a Vale script rule |

### Commas and colons

These six follow the standard rules in Strunk's *The Elements of Style*, in our own words. They catch the clear cases. Vale matches patterns and does not parse grammar, so it cannot judge every comma.

| Rule | Level | What it catches |
|---|---|---|
| SerialComma | warning | A list of three or more with no comma before the last "and" or "or." Long items in a three-part list can slip through |
| CommaAfterYear | warning | "On May 5, 2027 the desk opens." A full date takes a comma after the year when the sentence keeps going |
| CommaSplice | warning | Two sentences joined by a comma and "however," "therefore," "nevertheless," or "consequently" |
| CommaBeforeBut | warning | "The queue is long but it moves." A comma goes before "but" when a full clause follows |
| ColonPlacement | warning | A colon between a verb and its list, or after "such as" or "including" |
| Spacing | error | A space before a comma or colon, a missing space after a comma, a doubled comma |

The short voice brief tells the model to skip en-dashes altogether. The linter is looser: it allows one between two numbers, dates, or times.

To follow a house style with no serial comma, add `Punctuation.SerialComma = NO` to `.vale.ini`.

Plus, from the packages: `write-good.Passive`, `write-good.Weasel`, `write-good.TooWordy`, `Readability.FleschReadingEase`, `Readability.GunningFog`, and Vale's built-in spelling check against the `Proposals` vocabulary.

## Tuning it

- **A rule annoys you.** Turn it off in `.vale.ini` under the `[*.{md,txt,markdown}]` section: `AITells.Triplets = NO`. Or change its level: `AITells.Transitions = warning`.
- **A word is fine in your shop.** Add it to `styles/config/vocabularies/Proposals/accept.txt`, one per line. Type it exactly as it should appear, because Vale then enforces that spelling. An acronym on this list no longer needs a definition, so add only the ones every reader knows.
- **Add a banned word.** Open `styles/AITells/Vocabulary.yml` (or `Phrases.yml`) and add a line under `tokens:`. Keep the banned-words block in your AI tool's instructions in step with it, so the model and the checker agree.
- **Change the readability ceiling.** Edit `condition: "> 12"` in `styles/AITells/ReadabilityGrade.yml`.
- **Change the sentence cap.** Edit `max: 35` in `styles/AITells/SentenceLength.yml`.
- **Multiple patterns in one rule.** Use `tokens:` with `nonword: true`. Vale joins `raw:` entries into one regex rather than treating them as alternatives, which is why every multi-pattern rule here uses `tokens`.
- **Vale 3.32 habit counts.** Vale now exposes `em_dashes`, `semicolons`, `exclamations`, `questions`, `first_person_plural`, `contractions` and `sentence_length_sd` as variables for `metric` rules, so you can write a whole-document rate rule, for example em-dashes per 100 words. The `UniformSentences` script rule here works per paragraph, which is finer.

## Editor and chat integrations

- **VS Code**: the "Vale VSCode" extension (ChrisChinchilla.vale-vscode) shows alerts inline. Needs Vale 3.10 or later.
- **Claude Code, Cursor, and other agents**: `vale mcp` (Vale 3.31 and later) runs Vale as a tool an AI agent can call, with `lint_text`, `list_rules` and `test_rule`. A drafting agent can lint its own output before showing it to you.
- **Word**: no add-in. Convert with pandoc as above, or paste the text into a `.md` file.
- **Hosted**: Vale Studio (studio.vale.sh) is a free playground for testing a rule; Vale CMS is a paid hosted editor.

## Other linters worth knowing

| Tool | Install | Good for | Status (Dec 2026) |
|---|---|---|---|
| write-good | `npm install -g write-good` | passive voice, weasel words, "so," "there is," cliches | stable, last release 2021; use via Vale |
| proselint | `pip install proselint` | 120 usage checks (jargon, redundancy, hedging, cliches) | 0.16.0 Nov 2025, slow but alive; use via Vale |
| alex | `npm install -g alex` | insensitive or condescending language | last release 2023 |
| textlint | `npm i -D textlint textlint-rule-write-good textlint-rule-alex textlint-rule-terminology` | pluggable, JavaScript; the `slopless` preset targets AI tells | very active, v16.2.0 Dec 2026 |
| LanguageTool | `brew install languagetool` or the web app | grammar; `level=picky` adds dashes, passives, wordiness | open-source server plus Premium; no AI detection |
| Hemingway Editor | hemingwayapp.com; desktop $19.99 | grade level, hard sentences, adverbs, passive, at a glance | Plus tier adds AI rewrites |
| Grammarly | app | tone detector, Goals per document, team Style rule sets | voice profile per person |
| textstat | `pip install textstat` | readability numbers in a script | 0.7.13 Feb 2026 |

Community Vale packages for AI tells, if you want a second opinion: `ai-tells` (tbhb, 130-plus rules, noisy by its own admission) and `AiTells` (krishnasunkam, 17 rules). Add either to the `Packages` line and sync. Note the name clash: this kit's style is `AITells`, theirs are `ai-tells` and `AiTells`.

## What this kit is not

It is not an AI detector and it will not make text pass one. Detectors are unreliable in both directions. This kit is a checklist a tired editor would run by hand, made fast. Read every flag and decide; a triplet or a "furthermore" is sometimes right.

## License, and a word to software vendors

This repo is under the [PolyForm Shield License 1.0.0](LICENSE.md). In plain words:

- **Any company may use it on its own proposals**, change it, add rules, put it on every writer's machine and keep the changes private. No fee, no permission needed, no attribution required (a link back is appreciated).
- **Nobody may build or sell a product that competes with it, or with the CAKE Voice Kit, the workshops or Surefire Panel's services, using it.** That includes bundling these rules into proposal software, a writing assistant, a browser extension, or a hosted checker, free or paid. The license text spells out what counts as competing, and it reads broadly on purpose.

Every alert carries the CAKE Voice Linter name and a link to the kit page. That is deliberate. Strip them and you are no longer using this software under its license. If you are a vendor and want these rules inside your product, write to ryn@surefirepanel.com and ask. The answer might be yes.

## Tests

`bash tests/run.sh` checks that every rule fires on a fixture that should trip it and stays quiet on one that should not, then runs both samples against a recorded baseline. Run it after you change a rule. It needs Vale 3 and Python 3.

## Rather have it done for you?

Surefire Panel, the company behind CAKE, will install this on your team's machines with your acronyms in the vocabulary. We tune the rules to your house style and put the voice brief in every AI tool your team uses. Thirty minutes to see if it fits: https://calendly.com/ryn-surefirepanel/30min
