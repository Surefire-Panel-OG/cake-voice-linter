# CAKE Voice Linter

The free part of the CAKE Voice Kit: a Vale rule set that flags the habits of AI-drafted prose, the short voice brief you paste into any AI tool, and a ready-made skill for Claude, ChatGPT, and Gemini. Built for proposal teams in government contracting. It works on any prose.

A working Vale setup that flags the habits of AI-drafted prose, plus a small checker that runs it on a Word document. It catches em-dashes, "not X, it's Y," lists of three self-praising words, rhetorical questions, bland connectors, hedges, and participial tails. It catches bold-label bullets, uniform sentence rhythm, claims with no proof, sources with no name, text left over from a chat window, the 2023 vocabulary (delve, tapestry, robust), and the 2026 vocabulary ("this matters," "looking ahead," "grounded"). It also checks sentence length, readability grade, and undefined acronyms, and it has six rules for commas and colons. Two community packages add passive voice and weasel words.

**Writing in Word?** Go straight to [Check a Word document](#check-a-word-document).
Tested on December 22, 2026, with Vale 3.32.0 on macOS. Each of the 30 custom rules has a sample it must catch and a clean one it must leave alone. The human-written `samples/after.md` passes all of them, with one suggestion from the community packages. [CHANGELOG.md](CHANGELOG.md) has the right and wrong flags for every rule, before and after the last update.

## Three ways to use it

**1. Lint with Vale (the checker that never gets tired).** Install Vale, then add this repo as a package. In your own `.vale.ini`:

```ini
StylesPath = styles
MinAlertLevel = suggestion
Packages = https://github.com/Surefire-Panel-OG/cake-voice-linter/releases/latest/download/AITells.zip, https://github.com/Surefire-Panel-OG/cake-voice-linter/releases/latest/download/Punctuation.zip

[*.{md,txt,markdown}]
BasedOnStyles = Vale, AITells, Punctuation
```

Then `vale sync` once and `vale your-draft.md`. This route brings the rules only. It does not bring the accept list, so names such as CPARS will flag, and it does not bring the Word checker. For both, download or clone the whole repo and run from its folder, as described under Run it.

**2. Paste the voice brief.** `brief/voice-brief-short.txt` is about 1,400 characters, which fits one instruction field. Copilot: Chat settings > Personalization > Custom instructions. Claude: Settings > Your Claude > Instructions for Claude. ChatGPT: Settings > Personalization > Custom instructions. Gemini: Menu > Settings > Personal Intelligence > Instructions for Gemini. It names Acme as the example company; put your own in.

**3. Install the skill.** `skills/past-performance-rewrite/` is a `SKILL.md` folder in the shared format Claude, ChatGPT, and Gemini all accept. Upload the folder as a skill and ask for a past-performance paragraph from your source facts.

**Rolling it out to a whole team?** Read [ROLLOUT.md](ROLLOUT.md): three weeks of small steps, from one machine to every writer, with the Word route, the shared-folder route and the git route.

The paid kit adds two tools. Sound Human asks you questions, then rewrites the draft from your answers. Cold Read points at sentences that say nothing, and it changes nothing. The kit also has the full brief, the few-shot samples, the voice pass, setup instructions for every tool, and the research behind it. Every kit includes a seat at the live workshop: https://www.surefirepanel.com/voice-kit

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

No admin rights? The Windows and macOS downloads are a single program file. Put it in the `check` folder and the Word checker will find it there.

## Check a Word document

Vale does not read Word files. The checker in the `check` folder does that part. It needs Vale and nothing else.

**Windows.** Drag your draft onto `check-draft.cmd` in the `check` folder. Or double-click it and pick the draft.

**Mac.** Double-click `check-draft.command` in the `check` folder and pick the draft. macOS does not let you drop a file on it.

A report opens in your browser. It groups the flags by rule, and each one shows the sentence, what to do about it and the heading it sits under. It also gives flags per 1,000 words, so you can compare drafts of different lengths.

What it reads: .docx, .md and .txt. In a Word file it reads headings, lists, tables, text boxes, footnotes and endnotes. It reads tracked changes as if you had accepted them. It leaves out headers, footers, comments, pictures and the table of contents.

**If your drafts hold controlled unclassified information (CUI):**

- The checker does not use the network. The draft stays on your computer.
- It writes no temporary copy of the draft. The text goes from memory straight to Vale.
- It does write the report, and the report quotes your draft. The report is saved in the same folder as the draft, under the same name with "- voice report" added. Handle it the way you handle the draft, and delete it when you are done. If that folder syncs to OneDrive or SharePoint, the report syncs too.

**The first time you run it:**

- Windows may warn you about a file from the internet. Before you unzip the download, right-click the ZIP, choose Properties, tick Unblock, and click OK.
- macOS may refuse to open it. Go to System Settings > Privacy & Security and click Open Anyway. It may also ask whether Terminal can use your Documents folder. Say yes.
- Some companies block PowerShell scripts. If yours does, the Windows checker will not run, and IT has to allow it. Until then, save the section from Word as Plain Text, choose Unicode (UTF-8), and run Vale on that file.

**Tested:** the Mac checker, on macOS 27.3, with .docx files that hold headings, bullets, tables, tracked changes, footnotes and text boxes. A script built those files, so a long proposal volume saved from Word may still hold a surprise. **Not tested yet:** the Windows checker. It is written for the PowerShell 5.1 that ships with Windows, but nobody has run it on a Windows machine. If it fails for you, write to ryn@surefirepanel.com.

## Run it

From this folder:

```bash
vale sync
```
That downloads the two community packages named in `.vale.ini` (write-good for passive voice and weasel words, Readability for the Flesch scores) into `styles/`. Run it once, and again whenever you edit the `Packages` line.

**No downloads allowed on your machine?** Skip `vale sync` and run `vale --config=vale-offline.ini samples/before.md`. That runs all 30 CAKE rules with no network.

```bash
vale samples/before.md
```
You will see a long list. Then:

```bash
vale samples/after.md
```
Clean on the AITells and Punctuation rules, with one suggestion from the community packages.

Lint your own file:
```bash
vale path/to/draft.md
```

Check that Vale really read your file. The last line should say "in 1 file." If it says "in 0 files," Vale could not read that kind of file, and the clean result means nothing. That happens with .docx, with .TXT in capitals, and with a file that has no ending on its name.

Saving from Word as Plain Text? Pick the UTF-8 option. The default setting hides em-dashes from Vale. The checker in the `check` folder copes with either one.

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
vale-offline.ini                   the same 30 rules for a machine that blocks downloads
check/                             the Word checker: check-draft.cmd (Windows), check-draft.command (Mac)
brief/voice-brief-short.txt        the short voice brief, paste into any AI tool
skills/past-performance-rewrite/   a SKILL.md plus its rewrite rules
styles/AITells/*.yml               24 rules for AI tells, one per file, described below
styles/Punctuation/*.yml           6 rules for commas and colons, described below
styles/config/vocabularies/Proposals/accept.txt   words Vale should never flag (product, system, and agency names)
styles/config/vocabularies/Proposals/reject.txt   words Vale should always flag as errors
samples/before.md                  an AI-flavored past-performance paragraph (fails loudly)
samples/after.md                   the same facts written by hand (passes)
CHANGELOG.md                       what changed in each version, with the numbers
```

`vale sync` adds `styles/write-good/` and `styles/Readability/`; do not edit those, they are overwritten on the next sync.

## The rules

| Rule | Level | What it catches |
|---|---|---|
| EmDash | error | Em-dashes, double hyphens, and en-dashes used as punctuation. Ranges of times, dates and fiscal years pass, and so does a lone dash in an empty table cell |
| ChatLeftovers | error | What a chat tool leaves in a draft: "Certainly!", "Would you like me to," NEED SOURCE, links tagged utm_source=chatgpt.com, and blanks nobody filled in, such as [Name] or [number] |
| Vocabulary | warning | The word list: delve, tapestry, robust, seamless, leverage, utilize, landscape, journey, world-class, innovative, ecosystem, synergy, and about 70 more. Plain uses pass, such as "unlock the account" and "landscape crew" |
| Tells2026 | warning | The newer habits: "this matters," "looking ahead," dependable, genuine, steady, "serves as," "what actually works," "our goal is simple:", "does the heavy lifting," "let that sink in" |
| Phrases | warning | Stock phrases: "in today's fast-paced," "plays a crucial role," "we are committed to," "proven track record," "built around," "from day one," "tailored to your needs," "we would welcome the opportunity" |
| NotXButY | warning | "It's not X, it's Y," "not just X but Y," "more than just," "a staffing problem, not a process problem," "This is not a plan. It is a promise," "takes more than X. It takes Y" |
| ParticipialTails | warning | Sentences ending ", ensuring...", ", highlighting...", ", resulting in...", ", making...". Lists of -ing items pass |
| VagueAttribution | warning | "Experts say," "studies show," "widely recognized," with nobody named |
| PastedFormatting | warning | Asterisks, pound signs, and emoji bullets that came in with a chat answer. Real bold and real headings pass |
| Acronyms | warning | Any 2 to 6 capital-letter acronym used before it is defined, as "Spelled Out Name (ACRONYM)" or "ACRONYM (Spelled Out Name)." Lower-case names count. Common ones (RFP, FAR, DoD, NIST) are excepted |
| SentenceLength | warning | Any sentence over 35 words, counted the way Word counts them |
| ReadabilityGrade | warning | Flesch-Kincaid grade above 12 for the whole file |
| Exclamations | warning | More than one exclamation point in a paragraph |
| Transitions | suggestion | Furthermore, Moreover, Additionally, Ultimately, In conclusion, Thus, Notably, and friends, at the start of a sentence |
| Hedging | suggestion | arguably, generally speaking, may potentially, tends to, various, numerous, "a number of," and schedules with no schedule in them, such as "on a regular basis" or "in a timely manner" |
| Signposting | suggestion | "In this section," "as mentioned above," "let's explore," "here's why," "below is," "our approach has four parts" |
| Triplets | suggestion | Three-word lists of self-praise ("innovation, dedication, and excellence"), stock threes ("people, process, and technology"), and drumbeat threes ("new tools, new hours, and new people"). A list of plain facts, such as three cities, passes |
| ClaimWithoutProof | suggestion | "Extensive experience," "uniquely qualified," "exceed expectations" in a paragraph that holds no figure at all. Also promises with no figure in them: "with no surprises," "without disruption," and the sentence ending that sells a benefit ("so crews are back at work sooner") |
| DramaticFragments | suggestion | "The result: ...", "No handoffs. No guesswork. Just answers.", "The bid was good. The matrix wasn't." |
| ClosingSummary | suggestion | Closing headings such as Conclusion or Future Outlook, and closing lines that repeat the section ("Together, these steps ensure..."). "Executive Summary" passes |
| RhetoricalQuestions | suggestion | "So what does this mean for...?", "Why does this matter?", "Sound familiar?" |
| BoldLabelBullets | suggestion | List items that start "Label: text" or "**Label.** text", and two or more paragraphs that each open with a bold label. Fact fields ("Contract value: $4.2 million") and people's names pass |
| ColonHeadlines | suggestion | Headings shaped "Topic: Subtitle". Numbered labels ("Volume II: Technical") pass |
| UniformSentences | suggestion | A paragraph of four or more sentences whose word counts barely vary. This is the "burstiness" check, written as a Vale script rule |

### Commas and colons

These six follow the standard rules in Strunk's *The Elements of Style*, in our own words. They catch the clear cases. Vale matches patterns and does not parse grammar, so it cannot judge every comma.

| Rule | Level | What it catches |
|---|---|---|
| SerialComma | warning | A list of three or more with no comma before the last "and" or "or." It catches about two in three missing commas and stays quiet when it is not sure |
| CommaAfterYear | warning | "On May 5, 2027 the desk opens." A full date takes a comma after the year when the sentence keeps going |
| CommaSplice | warning | Two sentences joined by a comma and "however," "therefore," "nevertheless," or "consequently" |
| CommaBeforeBut | warning | "The queue is long but it moves." A comma goes before "but" when a full clause follows |
| ColonPlacement | warning | A colon between a verb and its list, or after "such as" or "including" |
| Spacing | error | A space before a comma or colon, a missing space after a comma, a doubled comma |

The short voice brief tells the model to skip en-dashes altogether. The linter is looser: it allows one between two numbers, dates, or times.

To follow a house style with no serial comma, add `Punctuation.SerialComma = NO` to `.vale.ini`.

Plus, from the packages, `write-good.Passive` and `write-good.Weasel` as suggestions, and Vale's built-in spelling check against the `Proposals` vocabulary.

## Tuning it

- **A rule annoys you.** Turn it off in `.vale.ini` under the `[*.{md,txt,markdown}]` section: `AITells.Triplets = NO`. Or change its level: `AITells.Transitions = warning`.
- **A word is fine in your shop.** Add it to `styles/config/vocabularies/Proposals/accept.txt`, one per line. Type it exactly as it should appear, because Vale then enforces that spelling. An acronym on this list no longer needs a definition, so add only the ones every reader knows.
- **Add a banned word.** Add it to `styles/config/vocabularies/Proposals/reject.txt`, one per line. Do not add it to a rule file, because an update replaces those. Keep the banned-words block in your AI tool's instructions in step with it, so the model and the checker agree.
- **Bring back a check from the packages.** `.vale.ini` turns off the noisy ones, such as write-good's wordy-phrase and adverb checks. Change `NO` to `suggestion` to see them again.
- **Change the readability ceiling.** Edit `condition: "> 12"` in `styles/AITells/ReadabilityGrade.yml`.
- **Change the sentence cap.** Edit `max: 35` in `styles/AITells/SentenceLength.yml`.
- **Multiple patterns in one rule.** Use `tokens:` with `nonword: true`. Vale joins `raw:` entries into one regex rather than treating them as alternatives, which is why every multi-pattern rule here uses `tokens`.
- **Vale 3.32 habit counts.** Vale now exposes `em_dashes`, `semicolons`, `exclamations`, `questions`, `first_person_plural`, `contractions` and `sentence_length_sd` as variables for `metric` rules, so you can write a whole-document rate rule, for example em-dashes per 100 words. The `UniformSentences` script rule here works per paragraph, which is finer.

## Updating

Your own changes belong in two places: `.vale.ini` and the folder `styles/config/vocabularies/Proposals/`, which holds the accept and reject lists. Everything else gets replaced when you update.

**You downloaded the ZIP.** Unzip the new version into a new folder. Copy your `.vale.ini` and your `Proposals` folder into it, over the ones that came with it. Then run `vale sync`, unless you use the offline setup.

**You cloned the repo.** Git will refuse to update files you have edited. Copy your `.vale.ini` and your `Proposals` folder somewhere safe. Run `git restore .vale.ini styles/config/vocabularies/Proposals`, then `git pull`, then put your copies back.

**You installed through the `Packages` line.** Run `vale sync`. It never touches `.vale.ini` or your lists.

If you keep your own `.vale.ini`, you also keep your old settings for the community packages. CHANGELOG.md says what the new ones are.

## Editor and chat integrations

- **VS Code**: the "Vale VSCode" extension (ChrisChinchilla.vale-vscode) shows alerts inline. Needs Vale 3.10 or later.
- **Claude Code, Cursor, and other agents**: `vale mcp` (Vale 3.31 and later) runs Vale as a tool an AI agent can call, with `lint_text`, `list_rules` and `test_rule`. A drafting agent can lint its own output before showing it to you.
- **Word**: use the checker in the `check` folder. There is no add-in.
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
