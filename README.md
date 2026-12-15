# Pocket Ledger: Expense Tracking Prototype (ICT205 Assessment 2)

A high-fidelity, interactive Flutter prototype of a personal expense tracker
(Banking & Finance domain). Front-end only: all data is fictional and held in
memory.

## Run it

1. Install Flutter (3.24 or newer): https://docs.flutter.dev/get-started/install
2. From this folder, generate the Android/iOS platform folders. This keeps
   the existing `lib/` and `test/` files:
   ```bash
   flutter create . --project-name pocket_ledger --platforms=android,ios
   flutter pub get
   ```
3. Start an emulator or simulator, then:
   ```bash
   flutter run
   ```
4. Optional checks:
   ```bash
   flutter analyze
   flutter test
   ```

## Screens and flow

```
Welcome (consent) ──► Home shell ─┬─ Overview (dashboard) ──► Expense detail ──► Edit form
                                  ├─ Transactions (search, filter, swipe-delete)
                                  ├─ Budgets (grid, edit-limit dialog)
                                  └─ Settings (theme, privacy, export, about, sign out)
                      FAB "Add expense" ──► New expense form (validated)
```

| # | Screen | Key widgets |
|---|--------|-------------|
| 1 | Welcome / consent | `CheckboxListTile`, disabled-until-consent `FilledButton`, privacy bottom sheet |
| 2 | Overview dashboard | Summary card, `StatTile`s, accessible category bar chart, recent list |
| 3 | Transactions | Search `TextField`, `ChoiceChip` filters, date-grouped `ListView.builder`, `Dismissible` + Undo |
| 4 | Expense detail | `ListTile` details, Edit (primary) and Delete (secondary, confirmed) |
| 5 | Add/Edit form | `Form` + validators, category `FormField`, adaptive date picker, `SegmentedButton`, unsaved-changes guard |
| 6 | Budgets | Responsive `SliverGrid`, edit-limit dialog with validation |
| 7 | Settings | Theme `SegmentedButton`, `SwitchListTile.adaptive`, JSON export preview, delete-all, About |

## Project structure

```
lib/
  main.dart                 entry point, repository injection
  app.dart                  MaterialApp, themes, routes
  routes.dart               named routes (Navigator)
  theme/app_theme.dart      design tokens: colour seed, spacing, breakpoints
  models/                   Expense, ExpenseCategory, PaymentMethod (+ JSON)
  data/expense_repository.dart  repository interface + in-memory fictional data
  state/app_state.dart      ChangeNotifier state + InheritedNotifier scope
  utils/                    formatters, validators
  widgets/                  reusable UI components
  screens/                  the seven screens
test/                       unit + widget tests
docs/                       design rationale draft, video script
```

## Responsiveness

* `LayoutBuilder`: the shell switches from a bottom `NavigationBar` (< 600 dp)
  to a `NavigationRail` (≥ 600) and an extended rail (≥ 1200). The dashboard
  uses two columns at ≥ 840 dp. Welcome becomes side-by-side at ≥ 840 dp.
* `MediaQuery`: text-scale-aware grid tile heights (Budgets), form button
  layout, and bottom-sheet height.
* `Flexible`/`Expanded`: stat tiles, summary row, form buttons, rail layout.

## Testing tips for the demo

* Toggle **Settings → Appearance → Dark** to show the dark theme.
* Rotate the emulator or use a tablet emulator to show the rail layout.
* Turn on TalkBack (Android) or VoiceOver (iOS) to show the semantic labels.
* Set the system font size to the largest setting to show text scaling.
