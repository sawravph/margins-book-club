# Margins: a book club signup flow (prototype)

A clickable prototype of a 4-step signup flow that matches new members with a book club based on books they love. Everything runs in one file, `index.html`. There's no build step and no real backend: accounts, emails and the AI step are all simulated.

**Live demo:** https://sawravph.github.io/margins-book-club/ (add [`?demo=1`](https://sawravph.github.io/margins-book-club/?demo=1) to see the metrics panel)

![The confirmation screen: the club's first book joins the user's shelf, with meeting details on a library card](assets/preview.jpg)

## Run it locally

- Quickest: open `index.html` in a browser.
- To test "save progress" (it uses `localStorage`, which some browsers limit for `file://` pages), serve the folder locally with the included script, which needs no Python or Node:

  ```powershell
  powershell -ExecutionPolicy Bypass -File .\serve.ps1
  ```

  Then open http://127.0.0.1:8765/.
- Add `?demo=1` to the URL to show the metrics panel.

## The idea

Most signup flows ask for information the app doesn't need yet. This one asks for the fun part first (what you love to read) and turns it into a club recommendation. The user gets value before the form ends, which should help completion.

## The flow

| Step | What the user does | Why it's built this way |
|---|---|---|
| 1. Welcome | Reads one line and presses one button. | A single action on the first screen. More choices here cause drop-off. |
| 2. Account | Uses Google, or enters name + email, then a 6-digit code. | No password. Only the two fields needed to continue. Everything else waits. |
| 3. Your taste | Picks 3 loved books and 1 they didn't like, plus an optional note. Gets an editable reader profile. | The key screen. The AI's reasoning is visible (a margin note beside each highlighted phrase says which books it came from), and the user can remove or add phrases, so they stay in control. |
| 4. Your club | Sees 2–3 matched clubs with a one-line reason each. Can pass ("Not for me") or ask for a wildcard ("Surprise me"). Joins, then gets a confirmation with an add-to-calendar file. | Rejections retrain the ranking straight away. The confirmation is the "end" of the peak-end rule, so it's warm and specific: club, first book, date. |

## Visual design

The brand is called Margins, so the page is laid out like a page of a book: a text column on the left and a real margin on the right. Explanations live in the margin as notes. On phones the margin folds under the text, marked with a thin pencil rule.

- **The bookshelf is the one bold element.** The welcome screen shows a shelf of quiet, untitled books with three gaps. As you pick books, each one drops into place as a cloth-bound spine, and the book you didn't like lies flat at the end, set aside. While the profile builds, the spines get pulled out one at a time, as if being read. When you join a club, its first book joins your shelf.
- **Highlighter yellow means one thing: "this is you."** Your profile is a set of highlighted phrases, and on each club, the tags that match you are highlighted. Nothing else uses yellow.
- **The AI's reasoning is written in the margin.** Next to each highlighted phrase is a note saying where it came from ("Fantasy: from *Piranesi*, *Circe* and *The Night Circus*"). It's always visible, which works on touch screens and with screen readers (each remove button points to its note through `aria-describedby`).
- **Type:** [Literata](https://fonts.google.com/specimen/Literata), designed for reading books on screens, for headings, reading text and margin notes. [Atkinson Hyperlegible](https://fonts.google.com/specimen/Atkinson+Hyperlegible), designed for low-vision readers, for form controls and small text. Without a network connection they fall back to Georgia and the system font.
- **Color:** library-paper white `#F5F6F1`, iron-gall ink `#1C2238`, pencil grey `#5A5F6E`, highlighter `#F4E45C`, plus muted bookcloth colors for the spines. The dark theme swaps paper and ink and keeps the highlighter.
- **Restraint:** no cards, shadows or all-caps labels. Buttons, fields and highlights each have their own corner radius. The confirmation is a library card with ruled lines and a red double rule at the top.

## Design details

- **Progress:** a 4-step indicator at the top (`aria-current="step"`).
- **Save progress (Zeigarnik effect):** state is saved after every change. Coming back mid-flow restores the step, picks and profile, with a "Welcome back" banner and a "Start over" option.
- **Never blocked by search or AI:** any title can be typed and used as is. If no title is recognized, the profile falls back to sensible defaults and says so honestly.
- **Honest loading:** staged messages ("Reading your picks…", "Finding what they have in common…", "Writing your reader profile…") that name the user's books, not a generic spinner.
- **Privacy:** "We use your picks only to suggest clubs" sits right next to the button that sends them.
- **Accessibility:** ARIA 1.2 combobox for book search (arrow keys, Enter, Escape), 44px+ tap targets, labeled remove buttons linked to their margin notes through `aria-describedby`, a polite live region for loading, results and removals, focus moved to each new step's heading, and support for `prefers-reduced-motion` and dark mode.

## How the simulated AI works

All of it is in the `matchEngine` object in `index.html`:

- `buildProfile` scores tags from loved books (genre ×2, style ×1, pace ×1), subtracts tags from the disliked book, adds keywords from the note, then keeps the top genres, one pace, the top styles and an inferred discussion style. Each chip remembers which books it came from.
- `scoreClubs` ranks clubs by weighted overlap with the profile (genre 3, style 2, pace 1, discussion 1). Every "Not for me" removes that club and lowers the score of its tags across all clubs.
- `reasonFor` writes the one-line reason from the strongest shared tag and the loved book behind it.

In a real product, `buildProfile` and `reasonFor` would be replaced by an LLM call that returns the same structure (chips with sources), so the UI wouldn't change.

## Measuring success (for the case study)

| Metric | Definition | What it tells you |
|---|---|---|
| Completion rate | Joined ÷ started | Whether getting value early keeps people going. Compare against a control flow that asks for preferences after account creation. |
| Match acceptance | Joined ÷ reached the match step | Whether the suggestions are good enough to act on. |
| "Not for me" rate | Rejections ÷ club cards shown | Whether the AI understands taste. High rates point to the profile step, not the club list. |

Supporting signals: how often chips are removed or added (are profiles accurate?), how often "Surprise me" is used, and where people drop off by step.

**Hypothesis:** moving the taste step before any optional profile fields, and showing a personal result within about 2 minutes, raises completion compared with a standard "account, then preferences" flow. To test it, run an A/B test with completion rate as the main metric and the other two as guardrails.

The `?demo=1` panel shows these numbers for sessions in the current browser, so you can demo the measurement idea. It is not real analytics.

## License

[MIT](LICENSE). The fonts are loaded from Google Fonts and keep their own licenses (SIL Open Font License). Book titles and authors are used only as sample data.
