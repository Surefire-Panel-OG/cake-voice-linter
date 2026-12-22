# Rolling it out at your company

This is the long version of "how do we actually use this." It is written for the proposal manager who owns the voice, on a team of anywhere from two writers to forty. Plan on three weeks of small steps rather than one big launch day. Nothing here needs IT beyond installing one program on each writer's machine.

The three things you are setting up, in order:

1. **A voice brief that stays put.** One block of text that tells every AI tool how your company writes, saved where it applies to every draft instead of pasted into every chat.
2. **A checker that never gets tired.** Vale, running this rule set, so every draft gets the same read before a human sees it.
3. **A skill for the repeatable job.** The past-performance rewrite, installed once, used by everyone.

## Before you start

- **Name an owner.** One person holds the brief, the vocabulary file and the rule settings. Everybody else uses copies. Without an owner you will have five briefs in a month.
- **Pick the tool your team drafts in.** Copilot, Claude, ChatGPT, or Gemini. If it is more than one, the brief goes in each, but the checker is the same for all.
- **Pull three of your best sections.** Finished, submitted, won if you have them. You will use them to test the checker and to tune the vocabulary. Nothing in this repo needs them uploaded anywhere.

## Week 1: one person, one machine

The owner does this alone. The point is to see the alerts on your own prose before anyone else does.

1. **Install Vale.** macOS: `brew install vale`. Windows: `winget install -e --id errata-ai.Vale`. Anything else: a download from https://github.com/vale-cli/vale/releases. Check it with `vale --version`; you want 3.10 or later.
2. **Get this repo.** Either clone it, or click the green Code button on GitHub, Download ZIP, and unzip it into a folder you keep, for example `Documents/voice-linter`.
3. **Run the samples.** From that folder, `vale sync` once (it fetches two community packages for passive voice and readability), then `vale samples/before.md`. You should see a long list. Then `vale samples/after.md`, which should be close to clean. If your network blocks downloads, skip `vale sync` and use the offline setup that ships in this folder: `vale --config=vale-offline.ini samples/before.md`. It runs all 24 CAKE rules with no network. To make it permanent, rename `vale-offline.ini` to `.vale.ini`, replacing the old one.
4. **Run your own section.** Save one of your three sections as a `.md` or `.txt` file and run `vale yourfile.md`. If it is a Word file, convert it first: `pandoc "Section 3.docx" -t gfm -o section3.md` (pandoc installs with `brew install pandoc` or from pandoc.org). Read every alert. Decide which ones a good editor at your shop would agree with.
5. **Tune the vocabulary.** Open `styles/config/vocabularies/Proposals/accept.txt` and add, one per line, the product, system, agency, and people names that got flagged. Type each one exactly as it should appear, because Vale then holds writers to that spelling and those capitals. Be choosy with acronyms: once one is on this list, the linter stops asking for its definition. Add only the ones every evaluator knows, and leave the rest off so the Acronyms rule keeps working.
6. **Turn off what you disagree with.** In `.vale.ini`, under the `[*.{md,txt,markdown}]` line, add a line like `AITells.Triplets = NO` for any rule that annoys you, or change a level with `AITells.Transitions = warning`. Keep EmDash, Vocabulary, NotXButY, and ParticipialTails on. Those four are the tells evaluators notice.
7. **Record the numbers.** Alerts per 1,000 words on the three sections. Write them down. That is your baseline, and the only measure of whether this is working.

## Week 2: the brief

1. **Open `brief/voice-brief-short.txt`.** It names Acme as the company and federal evaluators as the reader. Change the company name. Change the reader if yours is a state agency, a prime contractor or a commercial buyer. Keep the rest unless you disagree with it.
2. **Put it where it stays.** These are the personal fields, one per writer. Each writer pastes the same text.
   - Microsoft 365 Copilot: the "..." menu top right > Chat settings > Personalization > Custom instructions > Edit instructions > paste > Save.
   - Claude: Settings > Your Claude > Instructions for Claude.
   - ChatGPT: Settings > Personalization > Custom instructions, with Enable customization on.
   - Gemini: Menu > Settings > Personal Intelligence > Instructions for Gemini > Add. Personal accounts only; entries expire after 18 months, so put a reminder in your calendar.
3. **Test it.** Ask the tool for a past-performance paragraph from a few facts. Save the result as a file and run Vale on it. A tool that has the brief should score far lower than one that does not. If it does not, the brief did not save, or the tool is ignoring it in that surface (Word add-ins and workspace apps often have their own instruction field).
4. **Decide the shared container.** Personal fields are per writer, which means they drift. For a team voice you want one place everyone draws from: a Copilot agent built in Agent Builder, a Claude project, a shared ChatGPT project, or a Gemini skill. Each takes the brief as its instructions and your three sections as its files. That setup, with the full brief, the samples and the rewrite pass, is what the paid kit walks through tool by tool.

## Week 3: the team

1. **Share the folder, not the instructions.** Put the whole repo folder on SharePoint, OneDrive, a shared drive, or your git server. Writers copy it; the owner edits it. When the owner changes `accept.txt` or `.vale.ini`, everyone re-copies, or you keep it in git and they pull.
2. **Each writer installs Vale** (step 1 above) and runs `vale sync` once in their copy.
3. **Give each writer one of three ways to run it.**
   - Writers who draft in Markdown or a text editor: the Vale extension for VS Code (search "Vale VSCode" in Extensions) shows alerts inline as they type. Point it at the shared `.vale.ini`.
   - Writers who draft in Word: a two-line script saved on their desktop. On macOS or Linux, `lint.sh`:
     ```bash
     pandoc "$1" -t gfm -o /tmp/draft.md && vale /tmp/draft.md
     ```
     On Windows, `lint.ps1`:
     ```powershell
     pandoc $args[0] -t gfm -o $env:TEMP\draft.md; vale $env:TEMP\draft.md
     ```
     Both scripts leave a plain-text copy of the draft in a temp folder. If the draft holds controlled unclassified information (CUI), do not use them. Save the section from Word as Plain Text (UTF-8) in the same approved folder as the draft, run `vale` on that file, and delete it when you are done. Otherwise, run the script with the Word file as the argument. Alerts show line numbers in the converted file, so the writer reads the alert text and searches Word for the phrase.
   - Writers who draft inside an AI tool: ask the tool to run the critic itself. Paste the alert list back into the chat with "Fix these and keep every fact." That closes the loop without leaving the tool.
4. **Set the rule of the road.** One sentence, from the owner, in writing: "Run Vale before you send a section to review. Fix the errors. Read the warnings and decide." Alerts are flags for a human, not verdicts. A "furthermore" is sometimes right.
5. **Install the skill.** `skills/past-performance-rewrite/` is a folder with a `SKILL.md` and a `rewrite-rules.md`. Change Acme to your company in both. Then upload the folder as a skill in the tool you use.
   - Claude: Settings > Capabilities > turn on Create and edit files > Customize > Skills > Upload a skill, as a zip of the folder.
   - ChatGPT: Plugins > Skills, on Business and Enterprise.
   - Gemini: Customize > Skills > Create. Paste the SKILL.md text as the instructions and attach rewrite-rules.md.

   Invoke it by name when someone needs a past-performance paragraph from raw facts.

## For teams that already use git or CI

- **Pre-commit.** Add Vale as a hook so a commit with errors is refused. The Vale docs have a ready `pre-commit` config; point it at your `.vale.ini`.
- **GitHub Actions or Azure Pipelines.** The official `errata-ai/vale-action` runs on every pull request and comments the alerts inline. Set it to fail only on errors at first, so warnings do not block people.
- **Agents that draft for you.** Vale 3.31 and later ships `vale mcp`, which lets an AI agent call the linter as a tool. A drafting agent can lint its own output and fix it before a person sees it. If someone on your team builds internal tools on Claude or OpenAI, this is the first thing to wire in.
- **Keep the package current.** Teams that install through the `Packages` URL get updates with `vale sync`. Teams that copied the folder need to pull or re-download. Either way, re-run the samples after an update and check that your `accept.txt` is still in place (syncing never touches it).

## Keeping it alive

- **Monthly, the owner** re-runs the three baseline sections, compares alerts per 1,000 words to the week-one number, and reads `accept.txt` for terms that no longer belong.
- **When a new tell shows up** (every model release brings one), add a line under `tokens:` in `Vocabulary.yml` or `Phrases.yml`. Add the same word to the banned list in your brief, so the model and the checker agree. The rule file is plain text; a change is one line.
- **When a rule is wrong for you**, turn it off in `.vale.ini` rather than deleting the file, so an update does not bring it back by surprise.
- **Tell people what changed.** One line in the team channel each time: "Added FedRAMP and three product names to accept. Turned Triplets down to suggestion."

## What this does not do

It does not detect AI writing and it will not make a draft pass a detector. Detectors are wrong in both directions and your evaluators are not running one. It does not fix anything; it points. The fixing is the rewrite pass in the kit, or a human with ten minutes. And it does not know your facts. A paragraph can pass every rule and still be wrong about the contract value.

## If you are stuck

Write to ryn@surefirepanel.com with the alert text and the sentence it fired on. If the rule is wrong, it gets fixed in the next release. If you would rather have the whole setup done for you, in your tools, from your own winning sections, that is what Surefire Panel does: https://calendly.com/ryn-surefirepanel/30min
