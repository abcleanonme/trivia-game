# Question pipeline run history

The writer and reviewer tasks each append a row per run. Rules live in writer-rules.md and reviewer-rules.md next to this file.

## Writer

| Run date | PR | Questions | Outcome |
|---|---|---|---|
| 2026-11-16 | #13 "Weekly questions 2026-11-16 (400, unreviewed)" | 400 (thin categories: Science, History, Geography, Movies, Art, Nature, Books, Tech, Sports, TV, Music) | Reviewer kept 372 and removed 28 duplicates of OpenTDB facts. Folded into #15 and merged to main on 2026-11-22. |
| 2026-11-22 | #24 "Weekly questions 2026-11-22 (400, unreviewed)" | 400 (General 100; Food, Space, Human Body, Words, Holidays, Brands 40 each; Mythology 20, Vehicles 15, Comics 15, Cartoons 10). 207 easy, 153 medium, 40 hard | Reviewed 2026-11-22: 379 kept (8 fixed, 92 difficulty relabels, mostly hard/medium down to easier), 21 removed as duplicates of facts already in the bank. Now 262 easy, 108 medium, 9 hard. Open, not merged. |
| 2026-11-23 | #29 "Weekly questions 2026-11-23 (400, unreviewed)" | 400 (General 100; Food, Space, Human Body, Words, Holidays, Brands 40 each; Mythology 20, Vehicles 15, Comics 15, Cartoons 10). 223 easy, 142 medium, 35 hard | Reviewed 2026-11-25: 388 kept (3 fixed, 10 relabeled from hard or easy to medium), 12 removed as duplicates of facts already in the bank. Now 215 easy, 147 medium, 26 hard. Folded into the 2026-11-28 bulk-review PR with #33, since both conflicted with main. |
| 2026-11-30 | #PRNUM "Weekly questions 2026-11-30 (400, unreviewed)" | 400: 380 in originals-ai.json (General 100; Tech 45, Sports 37, Vehicles 29, Words 26, Books 18, Food 18, Geography 17, Music 16, Science 13, Human Body 11, Space 10, Comics 7, Brands 6, History 5, Mythology 5, Nature 5, Holidays 4, Cartoons 4, TV 3, Art 1) plus 20 event top-ups in events.json (New Year Countdown 10, Dream Week 10). 172 easy, 175 medium, 53 hard | Open, awaiting reviewer |

## Reviewer

| Run date | PRs reviewed | Backlog reviewed | Outcome |
|---|---|---|---|
| 2026-11-18 | #13 | Part of the PR #7 backlog | Removed 28 duplicates from #13. About 608 backlog questions still unreviewed on 2026-11-22. |
| 2026-11-22 | #24 | 150 (Books and Nature, oldest first) | #24: 379 kept (8 fixed, 92 relabeled easier), 21 duplicates removed. Backlog: 128 kept (7 fixed, 19 relabeled), 22 removed (18 duplicates, 4 minutiae or giveaways). 458 backlog questions still unreviewed. |
| 2026-11-25 | #29 | 150 (Nature and Sports, oldest first), stacked on #25 | #29: 388 kept (3 fixed, 10 relabeled), 12 duplicates removed. Backlog: 136 kept (5 fixed, 35 relabeled, mostly down to easier), 14 removed (7 duplicates, 7 minutiae or ambiguous). 308 backlog questions still unreviewed. |
| 2026-11-28 | #29 and #33 folded onto main | Last 308 (Tech, TV, Pop Culture, a few Cartoons and Sports) | Backlog: 272 kept (8 fixed, 46 relabeled, 42 moved to the right category: animated to Cartoons, video games to Games, pre-2022 Pop Culture to TV/Music/Movies), 36 removed (24 duplicates of bank or event facts, 12 giveaways or minutiae). originals-ai.json now has no unreviewed entries. |
| 2026-11-28 | OpenTDB hard re-rate | All 3,062 hard opentdb.json questions | 983 kept as hard, 207 relabeled medium, 27 relabeled easy, 1,845 removed (mostly Games item stats and release years, plus obscure dates and credits and a few wrong or outdated facts, e.g. Cleveland as the only non-consecutive president, Rooney as England's top scorer). 195 Anime, Pop Culture and 80s/90s/Spooky event questions were kept as hard so those pools stay above the test minimums (150 per established category, 50 per event) until bulk batches refill them. Added 12 reviewed 2022+ Pop Culture questions to originals-ai.json. opentdb.json 4,483 -> 2,638. |

## Notes for future runs

- The most common problem in drafts is restating a fact OpenTDB already has. Dedupe hard.
- From 2026-11-22 on (rules rewritten for easier questions): General gets 100 a week, about 55% are easy, and new categories (Food, Space, Human Body, Words, Holidays, Brands) get 40 each until they reach 150.
- 2026-11-22 writer run: the bank already covers most obvious easy facts (about half of first drafts were duplicates), so draft extra and check every draft against the bank before choosing the 400. Easy Words and Brands questions ran short, so those came in nearer 45% easy.
- 2026-11-22 reviewer run: the writer labeled many common-knowledge questions medium or hard (only 9 hard survived in #24), so the writer should aim harder when it means hard. Backlog drafts always put the answer first; that is fine because the app shuffles choices.
- 2026-11-23 writer run: about 480 drafted and about 140 dropped as repeats of bank facts (General and Human Body basics are nearly all taken: baby animal names, group names, color mixing, currencies, famous firsts). Future General drafts should go for less obvious everyday facts. Stacked on #24, so #24 should merge first.
- 2026-11-25 reviewer run: the 11-23 writer batch was mostly clean; the misses were same-fact repeats phrased the other way round (e.g. "What do tadpoles become?" vs "What is a baby frog called?", "Roman numeral for 10" vs "What is X?"). Check reversed question/answer pairs too. The backlog branch is stacked on #25 so it does not re-review #25's questions; merge #25 before it.
- 2026-11-28 reviewer run: Pop Culture drafts drifted pre-2022 (Squid Game S1, Ted Lasso, BTS, MCU) and many video game questions were filed as Pop Culture; Games is the right home. Questions whose prompt contains the answer ("set at Downton Abbey", "Rick and Morty") were dropped as giveaways.
- 2026-11-30 writer run: counting the bulk files (PR #38) and the bulk-review copies, every category was already past 150 and the famous facts in Mythology, Art, Holidays, Brands, Cartoons, TV and Comics are nearly all taken, so the 280 non-General questions went wherever drafts survived dedupe (Tech, Sports, Vehicles, Words, Geography, Music, Food). About 1,100 drafted for 400 kept. The stock checker (scripts/bulk_questions.py) misses many same-fact repeats with different wording, so a second pass matched rare prompt words against the bank and removed about 120 more. Thin areas that still yielded well: jobs and legal/finance terms, file types and keyboard shortcuts, car and plane parts, sports equipment and rules, US state nicknames, music terms, cooking methods. Easy came in at 43% because easy facts are the most saturated.
