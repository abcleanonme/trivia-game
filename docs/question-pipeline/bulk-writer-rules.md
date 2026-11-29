# Bulk question writer rules

Separate from the weekly writer (writer-rules.md). Goal (Dillon, 2026-11-28): every category
reaches about **1,000 questions**, roughly equal across categories, so players can stick to the
categories they like. Thinnest categories first.

## Where bulk questions live

- One file per category: `App/Resources/bulk-<category>.json` (lowercase, spaces to dashes:
  `bulk-human-body.json`). The app loads every one that exists after the other bank files
  (`QuestionBank.bulkFileNames`), so a new file needs no code change.
- Same schema as originals-ai.json: category, difficulty, prompt, choices, correctIndex,
  source `"Quizio original (AI-drafted, bulk)"`, reviewed. The writer always sets
  `"reviewed": false`; only the reviewer sets true.
- `python3 scripts/bulk_questions.py add <Category> <draft>` checks a draft against the whole bank
  (including events.json and every other bulk file), rejects schema problems and duplicates, and
  appends the rest. `stats` prints counts per category and difficulty.

## Targets per category

About 40% easy, 40% medium, 20% hard (Dillon: lean easy/medium, and hard must really be hard).
For 1,000 total that is about 400 / 400 / 200 including what the category already has, so
categories that already have lots of hard questions get new easy and medium only.

- easy: most adults know it or can work it out.
- medium: a casual fan, or a good guess between plausible options.
- hard: genuinely tough but about a well-known subject; something an enthusiast knows.
  Never trivia-nerd minutiae: exact dates, stats, model numbers, minor characters, release days.

## Writing

- 4 choices, exactly one defensibly right, distractors of the same type, no "all/none of the above",
  no trick wording, nothing likely to change soon (records, "current", living people's ages).
- Only facts you are highly confident in. Dedupe by fact, not wording.
- Pop Culture stays 2022 or later. Anime and manga only in Anime. Cartoons = animated shows/films,
  Comics = comic books and strips.

## Batches and review

- One PR per batch of about 250 questions in one category, titled
  "Bulk questions: <Category> batch N (count, unreviewed)". Batches for different categories touch
  different files, so they can merge in any order.
- The reviewer thread ("Review bulk question batches") checks every unreviewed entry the PR adds,
  pushes fixes to the PR branch, and sets reviewed true. Merge only after review.

## Lessons from review

- Books batch 1 (reviewer): most removals were reverse repeats, e.g. "Which Bram Stoker novel features a count?" when the bank already asks "Who wrote Dracula?". The checker now rejects these (an existing answer named in the prompt and this answer named in the existing prompt). Hard should come from opening lines, settings and minor-but-famous details, not author/title flips.
- Space batch 1 (reviewer): don't label as easy what a casual adult wouldn't know (meteoroid, zenith, agency acronyms). No distractor that is also technically true. No two questions in a batch where one prompt gives away the other's answer, and no same-fact pairs inside a batch. Skip giveaways where the answer is in the prompt.
- Human Body batch 1 (reviewer): medical terms and "who discovered" facts collide with OpenTDB most, so check them hardest (the checker now prints WARN lines for same-answer matches). Specialist anatomy (villi, cilia, SA node, rods/cones) is hard, not medium.
- Words batch 1 (reviewer): famous "hard" facts (Rosetta Stone, runes, Norman Conquest, Webster) are medium. Watch for distractors that are also valid answers ("cactuses").

- Holidays and Food batch 1 (reviewer): the biggest loss was giveaways ("main ingredient in apple crumble", "Which holiday honors fathers"). "Main ingredient in X" works only when X doesn't name it; the checker now prints a WARN when an answer word appears in the prompt. Fuzzy repeats of bank/event facts (Eid al-Fitr, Seder, Bastille Day) also slip past the word-overlap check, so search the bank for the answer before keeping a question.

## Batch log

| Date | PR | Category | Added (easy/medium/hard) | Category total after |
|---|---|---|---|---|
| 2026-11-28 | #38 | Space | 280 drafted; reviewed: 265 kept (80/132/53) | 341 |
| 2026-11-28 | #38 | Human Body | 255 drafted; reviewed: 232 kept (85/82/65) | 309 |
| 2026-11-28 | #38 | Words | 247 drafted; reviewed: 233 kept (85/118/30) | 312 |
| 2026-11-28 | #38 | Holidays | 234 drafted; reviewed: 195 kept (61/95/39) | 274 |
| 2026-11-28 | #38 | Food | 306 drafted; reviewed: 279 kept (76/164/39) | 359 |
| 2026-11-28 | #38 | Brands | 267 drafted; reviewed: 253 kept (87/125/41) | 333 |
| 2026-11-28 | #38 | Mythology | 261 drafted; reviewed: 244 kept (47/138/59) | 338 |
| 2026-11-28 | #38 | Vehicles | 264 written, 251 kept (97/116/38) | 353 |
| 2026-11-28 | #38 | Comics | 250 written, 244 kept (80/123/41) | 347 |
| 2026-11-28 | #38 | Cartoons | 265 written, 258 kept (115/105/38) | 369 |
| 2026-11-28 | #38 | Anime | 238 written, 234 kept (87/107/40) | 408 |
| 2026-11-28 | #38 | Pop Culture | 166 written, 151 kept (63/59/29) | 333 |
| 2026-11-28 | #38 | Art | 197 written, 194 kept (57/90/47) | 386 |
| 2026-11-28 | #38 | Nature | 271 written, 260 kept (87/131/42) | 475 |
| 2026-11-28 | #38 | Books | 189 written, 140 kept (52/63/25) | 383 |
| 2026-11-28 | #38 | Sports | 168 written, 151 kept (60/60/31) | 433 |
| 2026-11-28 | #38 | TV | 182 written, 180 kept (67/85/28) | 467 |
| 2026-11-28 | #38 | Tech | 135 written, 119 kept (53/46/20) | 413 |
| 2026-11-28 | #38 | Movies | 192 written, 182 kept (68/81/33) | 503 |
| 2026-11-28 | #38 | Science | 181 written, 161 kept (64/64/33) | 537 |
| 2026-11-28 | #38 | Geography | 211 written, 205 kept (65/92/48) | 584 |
| 2026-11-28 | #38 | Music | 200 written, 193 kept (78/89/26) | 665 |
| 2026-11-28 | #38 | History | 197 written, 187 kept (50/92/45) | 667 |
| 2026-11-28 | #38 | General | 80 written, 71 kept (29/22/20) | 646 |
| 2026-11-28 | #38 | Games | 108 written, 104 kept (49/53/2) | 1184 |
| 2026-11-29 | #38 | Holidays (round 2) | 99 written, 92 kept | 366 |
| 2026-11-29 | #38 | Human Body (round 2) | 97 written, 90 kept | 399 |
| 2026-11-29 | #38 | Words (round 2) | 88 written, 85 kept | 397 |
| 2026-11-29 | #38 | Brands (round 2) | 49 written, 41 kept | 374 |
| 2026-11-29 | #38 | Pop Culture (round 2) | 76 written; pre-2022, so 71 moved (25 General, 24 TV, 14 Music, 4 Words, 4 Movies), 5 dropped | 333 |
| 2026-11-29 | #38 | Mythology (round 2) | 45 written, 31 kept | 369 |
| 2026-11-29 | #38 | Space (round 2) | 29 written, 16 kept | 357 |
| 2026-11-29 | #38 | Food (round 2) | 67 written, 55 kept | 414 |
| 2026-11-29 | #38 | Vehicles (round 2) | 52 written, 32 kept | 385 |
| 2026-11-29 | #38 | Comics (round 2) | 74 written, 60 kept | 407 |
| 2026-11-29 | #38 | Cartoons (round 2) | 46 written, 32 kept | 401 |
