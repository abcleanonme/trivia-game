# Game Center setup (App Store Connect)

The Friends tab's leaderboards read and post to these Game Center
leaderboards. Until they exist in App Store Connect, each board in the app
says "This leaderboard isn't live yet" and posting fails quietly (it retries
on the next refresh). Challenges don't need any of this.

App Store Connect → Apps → Quizio → Services → Game Center → Leaderboards → +.
The ID must match exactly (see `FriendBoard.leaderboardID`).

| Reference name   | Leaderboard ID                      | Type                    | Score submission | Sort         | Format  |
|------------------|-------------------------------------|-------------------------|------------------|--------------|---------|
| Daily            | `com.abcapps.trivia.daily`          | Recurring, every 1 day  | Best score       | High to low  | Integer |
| Weekly event     | `com.abcapps.trivia.weekly`         | Recurring, every 7 days | Best score       | High to low  | Integer |
| Daily streak     | `com.abcapps.trivia.streak`         | Classic                 | Most recent      | High to low  | Integer |
| Challenge wins   | `com.abcapps.trivia.challengewins`  | Classic                 | Best score       | High to low  | Integer |
| Correct answers  | `com.abcapps.trivia.correct`        | Classic                 | Best score       | High to low  | Integer |
| Survival         | `com.abcapps.trivia.survival`       | Classic                 | Best score       | High to low  | Integer |
| Speed round      | `com.abcapps.trivia.speed`          | Classic                 | Best score       | High to low  | Integer |

Notes

- **Daily** is a recurring leaderboard so it resets every day. Its start time
  is in UTC, but the Daily changes at each player's local midnight, so every
  score is tagged with the Daily's day number (the score's context) and the
  app shows only scores for today's Daily. Relaxed (no clock) Dailies are
  never posted.
- **Weekly event** is recurring every 7 days, starting Monday 2026-11-16
  00:00 UTC. The score is the player's best *timed* round in that week's
  event (not their track total, so replaying more doesn't beat playing
  well), tagged with the week number as its context. The Weekly tab shows
  this week and last week.
- The Daily and Weekly tabs also show yesterday's Daily and last week's
  event by reading the leaderboard's previous occurrence. Game Center keeps
  only the current and previous occurrence for friends, so older history is
  your own results, kept on the phone.
- **Daily streak** must be "Most recent score" so a broken streak drops back
  down instead of keeping the old best.
- Each leaderboard needs at least one localization (English: display name and
  a score format suffix like "points", "days", "wins" or "correct").
- The app shows friends only (`.friendsOnly`). Global ranks are still visible
  in Apple's Games app.

## Friends list

The Friends section asks for access to the player's Game Center friends the
first time they tap "Show friends". The prompt text is
`NSGKFriendListUsageDescription` in `App/Info.plist`.

Game Center doesn't let one player see matches between two *other* players,
so head-to-head history is your own games against each friend, kept on the
phone (`ChallengeHistory`). Showing friend-vs-friend records would need a
server of our own.

## Achievements

The Profile tab's Achievements screen works on its own (progress, Sparks
rewards); these Game Center achievements only mirror it so unlocks show in
Apple's Games app with a banner. Until they exist in App Store Connect,
reporting fails quietly and is retried after the next round. Like the
leaderboards, the first achievements must ship with a Game Center-enabled
app version.

App Store Connect → Apps → Quizio → Services → Game Center → Achievements → +.
The ID must match exactly (see `Achievement.gameCenterID` in
`Packages/TriviaKit/Sources/TriviaKit/Progress/Achievements.swift`).
For every one: **Achievable more than once: No**. English localization:
title = the name below, pre-earned and earned description = the
description. Image: 1024×1024 PNG named after the ID's last part, from the
project's `game-center/achievement-badges/` folder.

| Name | Achievement ID | Points | Hidden | Description |
|------|----------------|--------|--------|-------------|
| Warming Up | `com.abcapps.trivia.ach.rounds10` | 5 | No | Finish 10 rounds |
| Quiz Regular | `com.abcapps.trivia.ach.rounds100` | 20 | No | Finish 100 rounds |
| Trivia Lifer | `com.abcapps.trivia.ach.rounds500` | 50 | No | Finish 500 rounds |
| Know a Thing or Two | `com.abcapps.trivia.ach.correct100` | 5 | No | Get 100 answers right |
| Walking Encyclopedia | `com.abcapps.trivia.ach.correct1000` | 20 | No | Get 1,000 answers right |
| Human Search Engine | `com.abcapps.trivia.ach.correct5000` | 50 | No | Get 5,000 answers right |
| Hanging On | `com.abcapps.trivia.ach.survival10` | 5 | No | Reach 10 in Survival |
| Survivor | `com.abcapps.trivia.ach.survival25` | 20 | No | Reach 25 in Survival |
| Unkillable | `com.abcapps.trivia.ach.survival50` | 50 | No | Reach 50 in Survival |
| Quick Draw | `com.abcapps.trivia.ach.speed10` | 5 | No | Get 10 right in one Speed Round |
| Speed Freak | `com.abcapps.trivia.ach.speed20` | 20 | No | Get 20 right in one Speed Round |
| Blur | `com.abcapps.trivia.ach.speed30` | 50 | No | Get 30 right in one Speed Round |
| Photo Finish | `com.abcapps.trivia.ach.photoFinish` | 10 | No | Answer right with under 1 second left |
| Comeback Kid | `com.abcapps.trivia.ach.comeback` | 15 | No | Miss the first 3, then get every other one right |
| No Help Needed | `com.abcapps.trivia.ach.noHelp` | 20 | No | Perfect Classic round without power-ups |
| Hard Knocks | `com.abcapps.trivia.ach.hardKnocks` | 15 | No | Get 5 hard questions right in one round |
| Night Owl | `com.abcapps.trivia.ach.nightOwl` | 5 | No | Finish a round between midnight and 4 AM |
| Early Bird | `com.abcapps.trivia.ach.earlyBird` | 5 | No | Play the Daily before 7 AM |
| Weekend Warrior | `com.abcapps.trivia.ach.weekendWarrior` | 10 | No | Play the Daily on a Saturday and the Sunday after |
| Explorer | `com.abcapps.trivia.ach.explorer` | 10 | No | Play 10 different categories |
| Polymath | `com.abcapps.trivia.ach.polymath` | 30 | No | Reach level 5 in five categories |
| Toolbox | `com.abcapps.trivia.ach.toolbox` | 10 | No | Use every kind of power-up |
| Big Spender | `com.abcapps.trivia.ach.bigSpender` | 10 | No | Spend 1,000 Sparks in the shops |
| Social Butterfly | `com.abcapps.trivia.ach.socialButterfly` | 15 | No | Play 5 different friends |
| Nail-biter | `com.abcapps.trivia.ach.nailBiter` | 10 | No | Beat a friend by 10 points or less |
| Oops | `com.abcapps.trivia.ach.oops` | 5 | Yes | Miss 5 in a row. Happens to the best of us. |

Points total 470 of Game Center's 1,000 limit (points = in-app Sparks ÷ 5).
Progress achievements (rounds, answers, Survival, Speed Round, Explorer,
Polymath, Toolbox, Big Spender, Social Butterfly) report partial percent
so the Games app shows a progress ring. Hidden ones report nothing until
earned.
