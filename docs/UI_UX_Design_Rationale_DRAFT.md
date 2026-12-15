# UI/UX Design Rationale: Pocket Ledger

> **DRAFT.** Rewrite this in your own words, fill every `[placeholder]`, add your
> own screenshots, and complete the AI acknowledgement honestly before you export
> it to PDF. The limit is 5 pages, not counting the cover page and appendices.

---

## Cover page

| | |
|---|---|
| Unit Code and Title | ICT205 Mobile Application Development |
| Assessment | Assessment 2: UI/UX Cross-Platform Prototype (Flutter) |
| Teaching Period / Year | Summer Semester, 2026 |
| Lecturer / Unit Coordinator | [name] |
| Student Full Name | [name] |
| Student ID | [ID] |
| Submission Date | [date] |
| Submission Type | Individual |
| GitHub repository | [link] |

## Academic integrity and AI acknowledgement

| Item | Tool / source | How it was used | What I changed or verified myself |
|---|---|---|---|
| Code scaffolding | [e.g. Claude (Anthropic), Dec 2026] | [describe] | [describe] |
| Report drafting | [tool] | [describe] | [describe] |
| Design guidance | Material Design 3, Apple HIG, WCAG 2.2 | Design reference | Applied to the screens described below |

---

## 1. App concept and target users

**Pocket Ledger** is a mobile expense tracker for the *Banking and finance*
domain. It lets users record everyday spending, see where their money goes
each month, and set category budgets. It needs no bank login.

**Target users**

* *Students and early-career workers* aged about 18 to 30 on tight budgets.
  They want a quick way to log spending, usually one-handed while out.
* *Budget-conscious households* who want a monthly overview by category.

**Key user goals:** log an expense in under 15 seconds, check the remaining
monthly budget at a glance, and find or fix past entries.

## 2. Layout, navigation and visual decisions

**Information architecture.** Seven screens. A *Welcome/consent* screen leads
into a four-tab shell: *Overview, Transactions, Budgets* and *Settings*. Above
the shell sit an *Expense detail* screen and an *Add/Edit expense* form. The
four tabs are the main jobs users repeat. Detail and form screens are pushed
with `Navigator` named routes, so the back button and the iOS swipe-back
gesture always return users to where they were.

**Navigation patterns.**
* On phones, a Material 3 `NavigationBar` with four labelled icons. The
  selected icon is filled and the others are outlined, so the selected tab is
  not shown by colour alone.
* The primary action, *Add expense*, is an extended FAB that is always within
  thumb reach. The form opens as a full-screen dialog with a close (X) button,
  which marks it as a self-contained task.
* *See all* on the dashboard jumps straight to the Transactions tab.
* `IndexedStack` keeps each tab's state, such as search text and scroll
  position, when the user switches tabs.

**Visual hierarchy.** On the dashboard, the month total uses the largest type
(`displaySmall`) on a tinted hero card. Below it come the stat tiles, then the
category breakdown, then recent activity. Each list row has a category avatar,
a title, a secondary line and a right-aligned amount, so amounts line up
vertically and are easy to scan.

**Design system.**
* *Colour:* a single teal seed colour (`#0F766E`) generates the full Material 3
  tonal palette for light and dark themes. The seed was chosen because it reads
  as calm and trustworthy, which suits finance. Every category has a fixed
  colour and icon pair that is used across all screens.
* *Typography:* the Material 3 type scale (display, headline, title, body,
  label). Flutter renders Roboto on Android and San Francisco on iOS.
* *Spacing:* an 8-point grid with tokens `Insets.xs` to `Insets.xl`, 12 dp
  corner radius, and 52 dp-high primary buttons.

**Responsiveness** (`MediaQuery`, `LayoutBuilder`, `Flexible`/`Expanded`):
* Below 600 dp, a bottom navigation bar.
* From 600 dp, a `NavigationRail` with the FAB in its header.
* From 1200 dp, an extended rail.
* From 840 dp, the dashboard uses two columns (`Expanded` flex 3:2), and the
  Welcome screen places its hero and form side by side.
* The Budgets `SliverGrid` uses a maximum tile width, so it shows 2 columns on
  phones and 3 to 4 on tablets. Tile height scales with
  `MediaQuery.textScalerOf`.
* Content widths are capped (640 to 1200 dp) so lines stay readable on large
  screens.

[Insert screenshots: phone light, phone dark, tablet rail.]

## 3. Interactive components and feedback

| Component | Behaviour and feedback |
|---|---|
| Buttons | `FilledButton` for primary actions and `OutlinedButton` for secondary ones. Ink ripple when pressed, plus hover and keyboard-focus overlays (Material state layers). The disabled state is explained in text ("Tick the box above to continue"). |
| Text inputs | Search box with a clear button. Form fields with labels, hints, helper text, character counters and input formatters that allow only digits with at most two decimal places. |
| Lists and cards | Date-grouped `ListView.builder`, dashboard cards, a budget `GridView`. |
| Chips and segmented controls | Category filter chips. A category picker built from chips. A payment-method `SegmentedButton`. A theme `SegmentedButton`. |
| Feedback | SnackBars confirm each save and delete. Delete offers **Undo**. Confirmation dialogs guard destructive actions. A "Discard changes?" guard protects unsaved form input. A progress spinner shows on Save. |

## 4. Accessibility (WCAG 2.2 aligned)

* **Contrast (1.4.3, 1.4.11):** the Material 3 tonal roles (`on*` colours)
  meet AA. White on the seed colour is about 5.4:1. Category colours have a
  dark variant for light mode and a light variant for dark mode.
* **Not colour alone (1.4.1):** over-budget cards show a warning icon and
  "Over by $X" text. Charts show amounts and percentages as text.
* **Readable text and resizing (1.4.4):** body text is at least 14 sp, and no
  text has a fixed size that ignores system scaling. The grid heights, the
  `FittedBox` hero number and `maxLines`/ellipsis prevent overflow at large
  font sizes.
* **Screen readers (1.1.1, 4.1.2):**
  * Every icon-only button has a `tooltip`, which TalkBack and VoiceOver read
    as its label.
  * Purely decorative icons are wrapped in `ExcludeSemantics`.
  * The summary card, chart rows and budget cards read as one sentence each
    (`Semantics(label:…, excludeSemantics: true)`).
  * Section titles are marked `header: true` so users can jump between them.
  * The result count is a `liveRegion`, so changes are announced.
  * Swipe-to-delete has a matching *Delete expense* custom semantics action.
* **Logical order (2.4.3):** the form follows a top-to-bottom order, and
  keyboard *Next* moves from field to field. Errors are shown inline next to
  the field they belong to (3.3.1, 3.3.3).
* **Touch targets (2.5.8):** `MaterialTapTargetSize.padded` makes every target
  at least 48 × 48 dp. Buttons are 52 dp high.

[Insert evidence: e.g. TalkBack screenshot or a large-font screenshot.]

## 5. Material Design and Human Interface Guidelines choices

| Aspect | Android (Material 3) | iOS (HIG) |
|---|---|---|
| Page transitions | Zoom transition | Slide transition with edge swipe-back (`CupertinoPageTransitionsBuilder`) |
| App bar title | Left-aligned | Centred (Flutter platform default) |
| Confirmation dialogs | Material `AlertDialog` | `CupertinoAlertDialog` with a red destructive action (`AlertDialog.adaptive`) |
| Date picker | Material calendar `showDatePicker` | `CupertinoDatePicker` wheel in a bottom modal |
| Switches | Material switch | Cupertino switch (`SwitchListTile.adaptive`) |
| Typography | Roboto | San Francisco |

Shared conventions: a clear primary action per screen, a familiar tab bar
pattern, and a consistent icon language.

## 6. Security, privacy and ethical considerations

* **Data minimisation:** the app records only a description, amount,
  category, date, payment *type* and an optional note. It never asks for bank
  credentials, card numbers, address or date of birth. The note field rejects
  text that looks like a card number.
* **Informed consent:** users must tick an explicit consent checkbox on the
  Welcome screen before continuing, and a plain-language privacy notice is one
  tap away. Optional analytics are **off by default** (opt-in), and the toggle
  explains exactly what would and would not be shared.
* **User control:** *Export my data* previews the data as JSON (data
  portability), and *Delete all expenses* provides erasure behind a
  confirmation. This aligns with the Australian Privacy Principles (APP 1, 3,
  6, 11, 12 and 13).
* **Safe dummy data:** all sample records use generic merchants and relative
  dates. The demo profile ("Alex Demo") is labelled "fictional data only".
* **Input validation:** every form has validation with specific messages,
  e.g. "Amount must be more than $0.00" or "Date can't be in the future".
* **Ethical and responsible design:**
  * No dark patterns. The consent box is not pre-ticked, and destructive
    actions are clearly labelled and confirmed.
  * Budget alerts use neutral, non-shaming language.
  * Reminders are optional, so the app does not push compulsive checking.
  * Spending data is never used for advertising.
* **Inclusive design:** dark mode, support for large text, screen-reader
  labels, and one-handed reach to the primary action.

## 7. Data and API readiness

| Data item | Source screen | Where it would be stored in a full app | Sensitivity and controls |
|---|---|---|---|
| Expense (title, amount, category, date, payment type, note) | Add/Edit form | Encrypted local DB (SQLite + SQLCipher) synced to `/v1/expenses` | Financial behaviour data, so it is personal information. Encrypted at rest and TLS 1.2+ in transit. |
| Category budgets | Budgets dialog | Local DB plus `/v1/budgets` | Low sensitivity |
| Preferences (theme, reminders, analytics consent) | Settings | Device key-value store (SharedPreferences / UserDefaults). Consent is also logged server-side with a timestamp. | Consent records must be auditable |
| Account identity | (future login) | Auth provider. Tokens kept in Keychain / Android Keystore (`flutter_secure_storage`) | Never stored in plain text |

**How the prototype is ready for an API:**
* The UI depends only on the `ExpenseRepository` interface. Its asynchronous
  `fetchExpenses / saveExpense / deleteExpense / deleteAll` methods map
  directly to `GET`, `PUT`, `DELETE` and `DELETE /me/data` REST endpoints.
* Swapping `InMemoryExpenseRepository` for an `ApiExpenseRepository` changes
  one line in `main.dart`.
* `Expense.toJson / fromJson` define the payload format, and a unit test
  checks the round-trip.
* Updates are optimistic, and the Undo SnackBar already models rollback if a
  request fails.
* A production version would:
  * re-validate every input on the server;
  * use short-lived OAuth 2.0 tokens;
  * store amounts as integer cents;
  * host data in Australia.

## 8. Limitations and future work

* Data resets when the app restarts.
* There are no real notifications or authentication.
* The next steps would be usability testing with 5 target users, plus
  receipt capture with on-device OCR and opt-in cloud sync.

## References

Apple Inc. (n.d.). *Human interface guidelines*. https://developer.apple.com/design/human-interface-guidelines/

Google. (n.d.-a). *Material Design 3*. https://m3.material.io/

Google. (n.d.-b). *Accessibility in Flutter*. Flutter documentation. https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility

Office of the Australian Information Commissioner. (n.d.). *Australian Privacy Principles*. https://www.oaic.gov.au/privacy/australian-privacy-principles

World Wide Web Consortium. (2023). *Web Content Accessibility Guidelines (WCAG) 2.2*. https://www.w3.org/TR/WCAG22/

## Appendix A: Screenshots

[Welcome, Overview, Transactions, Detail, Form with errors, Budgets, Settings, Dark mode, Tablet layout]
