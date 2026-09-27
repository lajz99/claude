# Lacrosse Player Stats Tracker — Product & Build Plan

Personal app for recording one girls' travel lacrosse player's stats, playing time and development across games, tournaments and seasons. Built to be entered live from the sideline by a parent and kept as a multi-year history.

---

## 1. Problem framing

| Constraint | Implication |
|---|---|
| Entered live from the stands, one hand, sun glare, cold or gloved hands | Big tap targets (min 64px), high-contrast outdoor theme, 1–2 taps per stat, always-visible undo |
| Tournament fields often have weak or no cell signal | Offline-first. Nothing may depend on the network during a game |
| The parent also wants to watch the game | Keep the live screen to about 8 primary buttons. Detail (shot location, notes) is optional and can be added after the whistle |
| Youth playing time varies a lot | Playing time is a core metric, not an extra. Stats must be normalized per minute played |
| Multi-year history (U10 → U15 → high school → possible recruiting) | Durable, exportable data. Stat set configurable by age level because rules change |
| Data about a minor | Private by default, no public profiles, parent-controlled sharing |

## 2. Market scan (build vs. buy)

Existing options, as of Sept 2026:

- **Lacrosse Simple Stats Tracker** (iOS): parent-oriented, one-page game entry, multi-team history on Pro plan. Closest match. Limited analytics, no play-time normalization.
- **Lacrosse Player, Coach Tracker** (iOS): season history, leaders, reports. Coach/team oriented.
- **LAX Hub**: team management, live scoring, streaming, auto highlight clips, AI game summaries. Team-level, not one player's development.
- **GoalieIQ**: goalie-only, zone-based save tracking. Relevant only if she plays goalie.
- **Statty, ScorebookPlus, RecLeague, iTrackLacrosse**: team scorekeeping tools for coaches and stat keepers.
- **Hudl**: video breakdown with women's lacrosse reports. Team-paid; strong for video, not for parent-side live entry.

Gap none of these cover well: **one player, many teams, many years**, with playing time as a primary metric, per-minute stats, position context, development notes, video timestamps, and full data ownership (raw export). That gap is the reason to build. Otherwise Lacrosse Simple Stats Tracker would be good enough.

## 3. What to track

### 3.1 Context (per game)
- Date, start time, location/field, weather (temperature, wind, rain), surface (grass/turf)
- Team (travel club, school, rec; she will play on several at once), age division, jersey number
- Event (tournament name, league, scrimmage, showcase), game number within event
- Opponent, opponent strength (1–5, subjective), final score, result, period format (halves/quarters, length, running or stop clock)
- Positions played (attack, midfield, defense, goalie, draw circle)

### 3.2 Playing time
- On/off field toggle bound to the game clock, producing **shifts** (start, end, period, position)
- Derived: total minutes, minutes by period, shift count, average shift length, % of available minutes, minutes by position
- Handles running clock (most youth play) and stop clock (last minutes of halves, older levels)

### 3.3 Field player stats
Definitions follow the NCAA Women's Lacrosse Statisticians' Manual and MaxPreps girls' definitions, so numbers stay comparable later.

| Category | Stats |
|---|---|
| Scoring | Goals, assists, points (derived), free-position attempts/goals |
| Shooting | Shots, broken out as goal / saved / missed wide or high / blocked / hit pipe. Shots on goal derived. Optional shot origin on a field diagram and placement on a 3x3 goal grid |
| Possession | Ground balls, draw controls, draws taken, draw wins |
| Defense | Caused turnovers, interceptions, blocked shots |
| Mistakes | Turnovers (unforced vs. forced), failed clears |
| Discipline | Minor fouls, major fouls, green/yellow/red cards |
| Transition | Clears / failed clears (optional, advanced) |

Note: draw controls and ground balls are mutually exclusive on the same possession under NCAA rules. The app should enforce this.

### 3.4 Goalie stats (if applicable)
Saves, goals allowed, save %, shot location against (goal zones 3x3 plus field origin), clears, minutes in goal, GAA normalized to game length.

### 3.5 Derived metrics
- Shooting % (G/Shots), SOG % (SOG/Shots), draw control % (won/taken)
- **Per-10-minutes-played** versions of every counting stat. This is the fairest youth metric because minutes vary so much
- Rolling 5-game averages, trend lines per season
- Splits by team, event, opponent strength, position, period (first half vs. second half), surface
- Plus/minus while on field (team goals for/against during her shifts). Free once shifts and team scores are logged

### 3.6 Development (off-game)
- Coach feedback notes (tagged: stick skills, dodging, defense, IQ, effort)
- Parent observations per game (a short free-text field after the final whistle)
- Practice/training log: wall-ball minutes, clinics, private lessons
- Periodic measurables: height, weight (optional), 40-yd dash, shot speed (radar gun), weak-hand reps
- Goals: player-set seasonal goals with progress (for example "10 draw controls this season")

### 3.7 Media
- Link a game to one or more video sources (Hudl, YouTube, phone file)
- Each stat event stores wall-clock time, so events can later be mapped to video timestamps. This makes a highlight list possible without re-watching the full game

## 4. Core product experiences

1. **Live Game screen** (the product lives or dies here)
   - Top bar: game clock (start/pause/period advance), score for both teams (+/- taps), big ON FIELD / OFF FIELD toggle with a running minutes counter
   - Primary grid (configurable, default 8): Goal, Assist, Shot (missed/saved), Ground Ball, Draw Control, Caused TO, Turnover, Foul
   - Two-tap detail: Shot → result → (optional) tap field location. Skippable
   - Undo toast after every tap, plus a scrollable event log with swipe-to-delete
   - Screen Wake Lock, haptic feedback, outdoor high-contrast mode
2. **Post-game review**: fix mistakes, add shot locations, notes, final score, video link. Box score for the game
3. **Player dashboard**: career and season totals, per-10-minute rates, trend charts, recent games
4. **Game log**: sortable/filterable table of every game with key stats
5. **Season/event views**: tournament summary (for example 4 games in a weekend), season summary, team-vs-team comparison
6. **Share/export**: share-sheet summary card (image) for family, CSV/JSON full export, printable season report PDF

## 5. Recommended architecture

**Progressive Web App (PWA), offline-first, local data first and optional cloud sync later.**

Why PWA over native: no App Store, installs to the home screen on iPhone and Android, one codebase, works offline via service worker. Wake Lock and haptics are supported enough on modern iOS/Android for this use. Native (Expo/React Native) would only be needed for Apple Watch entry or background timers, which are not needed for the MVP.

| Layer | Choice | Reason |
|---|---|---|
| UI | React + TypeScript + Vite | Mainstream, well supported by Claude Code |
| Styling | Tailwind CSS | Fast to build large-target, high-contrast UI |
| Local storage | IndexedDB via Dexie.js | Offline-first, handles thousands of events easily |
| Offline | vite-plugin-pwa (Workbox) | Service worker, installable |
| Charts | Recharts or Observable Plot | Trends, splits |
| Sync (phase 2) | Supabase (Postgres + Auth + Row Level Security) | Share with spouse and grandparents, multi-device, free tier sufficient |
| Hosting | Vercel, Netlify or GitHub Pages | Free static hosting |
| Tests | Vitest (stat derivations), Playwright (live-entry flows, preinstalled here) | Stat math must be correct |

### 5.1 Key design principle: event-sourced stats
Store **events**, never counters. Every tap writes an immutable `GameEvent`. All totals are computed from events. This gives:
- Correct undo and edit
- Time-based analysis (per period, per shift, plus/minus)
- Video alignment later
- New derived stats applied retroactively to old games

### 5.2 Data model (initial)

```
Player        id, name, birthYear, gradYear, dominantHand, photo
Team          id, name, club, type (travel|school|rec), ageDivision, seasonLabel
RosterSpot    id, playerId, teamId, jerseyNumber, primaryPosition, startDate, endDate
Event         id, name, type (tournament|league|showcase|scrimmage), location, startDate, endDate
Game          id, teamId, eventId?, opponent, opponentStrength, date, location, surface,
              weather, format {periods, periodLength, clockType}, ourScore, theirScore, status, notes
Shift         id, gameId, playerId, period, startClock, endClock, startWall, endWall, position
GameEvent     id, gameId, playerId, type, subtype, period, gameClock, wallTime,
              fieldX?, fieldY?, goalZone?, linkedEventId? (assist→goal), deleted
StatProfile   id, name, ageDivision, enabledStatTypes[]   (rule differences by level)
Note          id, playerId, gameId?, author (parent|coach|player), tags[], body, date
Measurement   id, playerId, date, type (height|40yd|shotSpeed|...), value, unit
Goal          id, playerId, season, statType, target, deadline
MediaLink     id, gameId, url, provider, offsetSeconds (video t=0 ↔ wall clock)
```

## 6. Delivery plan

### Phase 0 — Setup (1 evening)
- Scaffold Vite + React + TS + Tailwind + Dexie + PWA plugin in `lacrosse-tracker/` in this repo
- CI: typecheck, lint, Vitest on push (GitHub Actions)
- Seed data: one player, one team, a sample game

### Phase 1 — MVP, usable at the next game (1–2 weekends)
- CRUD: player, teams, roster spots, events, games
- Live Game screen: clock, score, ON/OFF field toggle, 8 stat buttons, undo, event log
- Post-game edit and box score
- Player dashboard: season and career totals, minutes played, per-10-min rates
- Game log table
- JSON export/import (backup) and CSV export
- **Exit criteria:** a full tournament weekend recorded offline on a phone without data loss; parent entry adds under 3 seconds per stat

### Phase 2 — Analytics and sharing (2–3 weekends)
- Shot charts (field origin heatmap, goal placement grid)
- Trend charts, rolling averages, splits (team, opponent strength, position, half)
- Plus/minus from shifts and score events
- Tournament and season summary pages, shareable summary image
- Supabase sync + auth; read-only share link for family; conflict rule: last write wins per event (events are append-only, so conflicts are rare)
- Configurable stat profiles per age division

### Phase 3 — Development and media (ongoing)
- Notes, practice log, measurables, seasonal goals with progress bars
- Video linking with offset calibration; event list becomes clickable video timestamps (YouTube `?t=` deep links)
- Season report PDF
- AI game recap and trend commentary via the Claude API (send derived stats and notes, not raw personal data), for example "draw control % up 18 points since moving to the circle full-time"

### Phase 4 — Optional
- Voice entry ("goal", "ground ball") for hands-free logging
- Apple Watch / Wear OS companion via native wrapper
- Recruiting profile export (only relevant around high school; verify current NCAA recruiting contact rules at that time)
- Multi-player support for a younger sibling (the data model already supports it)

## 7. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Missed or wrong taps during fast play | Undo, post-game edit, "reconcile" step against the official team scorebook or GameChanger/LAX Hub if the club uses one |
| Data loss (phone lost, browser storage cleared) | Prompt JSON backup after each event; Phase 2 cloud sync; request `navigator.storage.persist()` |
| iOS evicting PWA storage | Install to the home screen (storage is more durable once installed) and persistent-storage request; sync in Phase 2 |
| Scope creep before first use | Phase 1 ships before any analytics work. Use it at real games, then prioritize from actual friction |
| Stat pressure on a young player | Private by default. Emphasize effort/development metrics (ground balls, caused turnovers, minutes) in the player-facing view, not just goals |
| Inconsistent definitions year to year | Definitions written into the app (info icons) and pinned to NCAA/MaxPreps sources |

## 8. Success measures
- 100% of games in a season recorded
- Under 3 seconds median per stat entry; under 5 minutes post-game cleanup
- Zero data-loss incidents
- A season summary can be generated in one tap at season end

## 9. Sources
- [Lacrosse Simple Stats Tracker (App Store)](https://apps.apple.com/us/app/lacrosse-simple-stats-tracker/id6744048182)
- [Lacrosse Player, Coach Tracker (App Store)](https://apps.apple.com/sr/app/lacrosse-player-coach-tracker/id588598170)
- [LAX Hub (App Store)](https://apps.apple.com/us/app/lax-hub-lacrosse-scorekeeper/id6756985336)
- [GoalieIQ (App Store)](https://apps.apple.com/us/app/goalieiq-lacrosse-goalie-stats/id6761381690)
- [Statty](https://www.stattyapp.com/)
- [ScorebookPlus Lacrosse](https://scorebookplus.com/lacrosse/)
- [iTrackLacrosse (Google Play)](https://play.google.com/store/apps/details?id=com.checkreal.itracklacrosse&hl=en_US)
- [Hudl Women's Lacrosse Breakdowns & Reports](https://support.hudl.com/s/article/womens-lacrosse-breakdowns-and-reports-hudl-v3?language=en_US&topic=Breakdown_Stats_and_Reports_V3)
- [NCAA 2023 Women's Lacrosse Statisticians' Manual](http://fs.ncaa.org/Docs/stats/Stats_Manuals/Lacrosse/wlax23.pdf)
- [MaxPreps Girls Lacrosse Stat Definitions](https://cdn2.sportngin.com/attachments/document/1feb-3522439/Girls_Lacrosse_Stat_Definitions_Max_Preps.pdf)
