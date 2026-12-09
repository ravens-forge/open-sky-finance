# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Two other version numbers exist and are **not** the app version: the Drift database `schemaVersion` and the backup format `schemaVersion`. Note changes to either one here.

## [1.1.0] - 2026-12-09

### Changed

- The app identifier is now `com.ravensforge.openskyfinance`, the same on Android and iOS. Builds of 1.0.0 and 1.0.1 stay installed as a separate app: export a backup from them and restore it in 1.1.0 to keep your data.
- Store screenshots and feature graphics show the app's own screens in English, Spanish and French, with preview videos and sets for 6.3" iPhones and Android tablets.

## [1.0.1] - 2026-11-18

### Fixed

- A category that nothing uses can be deleted: its Delete button stayed disabled.

## [1.0.0] - 2026-10-18

### Added

- Repository scaffolding: contributor documentation, issue and pull request templates, CI workflow.
- App icon and launch screen based on the logo, in light and dark mode.
- App language selectable from Android system settings (Android 13+).
- "Ledger" look in light and dark mode, with the Newsreader and Public Sans fonts bundled in the app (no downloads).
- Screen readers say amounts with the currency name ("12.50 euros") in English, Spanish and French.
- Store listing in English, Spanish and French.
- Local database (Drift `schemaVersion` 1): assets accounts, category groups, categories, transactions, labels, reminders and settings. A transaction points at a category and a category at a group; a budget is kept on the group or category it caps. First launch creates a cash assets account and the default category groups, each with one category, in the device language.
- Main navigation: top bar with menu, search and calendar; Home, Transactions, Reminders, Balance sheet, Budget, Net income and Labels as tabs you can tap or swipe; a drawer with the other pages; an "Add" button for new transactions; full-screen editors; a friendly "Nothing here" page for deleted items or stale links; onboarding on first launch.
- Onboarding in three short, skippable steps: what the app is (with a link to restore a backup or import from Bluecoins), language, theme and first day of week, and the first assets account, whose currency (suggested from the device region) becomes the default currency. Closing the app midway resumes where you left off; after an update, existing users only see new steps, under "What's new".
- Language, theme and first day of week are saved on the device.
- Assets accounts page: your accounts grouped into assets and liabilities by type, with subtotals per currency (never converted), a favorite star for the Home charts, hidden accounts on request, and reordering by dragging. Each account opens a detail with its balance, a six-month balance chart, credit card usage and the month's transactions with daily balances. The editor sets name, type, currency, opening balance, notes and options; deleting says exactly what is removed for good and offers hiding instead.
- Categories page: your groups for income and for expenses, the categories inside them, and reordering by dragging or moving a row up and down. A group shows in the colour of its type, green for income and red for expense, and has nothing else to choose; a category has a name, a group, an icon and a colour, and can be hidden from the pickers. Deleting a category asks where its transactions and reminders go — to another category or nowhere — and a group has to be emptied first. Pickers search without worrying about accents.
- Income comes before expenses everywhere, and every type is chosen with the same rounded selector.
- Transactions page: pick a month, see its income, expenses and net per currency, search titles and notes, and filter by type, assets account, category or label. Future-dated transactions come first under “Scheduled”, then the rest by day with each day's net. Long press a row to edit it or move it to the Trash, with Undo.
- Transaction editor: income (the default), expense or transfer; a title is required; the amount is typed positive in the assets account's currency, with a refund toggle for expenses. Titles autocomplete from earlier ones and bring back their category and assets account. Transfers have From and To with a swap button and, between currencies, the amount received or the rate (either one fills the other). Date and time, labels (created on the spot) and notes. Save, “Save and add another” and Delete, with messages that say exactly what is missing.
- Labels page: each label with its number of transactions and total for the month (the first currency, "+2 currencies" when it has more); labels without transactions that month are muted. Tap one to see its transactions. Create, rename and delete labels (long press a row); deleting a label keeps its transactions.
- Trash page: deleted transactions grouped by the day they were deleted, each with Restore and Delete permanently (after confirming); “Empty” deletes them all after confirming. The drawer shows how many items the Trash holds.
- Home page: favorite assets accounts, net worth and this month's net income, cash flow, budget summary, net income and net worth charts for the last 6 or 12 months, and upcoming reminders (hidden by default). Charts use your favorite assets accounts (or all visible ones), are read aloud as lists of figures, and tapping a month opens its transactions. Drag a section by its handle or long press its title to move it, with a dashed slot showing where it lands; "Arrange Home" moves, hides and shows sections and resets the default order.
- Editors and dialogs open without the keyboard: it appears only when you tap a field.
- Balance sheet page: net worth as of a date you choose, with an assets-vs-liabilities bar, your assets and liabilities grouped by type with subtotals, credit card usage, and hidden or excluded accounts called out.
- Net income page: income, expenses, net income and savings rate for a Month, Quarter, Year or custom Range, with income and expenses broken down by category group and category; tap a category in Month view to see its transactions.
- The "Add" button now only appears on pages that are themselves a list of transactions (Transactions and an assets account's own detail page), not on every main tab.
- Settings page: default currency, language, theme and first day of week; favorite assets accounts and Home section order; links to categories, labels, budget, reminders and the Trash; backups; the privacy statement, bug reports, support, source code and the app version.
- Erase all data, from Settings: a first step lists what goes, with real counts, and offers a backup first; a second step unlocks Erase only after you confirm. Everything is deleted at once or not at all, the Trash included, and the app starts again with a Cash assets account and the default categories. Language, theme and first day of week are kept; automatic backups are turned off, and backup files outside the app are never touched.
- Import from Bluecoins, from Settings or Backups: pick a `.fydb` backup (the original file is only read, never changed) and see what will be imported, the balance of each assets account as of today to compare with Bluecoins, and what is skipped and why (deleted entries, reminders, budgets, transfers missing one side…). Importing replaces the current data in one step, after a safety backup, like a restore. Open Sky Finance is not affiliated with Bluecoins.
- Report a bug: choose bug report or feature idea, see exactly which technical info (app version and build, platform and OS version, app language, database schema) goes into the GitHub issue form, leave it out with a switch or copy it instead. Never amounts, names, notes or files; the issue opens in your browser.
- Support the project: why the app is free and how it is funded, a Donate link (Android only) and other ways to help: star the repository, translate, report a bug or idea. Donating unlocks nothing.
- Several currencies without conversions: each assets account keeps its own currency and no total ever mixes two of them, nor assumes or asks for an exchange rate. Lists (assets accounts, transactions, labels) show one line per currency, the default currency first, folding after three into "+N more currencies"; Home, Balance sheet, Net income and the Calendar show one currency at a time, chosen from a "Currency" row that appears only with more than one. Currencies sharing a symbol ($ for USD and ARS) are shown with their ISO code when listed together, and a long amount drops below the name instead of squeezing it. The "default currency" (Bluecoins' name) is preselected for new assets accounts and imports and is the currency of budgets; changing it asks first when budgets exist. Backups store it as `defaultCurrency`.
- A page that can't be read says so, with "Try again", "Report a bug" and what to do if it keeps happening, instead of a blank screen.
- Large text (up to 200 %) keeps every screen readable: amounts move under their row instead of squeezing names into broken words, buttons stack, and big figures shrink to fit.
- Accessibility: every button has a spoken label (info icons included), touch targets are at least 48 px, drag handles included, and locked or hidden items keep readable contrast.
- Transfer arrows (⇄, →) look the same on every device, and reminder Record / Skip buttons use the app's font.
- Reminders: templates for what repeats, like bills, a salary or a monthly transfer: once, daily, weekly, monthly or yearly, every so many periods, ending never, on a date or after a number of times, with a preview of the next dates. Monthly and yearly reminders keep their day and fall back to the last day of shorter months. The Reminders page lists what is overdue, due in the next 30 days and later, with Active, Paused and Finished filters; Record adds the transaction on its due date (with Undo) and Skip moves on to the next one. Automatic reminders record themselves when the app opens or comes back, and say how many were recorded. Each reminder shows its next dates and what it recorded, and can be paused or deleted; what it recorded is kept.
- "Repeat" in the transaction editor creates a reminder from a new transaction: dated today or earlier, the transaction is saved and the reminder waits for the next date; dated in the future, only the reminder is created.
- Budget page: pick a month and see what you budgeted, spent and have left, with an overall bar that marks today on the current month. Each budgeted group or category shows spent against budget, the percentage and a status in words and colour ("€12.30 left", "Over by €18.40", "Used up"), the most spent first; tap one to see its transactions, a group with every category inside it. A "Not budgeted" line adds up the spending in expense categories no budget covers. Amounts are in your default currency and only spending in it counts; spending in other currencies is listed as not counted.
- Edit budgets: one monthly amount per expense group or category, empty for none; a budget on a group covers every category inside it. Everything is saved at once or not at all. With no budgets yet, the page offers "Set budgets" and says what you spent this month without one.
- Calendar: a month grid (weeks start on your first day of week) with a dot for each kind of transaction on a day and a ring when a reminder is due. Pick a day, its week, the whole month or a range of two days, and see its income, expenses and net worth, then its transactions, the reminders due (record or skip the one due now), its net income by group and the balance sheet at its end, with links to the full Net income and Balance sheet pages. "Today" comes back to today, and "Add" starts a transaction on the selected day.
- Automatic backups, from Backups: pick a folder once (a cloud app's folder works too), daily, weekly or monthly, keeping the last 3 to 50 backups. They run when you open or leave the app and the last backup is older than the frequency; only the app's own backup files in that folder are ever deleted. If the folder can no longer be reached, they pause, say so on Backups, in Settings and in a dialog, and resume once you choose the folder again. Erasing all data gives the folder back.
- Encrypted backups: with a password (at least 8 characters, never stored), saved, shared and automatic backups are encrypted (Argon2id and AES-256-GCM); restoring one asks for its password. Safety backups inside the app stay unencrypted.
- Notifications on this device only: "Notify me" on a reminder sends a notification at its due date and time (no amounts on the lock screen), and "Budget alerts" in Settings says when this month's spending reaches a budget, once a month per budget. The app asks for permission when you turn one on.
- Export to CSV, from Settings: every transaction (opening balances included, the Trash left out) for a spreadsheet, with Save to… or Share….
- Import CSV or QIF, from Settings: transactions from a spreadsheet or another app are added to your data, never replacing it. A preview shows what will be added; assets accounts, categories and labels the file names are created when missing, transactions already in the app are skipped, and a safety backup is saved first.
- Balance sheet compares with an earlier date: the same day last month by default, or the end of last month, the same day or end of last year, a date you pick, or nothing. Net worth shows how much it changed and by what percentage, and each assets account shows its earlier balance and its change, green when it raised net worth and red when it lowered it. The choice is kept.
- Charts on Home and on an assets account show the values of a month in a row above the chart: tap anywhere in a month's column, or drag across, and the month stays selected; "View month" opens it. No more press and hold.
- The calendar's Balance sheet tab follows the selected day or month, future dates included (scheduled transactions up to that day count), and keeps the figures on screen while the next ones load.

[1.1.0]: https://github.com/ravens-forge/open-sky-finance/releases/tag/v1.1.0
[1.0.1]: https://github.com/ravens-forge/open-sky-finance/releases/tag/v1.0.1
[1.0.0]: https://github.com/ravens-forge/open-sky-finance/releases/tag/v1.0.0
