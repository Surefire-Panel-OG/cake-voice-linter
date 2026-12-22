# Changelog

What changed in each version of the CAKE Voice Linter. To update without losing your own settings, read [Updating](README.md#updating) in the README.

## v1.3.0 (not released yet)

**In short:** a checker for Word documents, ten new rules, far fewer false alarms, and messages that say what to do. There are now 34 rules, 28 for AI tells and 6 for commas and colons. No rule was renamed or removed, so your own `.vale.ini`, accept list and reject list keep working.

### New: check a Word document

The `check` folder holds a small checker for Windows and Mac. It reads .docx, .md and .txt, runs all 34 rules, and opens one report you can read. It uses no network and leaves no temporary copy of the draft. The report does quote the draft, and it is saved next to it. The Mac version is tested. The Windows version has not been run on a Windows machine yet.

### New rules

| Rule | What it catches |
|---|---|
| ChatLeftovers | "Certainly!", "Would you like me to," NEED SOURCE, links tagged utm_source=chatgpt.com |
| VagueAttribution | "Experts say," "studies show," with nobody named |
| PastedFormatting | Asterisks, pound signs, and emoji bullets pasted in from a chat |
| ClaimWithoutProof | "Extensive experience" and the like, in a paragraph with no figure in it |
| DramaticFragments | "The result: ...", "No handoffs. No guesswork. Just answers." |
| ClosingSummary | Closing headings such as Conclusion or Future Outlook |
| RepeatedOpenings | Three sentences in a row that start with the same word |
| ClosingLine | A last sentence that only sums up, such as "Our proven approach ensures lasting results." |
| NothingToCheck | A paragraph about "we" and "our" with no figure, date, or name in it |
| EvenParagraphs | Five paragraphs in a row that are all about the same length |

The last four look at the shape of the writing, which no word list can see. They are suggestions.

### Fixed in the first 24 rules

- **Every rule:** curly apostrophes. Word types a curved apostrophe, and four rules only knew the straight one, so "It’s not X, it’s Y" in a Word file could slip past.
- **Every message** is now one short sentence that says what to do. No message asks for a number you do not have.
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
| ClosingLine (new) | n/a | n/a | n/a | 0 | 0 | 0 |
| ClosingSummary (new) | n/a | n/a | n/a | 0 | 0 | 0 |
| ColonHeadlines | 2 | 0 | 0 | 2 | 0 | 0 |
| DramaticFragments (new) | n/a | n/a | n/a | 0 | 4 | 0 |
| EmDash | 6 | 0 | 0 | 6 | 0 | 0 |
| EvenParagraphs (new) | n/a | n/a | n/a | 0 | 0 | 0 |
| Exclamations | 1 | 0 | 0 | 1 | 0 | 0 |
| Hedging | 9 | 4 | 0 | 9 | 1 | 0 |
| NotXButY | 3 | 0 | 9 | 11 | 0 | 1 |
| NothingToCheck (new) | n/a | n/a | n/a | 0 | 8 | 0 |
| ParticipialTails | 5 | 0 | 9 | 14 | 0 | 0 |
| PastedFormatting (new) | n/a | n/a | n/a | 0 | 0 | 0 |
| Phrases | 7 | 0 | 8 | 12 | 0 | 3 |
| ReadabilityGrade | 9 | 0 | 0 | 9 | 0 | 0 |
| RepeatedOpenings (new) | n/a | n/a | n/a | 0 | 6 | 0 |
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
| **All rules** | **146** | **40** | **61** | **193** | **24** | **14** |

For the 24 rules that were in both versions, 98 of every 100 flags are right, up from 78. The rules now catch 93 of every 100 marked tells, up from 71.

Read these with care:

- One AI model wrote the made-up text and marked the tells in all of it. No person has checked its work yet.
- The rules were tuned on this same text, so expect somewhat lower numbers on yours. A second set was kept hidden from whoever edits the rules, and it has not been scored for this version yet.
- The ten new rules have no marked tells in this set, so every flag they raise counts as wrong here, right or not. That is 20 of the 24. By our reading, most of them are real.

**How often each rule speaks up.** These are plain counts, with no judgment of right or wrong. The human column is 122,000 words of federal writing: six GAO reports from 2005 to 2008, SBA and plain-language guidance, and parts of FAR 15 and 42. The AI column is 9,600 words of proposal text from two AI models that were not told what we were looking for.

| Rule | Human, v1.2.1 | Human, v1.3.0 | AI, v1.2.1 | AI, v1.3.0 |
|---|---|---|---|---|
| Acronyms | 670 | 271 | 96 | 92 |
| BoldLabelBullets | 25 | 27 | 7 | 25 |
| ChatLeftovers (new) | n/a | 0 | n/a | 0 |
| ClaimWithoutProof (new) | n/a | 0 | n/a | 0 |
| ClosingLine (new) | n/a | 2 | n/a | 2 |
| ClosingSummary (new) | n/a | 0 | n/a | 0 |
| ColonHeadlines | 1 | 1 | 23 | 2 |
| DramaticFragments (new) | n/a | 0 | n/a | 0 |
| EmDash | 94 | 94 | 0 | 0 |
| EvenParagraphs (new) | n/a | 13 | n/a | 7 |
| Exclamations | 0 | 0 | 0 | 0 |
| Hedging | 195 | 75 | 2 | 0 |
| NotXButY | 4 | 7 | 0 | 4 |
| NothingToCheck (new) | n/a | 13 | n/a | 7 |
| ParticipialTails | 4 | 11 | 0 | 0 |
| PastedFormatting (new) | n/a | 0 | n/a | 0 |
| Phrases | 38 | 10 | 0 | 0 |
| ReadabilityGrade | 8 | 8 | 0 | 0 |
| RepeatedOpenings (new) | n/a | 16 | n/a | 5 |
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
| **All rules** | **2,623** | **1,431** | **175** | **157** |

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
