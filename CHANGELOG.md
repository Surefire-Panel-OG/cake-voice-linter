# Changelog

What changed in each version of the CAKE Voice Linter. To update without losing your own settings, read [Updating](README.md#updating) in the README.

## v1.4.0 (December 22, 2026)

**In short:** the same 30 rules, taught the habits that current AI models really have. No rule was added, renamed or removed, so your own settings keep working.

We asked three current Claude models for ordinary proposal sections and never mentioned style. They hardly used "delve" or "tapestry." What they do instead is open paragraphs with a bold label, end sentences on a benefit ("so the team can focus on the mission"), promise things with no figure ("with no interruption"), and leave blanks such as [Name]. Version 1.3.0 had almost nothing for those.

### How much it catches

This is a hidden set: 40 AI passages and 20 by people, 10,600 words. The rules were finished before it was scored, and it was scored once.

| | v1.3.0 | v1.4.0 |
|---|---|---|
| Clear AI habits caught | 44 of 176 (25%) | 134 of 176 (76%) |
| The same, leaving out blanks such as [Name] | 44 of 121 (36%) | 88 of 121 (73%) |
| The same, leaving out bold labels too | 19 of 56 (34%) | 35 of 56 (62%) |
| Clear and arguable habits together, no blanks | 61 of 293 (21%) | 120 of 293 (41%) |
| Flags that were right | 96% | 92% |
| Wrong flags per 1,000 words by people | 1.4 | 2.1 |

On the older hidden set, whose AI passages were written to carry habits, it catches 70%, up from 67%.

Read these with care:

- AI models wrote the passages and marked the habits. No person has checked the marks. The two readers agreed on 77% of them.
- All the AI writing came from Claude models. Other tools may have other habits.
- Bold labels and blanks are easy to catch and there are many of them, so they lift the total. The 62% line is the fairer guide to the wording itself.
- On 122,000 words of published federal writing, the CAKE rules raised 1,443 flags, up from 1,387.

### What got stronger

- **BoldLabelBullets** catches two or more paragraphs that each open with a bold label. People's names and fact fields pass.
- **ClaimWithoutProof** catches promises with no figure in them: "with no surprises," "without disruption," "so crews are back at work sooner," "which gives the agency more time."
- **ChatLeftovers** catches blanks nobody filled in, such as [Name], [number] and [Describe one problem].
- **Phrases** adds letter openers and closers, "built around," "from day one," "long-term partner," "what success looks like," and "tailored to your needs."
- **Tells2026** adds "what actually matters," "our goal is simple:", "an honest look," and "does the heavy lifting."
- **Vocabulary** adds world-class, best-in-class, next-generation, innovative, ecosystem, synergy, paradigm, and invaluable.
- **NotXButY** adds "takes more than X. It takes Y" and "planned, not improvised."
- **Triplets** adds drumbeat threes: "new tools, new hours, and new people."
- **Hedging** adds schedules with no schedule in them: "on a regular basis," "in a timely manner."
- **Signposting** adds "our approach has four parts."
- **DramaticFragments** adds "The bid was good. The matrix wasn't."
- **ClosingSummary** adds closing lines that repeat the section, such as "Together, these steps ensure..."
- **SerialComma** is faster and no longer stops in the middle of a word.
- **Several messages** are reworded so they don't push an AI tool to make up a fact.

### Still gets past it

Wise-sounding one-liners, opening lines that set a scene, and vague claims in ordinary words. They have no fixed wording for a pattern to match. A person or an AI reviewer has to catch those.

## v1.3.0 (December 22, 2026)

**In short:** a checker for Word documents, six new rules, far fewer false alarms, and messages that say what to do. There are now 30 rules, 24 for AI tells and 6 for commas and colons. No rule was renamed or removed, so your own `.vale.ini`, accept list and reject list keep working.

On text the rules had never seen (4,900 words, with 186 marked tells), 95% of the flags were right, up from 74%. Wrong flags fell from 48 to 8. The rules found 70% of the tells, up from 64%, so they still miss some. An AI model marked the tells, and no person has checked them.

### New: check a Word document

The `check` folder holds a small checker for Windows and Mac. It reads .docx, .md and .txt, runs all 30 rules, and opens one report you can read. It uses no network and leaves no temporary copy of the draft. The report does quote the draft, and it is saved next to it. The Mac version is tested. The Windows version has not been run on a Windows machine yet.

### New rules

| Rule | What it catches |
|---|---|
| ChatLeftovers | "Certainly!", "Would you like me to," NEED SOURCE, links tagged utm_source=chatgpt.com |
| VagueAttribution | "Experts say," "studies show," with nobody named |
| PastedFormatting | Asterisks, pound signs, and emoji bullets pasted in from a chat |
| ClaimWithoutProof | "Extensive experience" and the like, in a paragraph with no figure in it |
| DramaticFragments | "The result: ...", "No handoffs. No guesswork. Just answers." |
| ClosingSummary | Closing headings such as Conclusion or Future Outlook |

### Fixed in the first 24 rules

- **Every rule:** curly apostrophes. Word types a curved apostrophe, and four rules only knew the straight one, so "It’s not X, it’s Y" in a Word file could slip past.
- **Every message** is now one short sentence that says what to do.
- **Acronyms** accepts "contracting officer's representative (COR)" and "OPF (Office of Public Fountains)" as definitions. Well-known agencies, headings in capitals, Roman numerals and publication numbers pass.
- **Triplets** fires on self-praise and on stock threes. Plain lists of facts pass.
- **SerialComma** now stays quiet unless the list is clear. It catches fewer missing commas than before (see below).
- **Vocabulary, Tells2026 and Phrases** know plain uses, such as "unlock the account," "steady-state," and "best practices" in an agency's own title. They also catch more forms of each word, and one word no longer raises two flags.
- **NotXButY** catches the quieter forms, such as "a staffing problem, not a process problem" and "This is not a plan. It is a promise."
- **ParticipialTails** knows more verbs ("resulting in," "making," "creating") and passes lists of -ing items.
- **Hedging** flags "several" and "a number of" only in front of things you could count. It adds "tend to" and "have the potential to."
- **Transitions** looks at the start of a sentence for most words, so "is thus rated" passes.
- **EmDash** passes full date ranges, dollar ranges, fiscal years, and section numbers.
- **BoldLabelBullets** catches "**Label.** text" and works in plain text files. Fact fields such as "Contract value:" pass.
- **ColonHeadlines** passes numbered labels, such as "Volume II: Technical."
- **SentenceLength** counts words the way Word does, so "41,000" and "on-call" are one word each.
- **UniformSentences** compares the spread with the average sentence length, and "U.S." no longer ends a sentence.
- **Signposting, RhetoricalQuestions, ColonPlacement, CommaAfterYear, CommaBeforeBut, CommaSplice and Spacing** got small fixes in both directions.
- **Exclamations and ReadabilityGrade** changed their message only.

### Quieter defaults for the community packages

On 122,000 words of published federal writing, write-good's wordy-phrase and adverb checks raised more flags than all the CAKE rules together. `.vale.ini` now turns those two off, along with two readability scores that repeat what ReadabilityGrade already says. Passive voice and weasel words are suggestions instead of warnings. If you keep your own `.vale.ini`, nothing changes for you until you copy these lines over.

### The numbers, before and after

**Right and wrong flags.** These come from 5,100 words: 3,200 of published federal writing, and 1,900 of made-up proposal text written to carry AI habits. The tells were marked before the rules were changed. "Missed" means a marked tell that the rule did not flag.

| Rule | v1.2.1 right | v1.2.1 wrong | v1.2.1 missed | v1.3.0 right | v1.3.0 wrong | v1.3.0 missed |
|---|---|---|---|---|---|---|
| Acronyms | 15 | 11 | 0 | 14 | 0 | 1 |
| BoldLabelBullets | 3 | 0 | 3 | 6 | 0 | 0 |
| ChatLeftovers (new) | n/a | n/a | n/a | 0 | 0 | 0 |
| ClaimWithoutProof (new) | n/a | n/a | n/a | 0 | 1 | 0 |
| ClosingSummary (new) | n/a | n/a | n/a | 0 | 0 | 0 |
| ColonHeadlines | 2 | 0 | 0 | 2 | 0 | 0 |
| DramaticFragments (new) | n/a | n/a | n/a | 0 | 4 | 0 |
| EmDash | 6 | 0 | 0 | 6 | 0 | 0 |
| Exclamations | 1 | 0 | 0 | 1 | 0 | 0 |
| Hedging | 9 | 4 | 0 | 9 | 1 | 0 |
| NotXButY | 3 | 0 | 9 | 11 | 0 | 1 |
| ParticipialTails | 5 | 0 | 9 | 14 | 0 | 0 |
| PastedFormatting (new) | n/a | n/a | n/a | 0 | 0 | 0 |
| Phrases | 7 | 0 | 8 | 12 | 0 | 3 |
| ReadabilityGrade | 9 | 0 | 0 | 9 | 0 | 0 |
| RhetoricalQuestions | 0 | 0 | 3 | 3 | 0 | 0 |
| SentenceLength | 7 | 0 | 0 | 7 | 0 | 0 |
| Signposting | 5 | 0 | 2 | 6 | 0 | 1 |
| Tells2026 | 10 | 1 | 0 | 9 | 0 | 1 |
| Transitions | 10 | 8 | 0 | 10 | 0 | 0 |
| Triplets | 7 | 14 | 0 | 7 | 0 | 0 |
| UniformSentences | 5 | 0 | 0 | 5 | 1 | 0 |
| VagueAttribution (new) | n/a | n/a | n/a | 0 | 1 | 0 |
| Vocabulary | 22 | 0 | 13 | 31 | 2 | 4 |
| ColonPlacement | 5 | 0 | 1 | 6 | 0 | 0 |
| CommaAfterYear | 3 | 0 | 0 | 3 | 0 | 0 |
| CommaBeforeBut | 3 | 0 | 5 | 8 | 0 | 0 |
| CommaSplice | 1 | 0 | 3 | 3 | 0 | 1 |
| SerialComma | 4 | 2 | 5 | 7 | 0 | 2 |
| Spacing | 4 | 0 | 0 | 4 | 0 | 0 |
| **All rules** | **146** | **40** | **61** | **193** | **10** | **14** |

In short, 95 of every 100 flags are right, up from 78. The rules now catch 93 of every 100 marked tells, up from 71.

Read these with care:

- One AI model wrote the made-up text and marked the tells in all of it. No person has checked its work yet.
- The rules were tuned on this same text, so expect somewhat lower numbers on yours. A second set was kept hidden from whoever edits the rules, and it has not been scored for this version yet.
- The new rules have no marked tells in this set. By our reading, most of their six "wrong" flags are real tells that nobody had marked.

**How often each rule speaks up.** These are plain counts, with no judgment of right or wrong. The human column is 122,000 words of federal writing: six GAO reports from 2005 to 2008, SBA and plain-language guidance, and parts of FAR 15 and 42. The AI column is 9,600 words of proposal text from two AI models that were not told what we were looking for.

| Rule | Human, v1.2.1 | Human, v1.3.0 | AI, v1.2.1 | AI, v1.3.0 |
|---|---|---|---|---|
| Acronyms | 670 | 271 | 96 | 92 |
| BoldLabelBullets | 25 | 27 | 7 | 25 |
| ChatLeftovers (new) | n/a | 0 | n/a | 0 |
| ClaimWithoutProof (new) | n/a | 0 | n/a | 0 |
| ClosingSummary (new) | n/a | 0 | n/a | 0 |
| ColonHeadlines | 1 | 1 | 23 | 2 |
| DramaticFragments (new) | n/a | 0 | n/a | 0 |
| EmDash | 94 | 94 | 0 | 0 |
| Exclamations | 0 | 0 | 0 | 0 |
| Hedging | 195 | 75 | 2 | 0 |
| NotXButY | 4 | 7 | 0 | 4 |
| ParticipialTails | 4 | 11 | 0 | 0 |
| PastedFormatting (new) | n/a | 0 | n/a | 0 |
| Phrases | 38 | 10 | 0 | 0 |
| ReadabilityGrade | 8 | 8 | 0 | 0 |
| RhetoricalQuestions | 0 | 0 | 0 | 0 |
| SentenceLength | 705 | 662 | 3 | 3 |
| Signposting | 7 | 2 | 0 | 0 |
| Tells2026 | 5 | 1 | 0 | 0 |
| Transitions | 190 | 100 | 1 | 0 |
| Triplets | 460 | 27 | 32 | 4 |
| UniformSentences | 9 | 6 | 5 | 5 |
| VagueAttribution (new) | n/a | 8 | n/a | 0 |
| Vocabulary | 89 | 55 | 0 | 0 |
| ColonPlacement | 2 | 2 | 0 | 0 |
| CommaAfterYear | 0 | 0 | 0 | 0 |
| CommaBeforeBut | 1 | 1 | 0 | 0 |
| CommaSplice | 1 | 0 | 0 | 0 |
| SerialComma | 113 | 17 | 6 | 1 |
| Spacing | 2 | 2 | 0 | 0 |
| **All rules** | **2,623** | **1,387** | **175** | **136** |

Two things to know:

- Newer AI models use fewer of the old words. On the AI text, Vocabulary and Phrases found nothing in either version. A clean report does not mean a person wrote it.
- SerialComma traded reach for quiet. On 317 real lists with the last comma taken out, it caught 246 before and 207 now. In exchange, its flags on the human text fell from 113 to 17.

## v1.2.1, December 22, 2026

- Added `vale-offline.ini`, which runs every CAKE rule with no `vale sync` and no network. The older advice, to delete the `Packages` line, stopped with an error.
- README and ROLLOUT: an acronym on the accept list no longer needs a definition, so add only the ones every reader knows.
- ROLLOUT: a warning that the old Word scripts leave a copy of the draft in a temp folder.

## v1.2.0, December 22, 2026

- Added six comma and colon rules: SerialComma, CommaAfterYear, CommaSplice, CommaBeforeBut, ColonPlacement, Spacing. That made 24 rules.
- EmDash passes simple ranges. Acronyms skips clock times and mailing addresses. Phrases adds "here's the thing."

## v1.1.0, December 22, 2026

- New license: PolyForm Shield 1.0.0, in place of MIT.
- Every alert carries the CAKE Voice Linter name and a link to the kit.
- Added ROLLOUT.md and the test suite.
- UniformSentences got less touchy. "PM" came off the Acronyms exceptions. Signposting leaves "the following year" alone.

## v1.0.0, December 22, 2026

- First release: 18 rules, the short voice brief, and the past-performance skill.
