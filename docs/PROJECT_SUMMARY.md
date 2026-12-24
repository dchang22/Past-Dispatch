# Past Dispatch: project summary

Paste this into a new Claude chat (or attach it to a Claude Project) so Claude starts with
the full picture. Last updated: December 24, 2026.

## The idea
Past Dispatch is an iPhone app that delivers a short daily reading of history. Every day
readers get a new **Dispatch** of 10 **briefs**: one headline plus about 180–200 words each.
It should feel like an elevated morning ritual, like reading the Wall Street Journal over
coffee, and be the opposite of TikTok and doomscrolling. The look is a printed newspaper,
not a generic app.

Founder: Diego. He first built the app as "History Bits" with ChatGPT and Xcode, then
rebuilt and rebranded it with Claude Code as Past Dispatch.

## Vocabulary
- **Dispatch**: the daily set of 10 briefs. The masthead number reads "No. 214".
- **brief**: one item in a Dispatch (never "fact", "article" or "card" in the app).
- **clippings**: briefs the reader saved.
- **back issues**: past Dispatches (future feature).
- **rank**: a reader title earned every 100 briefs read.

## What's built
**The app** (SwiftUI, iOS 16.6+, Xcode project still named "History Bits"):
- Today's Dispatch in a newspaper layout; brief detail screen; Saved (clippings).
- Streaks: a day counts if the reader opens at least one brief. Some reading beats
  doomscrolling, so even one brief earns credit.
- Ranks with a promotion screen every 100 briefs read, and a ranks map in Settings.
- Themes: Versailles, Arabian Nights, Academic Blue (Night Mode was removed).
- Daily reminder notifications and onboarding.
- Downloads each day's Dispatch from the database; if offline, it falls back to a library
  of 58 briefs bundled in the app.

**The Control Center** (`ControlCenter/index.html`, opened in a browser, sign-in required):
Diego's admin desk. Review, edit, approve or reject briefs; schedule which 10 briefs go
out on which day (calendar with "fill empty days" and reordering); search and filter the
whole library by category, status and date; write new briefs.

**The database** (Supabase, project "past-dispatch"):
- One `briefs` table. Statuses: draft → approved → scheduled (date + position 1–10).
  "Published" just means scheduled for a date that has arrived. Rejected briefs are kept
  so the same subject isn't suggested again.
- Readers can see only briefs released for today; only Diego can change anything.
  Public sign-ups are off.
- Currently 108 briefs: 58 approved originals and 50 drafts written by Claude, waiting
  for Diego's review. All are about 180–200 words and checked against Wikipedia sources.

**Editorial rules** live in `docs/EDITORIAL_GUIDE.md`: one-sentence headline that states
the surprise, a body of about 180–200 words, two categories, a checked source, calm
newspaper voice, no "moral of the story" endings.

## Where things stand
- Code is on GitHub (private repo `past-dispatch`). `main` has the app redesign; the
  branch `feature/control-center` adds the Control Center, Supabase connection and the
  longer briefs. It has not been merged into `main` yet.
- To-do before launch: review the 50 drafts, schedule at least two weeks of Dispatches,
  test the app on a real iPhone, merge the branch, then App Store setup (developer
  account, screenshots, description, privacy details).

## Plans and ideas (not built yet)
- Minimal, tasteful ads that don't break the calm reading experience.
- A "Keep learning" section with affiliate links (books and documentaries related to
  briefs).
- Back issues: browsing past Dispatches.
- Eventually, automation: Claude drafting new briefs on a schedule for Diego to approve.

## How work gets done
- Strategy and planning: regular Claude chat (this document provides the background).
- Building and changing the app, Control Center or briefs: Claude Code, which reads the
  repo and its `CLAUDE.md` automatically.
- Never share passwords or the Supabase secret key in any chat.
