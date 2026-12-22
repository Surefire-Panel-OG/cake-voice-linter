# Known issues

## Open in v1.4.0

- **The Windows Word checker has never been run on Windows.** It was read line by line against the tested Mac version, and that is all.
- **One alert on the clean sample.** write-good.Passive flags "was fixed" in the third paragraph of `samples/after.md`. It is a suggestion, and the suite allows it.
- **SerialComma misses about one in three missing commas.** It stays quiet on a three-part list of longer items, such as "tablets, spare batteries and a printed map," because the same shape often is not a list.
- **Acronyms counts every use.** One undefined acronym used ten times raises ten alerts. The Word checker folds them into one line. In a .md file the definition has to come before the first use.
- **ClaimWithoutProof only looks for figures.** A paragraph that proves its claim with a name and no number still gets flagged, as a suggestion.
- **ClaimWithoutProof cannot tell a sales line from a plain reason.** "Crews carry spare parts, so fountains are back sooner" and "The form is long, so search time can run past review time" look the same to it. It is a suggestion. Add the figure if there is one, and move on if it is only a reason.
- **ChatLeftovers flags a form's own blanks.** "[insert sheet numbers]" in a clause you copied from the FAR gets flagged as a blank to fill in.
- **"Innovative" and "in a timely manner" are in the solicitation, too.** Agencies write both. When you are quoting the agency, leave the words alone.
- **No rule can see a wise-sounding one-liner.** "Whatever they can't find, the evaluator won't either" has no word or shape that a pattern can hold on to. The same goes for an opening line that sets a scene. A person or an AI reviewer has to catch those.
- **"Phase 1: Staff answer calls" passes as a bullet.** BoldLabelBullets treats a numbered label as something the solicitation asked for.

## History

Everything below describes v1.2.1 and earlier. Some of it no longer holds.

Fixed on December 22, 2026, same day as the report below, in the rules themselves:

- UniformSentences: cutoff lowered from 3.5 to 2.5 words of spread, so clean prose with sentences of 14, 12, 8, and 7 words no longer trips it. The rule still fires on the fixture paragraphs (spread under 0.5).
- Acronyms: `PM` removed from the exception list. "The PM plan" now raises an undefined-acronym warning, which matches the house rule to spell out "proposal manager."
- Signposting: `the following` now matches only when a section, step, point, item, list, table, or paragraph follows it, so "the following year" passes.
- EmDash: number, time, weekday, and month ranges pass, and so does a lone dash in an empty table cell.
- Acronyms: clock times (1:00 PM) and the state in a street address pass.
- Vocabulary, Tells2026: "landscape" as page orientation, "show up late," and "name it" pass.

Known limits of the new Punctuation rules:

- SerialComma cannot tell a list from a pair. "The critic pass, flags everything and changes nothing" can trip it. In a test on about 160 real flags, roughly 1 in 10 was wrong, mostly in dense reference tables. Read the sentence before you add the comma.
- SerialComma misses three-part lists whose items run past one word.
- CommaSplice only looks for "however," "therefore," "nevertheless," and "consequently."

The original report, kept for the record:


Recorded Dec 22, 2026 with Vale 3.32.0. No rule file was changed to make the suite pass.

## Blocking a clean run of samples/after.md

The task for this suite says `samples/after.md` should raise zero alerts. It raises five today. The suite allows exactly these five, through `known_exceptions` in `expected.json`, and fails on anything else.

1. **AITells.UniformSentences fires on the clean sample.** The opening paragraph has four sentences of 14, 12, 8, and 7 words. The spread is about 2.9 words, under the rule's 3.5 cutoff, so the rule calls it uniform. A reader would not. The paragraph that trips it:

   > The desk takes about 41,000 tickets a month from 310,000 VA staff. We inherited a 71 percent first-call resolution rate. In September 2026 it was 88 percent.

   The fix belongs to whoever owns the rules: lower the cutoff, or require five or more sentences before the rule judges a paragraph. Rewriting the sample would hide the problem.

2. **Readability.FleschReadingEase** scores the sample at 65.47 against a target above 70.
3. **Readability.GunningFog** scores it at 10.13 against a target below 10.
4. **write-good.TooWordy** flags "it was" in "In September 2026 it was 88 percent."
5. **write-good.Passive** flags "was fixed" in the third paragraph.

Items 2 to 5 come from the community packages, set to suggestion or warning in `.vale.ini`. They are config choices, not bugs.

## Noise seen while testing, not blocking

Every rule can be made to fire, and every rule stays quiet on its clean fixture. These are places where a rule fires on prose a proposal manager would keep. Each was checked with Vale.

- **Acronyms lets "PM" through.** `PM` is on the rule's exception list, so "the PM plan" raises nothing. The CAKE house rule is to spell out "proposal manager" and never write PM.
- **Signposting fires on "the following year".** The token `the following` has no context, so it catches time phrases as well as announcements.
- **Triplets fires on real lists.** "Agents in Boise, Austin, and Denver take calls" is flagged as a rule-of-three. The rule is a suggestion, so this is noise rather than an error.
- **Double hits.** "a testament to" fires both Phrases and Vocabulary, and so does "game changer". The before sample counts are inflated by this.
