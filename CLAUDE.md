# Past Dispatch

An iOS app (SwiftUI) that delivers one short daily reading of history: the **Dispatch**.
Positioning: a calm, intelligent reading ritual, like the morning paper, and the opposite
of short-form video. The look is a newspaper, not a generic app.

## Vocabulary (use these words everywhere: UI text, code comments, docs, commits)

| Term | Meaning | Not |
|---|---|---|
| **Dispatch** | The daily set of 10 briefs; internally, each daily release is "a Dispatch". In the app: "Today's Dispatch". The masthead number reads just "No. 214" (not "Dispatch No."). Capitalized. | edition, feed, daily facts, bits |
| **brief** | One item in a Dispatch: a headline plus a 4–6 sentence body (~75–100 words). "10 briefs", "Save this brief". Lowercase. | fact, article, story, bit, card |
| **clippings** | Briefs the reader saved (the Saved tab). | favorites, bookmarks |
| **back issues** | Past Dispatches (future feature). | archive, history |
| **rank** | Reader title earned every 100 briefs read (see Rank.swift). | level |

Code names predate this vocabulary: the `Fact` type is a brief, `FactStore` is the brief
library, and `DailyFactsManager` builds today's Dispatch. Keep those type names unless a
deliberate rename is done; never introduce new code or UI that calls briefs "facts".

## Content rules
All briefs follow `docs/EDITORIAL_GUIDE.md` (format, voice, accuracy). Each brief keeps a
permanent `id`.

## Where briefs live
- The source of truth is the Supabase `briefs` table (`supabase/schema.sql`), managed in the
  Control Center (`ControlCenter/index.html`). See `docs/CONTROL_CENTER.md`.
- Statuses: draft → approved → scheduled (date + position 1–10); rejected is kept to block
  repeat subjects. "Published" means scheduled with a date that has arrived.
- New briefs from Claude go in as **draft** with `created_by = 'claude'`, a unique `subject`,
  and a Wikipedia source checked before submission.
- `History Bits/facts.json` is the offline fallback bundled in the app.
- Never put the Supabase secret key in the app, the repo or chat. The publishable key is fine.

## Project notes
- Xcode project and folder are still named "History Bits"; the display name is "Past Dispatch".
- Themes live in `ThemeKit.swift` (Arabian Nights, Academic Blue, Versailles). Use
  `ThemedBackground()` and `theme.current` colors; never hard-code colors in views.
- Newspaper building blocks (rules, kickers, type scale, `ArticleRow`) are in `NewspaperStyle.swift`.
  Avoid rounded "card" layouts for reading screens.
- Deployment target iOS 16.6, so use APIs available there.
