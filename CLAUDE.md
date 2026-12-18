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
All briefs follow `docs/EDITORIAL_GUIDE.md` (format, voice, accuracy). The bundled library
is `History Bits/facts.json`; each brief keeps a permanent `id`.

## Project notes
- Xcode project and folder are still named "History Bits"; the display name is "Past Dispatch".
- Themes live in `ThemeKit.swift` (Arabian Nights, Academic Blue, Versailles). Use
  `ThemedBackground()` and `theme.current` colors; never hard-code colors in views.
- Newspaper building blocks (rules, kickers, type scale, `ArticleRow`) are in `NewspaperStyle.swift`.
  Avoid rounded "card" layouts for reading screens.
- Deployment target iOS 16.6, so use APIs available there.
