# Control Center and database

Briefs live in a Supabase database. You review, edit and schedule them in the
**Control Center** (`ControlCenter/index.html`), and the app downloads each day's Dispatch.

```
Control Center (your Mac)  ──writes──▶  Supabase "briefs" table  ◀──reads──  Past Dispatch app
```

## Brief statuses
| Status | Meaning |
|---|---|
| draft | Written, waiting for your review (Review tab). |
| approved | Reviewed and ready; waiting in the pool for a date. |
| scheduled | Placed in a Dispatch (date + position 1–10). Becomes **published** automatically on its date. No automation is needed to publish. |
| rejected | Kept on file so the same subject isn't written again. |

## One-time setup
1. Create a free account at supabase.com and a new project (any name, e.g. `past-dispatch`).
2. **Authentication → Users → Add user → Create new user**: your email and a password.
   This is your Control Center login.
3. **Authentication → Sign In / Providers**: turn off **Allow new users to sign up**.
4. **SQL Editor → New query**: paste all of `supabase/schema.sql`, change
   `YOUR-EMAIL@example.com` at the bottom to the email from step 2, and press **Run**.
5. **SQL Editor → New query**: paste all of `supabase/seed.sql` and press **Run**.
   This loads the 58 original briefs (approved) and the new drafts.
6. **Project Settings → API Keys**: copy the **Project URL** and the **publishable key**
   (`sb_publishable_…`). Never share the **secret** key.
7. Put both values in `ControlCenter/index.html` (top of the script) and in
   `History Bits/DispatchService.swift`.

## Daily use
- Open `ControlCenter/index.html` in Safari or Chrome (double-click it in Finder).
- **Review**: approve, edit or reject drafts.
- **Calendar**: *Fill empty days* puts approved briefs into upcoming Dispatches, mixing
  categories. Reorder with ↑ ↓, remove with ✕, or *Add a brief* to a day.
- **Library**: search everything; filter by category and status; sort by date, A–Z or category.
- **New brief**: write your own.
- Keep about two weeks booked ahead (the top strip turns red below 14 days).

## How the app uses it
`DispatchService.swift` asks for the briefs scheduled for the reader's local date.
If there are none (offline, nothing scheduled, or not set up yet), the app builds the
Dispatch from the bundled `facts.json` instead. Downloaded briefs are kept on the
device so saved clippings open offline.

## Security
- The publishable key ships in the app and the Control Center. That's expected: the
  database rules let it read only released Dispatches.
- Only emails in the `admins` table can change briefs after signing in.
- The secret key bypasses those rules. Keep it out of the app, the repo and chat.

## Regenerating the seed
`python3 supabase/build_seed.py supabase/claude_drafts.json` rebuilds `supabase/seed.sql`.
Running a seed again is safe: briefs whose subject already exists are skipped.

## Longer briefs (December 2026)
Briefs moved from ~75–100 words to ~180–200. `supabase/lengthen_briefs.sql` (built by
`build_lengthen.py`) replaces the body of every brief already in the database, matching
library briefs by id and Claude's drafts by subject. It touches only `body`, so schedules,
statuses and headlines stay, but any body edits made in the Control Center are overwritten.
