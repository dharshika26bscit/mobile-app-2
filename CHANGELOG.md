# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [4866bf7] - 2026-12-31 20:57:47 IST

- **Progression**: `cd26ef3` --> `90687a0` --> `4866bf7`
- **Old Commit Hash**: `cd26ef3`
- **New Commit Hash**: `4866bf7`
- **Timestamp (IST)**: `2026-12-31 20:57:47 IST`
- **Commit Message**: `chore(release): optimize Splitra and configure Android v1.0.0 release APK`

### Progression Summary
Optimized Splitra startup and tab rendering performance by shortening `AppConstants.splashDuration` from `2400ms` to `1800ms` and isolating each tab inside a `RepaintBoundary` in `_SmoothFadeIndexedStack` (`lib/app.dart`).
Prepared Android release configuration: added `android.permission.INTERNET` in `AndroidManifest.xml`, raised `minSdk` to `maxOf(flutter.minSdkVersion, 23)` and pinned `ndkVersion = "28.2.13676358"` (matching Firebase/plugin requirements), and added the JDK 17 Android Lint workaround (`lintVital*` disabled, `checkReleaseBuilds = false`) in `build.gradle.kts`.
Built and verified the release Android APK (`Splitra-v1.0.0-release.apk`, 54.91 MB, SHA-256 `C9ED517AA1070066215A2E978A553F034837616D192B47F5CD9BF9076046CC5A`, icons tree-shaken 98.7%); ignored `release/*.apk` in `.gitignore` after GitHub returned HTTP 408 on the 54.91 MB git push.
Verified with `flutter analyze` (0 issues) and `flutter test` (89/89 passing); zero existing working features were removed.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` is `2026-12-31__20-34-35.log` (0 bytes, last modified 20:34:35), preceded by `2026-12-31__19-21-06.log` (38 bytes, 19:23:23) and `2026-12-31__15-02-03.log` (2113 bytes, 15:36:16).
File contents were not read or reproduced into the changelog.
All performance optimizations, Android release configuration, APK packaging, verification, and commits in this progression were performed through the AI assistant workflow.

---

## [cd26ef3] - 2026-12-31 15:35:11 IST

- **Progression**: `71db76b` --> `525823e` --> `cd26ef3`
- **Old Commit Hash**: `71db76b`
- **New Commit Hash**: `cd26ef3`
- **Timestamp (IST)**: `2026-12-31 15:35:11 IST`
- **Commit Message**: `fix(qa): resolve auth wiring, rounding, formatting, and storage recovery bugs`

### Progression Summary
Fixed authentication wiring bugs by connecting `LoginScreen`, `RegisterScreen`, and `ForgotPasswordSheet` to `ServiceLocator.instance.authRepository` with safe `ErrorMapper.toUserMessage` inline error banners.
Fixed calculation/formatting bugs: tightened custom split validation in `CalculateExpenseSplit` to reject 1-paise mismatches (`diffPaise != 0`) and hardened `CurrencyFormatter.format` against `-₹0.00`, `NaN`, and `Infinity`.
Hardened local storage decoding in `LocalExpenseRepository`, `LocalGroupRepository`, and `LocalPaymentRepository` so corrupted JSON types safely recover to seed data instead of crashing startup.
Added `test/qa_audit_test.dart` covering all regression fixes and an end-to-end navigation smoke test across primary tabs, pushed screens, and sheets; verified `flutter analyze` (0 issues), `flutter test` (89/89 passing), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__15-02-03.log` (0 bytes), preceded by `2026-12-31__14-23-40.log` (2732 bytes, last modified 14:58:26).
File contents were not read or reproduced into the changelog.
All QA fixes, regression tests, end-to-end smoke checks, and commits in this progression were performed through the AI assistant workflow.

---

## [71db76b] - 2026-12-31 15:31:26 IST

- **Progression**: `43dafb6` --> `2fbc646` --> `71db76b`
- **Old Commit Hash**: `43dafb6`
- **New Commit Hash**: `71db76b`
- **Timestamp (IST)**: `2026-12-31 15:31:26 IST`
- **Commit Message**: `feat(security): harden Firestore rules, validation, error handling, and access control`

### Progression Summary
Added `AccessControlService` enforcing least-privilege group membership and role-based permissions (`Admin`, `Co-admin`, `Member`) across viewing, managing members, deleting groups/expenses, responding to requests, and viewing payment records.
Expanded `failures.dart` (`AuthenticationFailure`, `AuthorizationFailure`, `NetworkFailure`, and safe `ErrorMapper.toUserMessage`), hardened `Validators` (`sanitizeText`, `validateAmount`, `validateGroupName`, `validateTitle`, `validateSafeUrl`), and added a global `FlutterError.onError` handler in `main.dart`.
Hardened `firestore.rules` with cross-document group membership verification (`isAuthorizedForGroupId`), immutable ownership fields, bounded numeric/string lengths, `amountPaid <= amountDue` checks, append-only `sync_events`, and default deny.
Verified with `flutter analyze` (0 issues), `flutter test` (85/85 passing including `security_access_test.dart`), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__15-02-03.log` (0 bytes), preceded by `2026-12-31__14-23-40.log` (2732 bytes, last modified 14:58:26).
File contents were not read or reproduced into the changelog.
All security rules, validators, error handling, access control logic, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [43dafb6] - 2026-12-31 15:26:58 IST

- **Progression**: `2b981e8` --> `cc93f05` --> `43dafb6`
- **Old Commit Hash**: `2b981e8`
- **New Commit Hash**: `43dafb6`
- **Timestamp (IST)**: `2026-12-31 15:26:58 IST`
- **Commit Message**: `feat(sync): add real-time synchronization for expenses, requests, groups, and payments`

### Progression Summary
Added real-time sync domain layer (`SyncActionType`, `SyncStatus`, `SyncEvent`, and `RealtimeSyncRepository`) covering creates, approvals, rejections, updates, and deletions across groups, expenses, requests, and payments.
Implemented `FirestoreRealtimeSyncService` (using live Cloud Firestore `.snapshots()` listeners and `sync_events` streams) and `LocalRealtimeSyncService` (broadcast streams for instant in-app updates in local mode), registered in `ServiceLocator` and secured in `firestore.rules`.
Built `LiveSyncChip` and `LiveSyncActivitySheet` showing connectivity state, last-synced time, collection counts, and live event feed, and wired real-time event publishing and stream subscriptions into `SplitraApp` and `HomeScreen`.
Verified with `flutter analyze` (0 issues), `flutter test` (80/80 passing including `realtime_sync_test.dart` remote update and `320x640` overflow checks), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__15-02-03.log` (0 bytes), preceded by `2026-12-31__14-23-40.log` (2732 bytes, last modified 14:58:26).
File contents were not read or reproduced into the changelog.
All real-time sync streams, UI widgets, rules updates, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [2b981e8] - 2026-12-31 15:22:58 IST

- **Progression**: `6f6091a` --> `789cb70` --> `2b981e8`
- **Old Commit Hash**: `6f6091a`
- **New Commit Hash**: `2b981e8`
- **Timestamp (IST)**: `2026-12-31 15:22:58 IST`
- **Commit Message**: `feat(firebase): integrate Firebase Auth, Cloud Firestore sync, and security rules`

### Progression Summary
Added official Firebase packages (`firebase_core 5.3.0`, `firebase_auth 7.2.0`, `cloud_firestore 7.3.0`), `lib/firebase_options.dart` template with safe `isConfigured` check, and `FirebaseBootstrap` initializer with automatic local-mode fallback when credentials are not yet configured.
Implemented Clean Architecture auth layer (`AuthUser`, `AuthException`, `AuthRepository`, `FirebaseAuthRepository` with friendly error mapping, and `LocalAuthFallbackRepository`) plus `FirestoreCollections` and `FirestoreSyncService` covering `users`, `groups`, `expenses`, `expense_requests`, and `payments` with owner/member metadata payloads.
Authored strict `firestore.rules` (enforcing authentication, owner/member access, and schema/amount/status validation), `firebase.json`, and `FIREBASE_SETUP.md`; wired `ServiceLocator`, `SplitraApp` sign-out, and a live Firebase & Firestore status tile on `ProfileScreen`.
Verified with `flutter analyze` (0 issues), `flutter test` (77/77 passing including `firebase_integration_test.dart`), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__15-02-03.log` (0 bytes), preceded by `2026-12-31__14-23-40.log` (2732 bytes, last modified 14:58:26).
File contents were not read or reproduced into the changelog.
All Firebase configuration, repositories, security rules, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [6f6091a] - 2026-12-31 15:17:50 IST

- **Progression**: `1f065cc` --> `954e3ea` --> `6f6091a`
- **Old Commit Hash**: `1f065cc`
- **New Commit Hash**: `6f6091a`
- **Timestamp (IST)**: `2026-12-31 15:17:50 IST`
- **Commit Message**: `feat(theme): add global dark/light mode switcher with persistent preference`

### Progression Summary
Added Clean Architecture theme persistence (`ThemeRepository` contract and `LocalThemeRepository` backed by `LocalStorageService` / `SharedPreferences`) and replaced inline theme load/save logic in `SplitraApp`.
Expanded `AppTheme` light and dark Material 3 themes with `overlayStyleFor`, `dialogTheme`, `popupMenuTheme`, `listTileTheme`, `tabBarTheme`, `segmentedButtonTheme`, `switchTheme`, `canvasColor`, and dark-mode snackbar styling, plus a refined dark gradient for `BalanceHeroCard`.
Built reusable `ThemeSwitcherButton` (animated light/dark toggle) and `ThemeModePreviewGrid` (Auto/Light/Dark visual tiles), wired across `HomeScreen`, `LoginScreen`, `RegisterScreen`, and `ProfileScreen` with smooth theme transitions and `AnnotatedRegion<SystemUiOverlayStyle>` sync in `SplitraApp`.
Verified with `flutter analyze` (0 issues), `flutter test` (73/73 passing including `theme_mode_test.dart` persistence and `320x640` light/dark checks), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__15-02-03.log` (0 bytes), preceded by `2026-12-31__14-23-40.log` (2732 bytes, last modified 14:58:26).
File contents were not read or reproduced into the changelog.
All theme repository code, theme switcher widgets, screen wiring, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [1f065cc] - 2026-12-31 15:11:44 IST

- **Progression**: `e11c2bf` --> `2933e1a` --> `1f065cc`
- **Old Commit Hash**: `e11c2bf`
- **New Commit Hash**: `1f065cc`
- **Timestamp (IST)**: `2026-12-31 15:11:44 IST`
- **Commit Message**: `feat(profile): add user profile photo, details, edit profile, change password, and logout`

### Progression Summary
Added Clean Architecture user profile layer: `UserProfile` entity (`AvatarStyle` gradient presets, optional HTTP(S) photo URL, computed initials), `ProfileRepository` contract, `LocalProfileRepository` backed by `SharedPreferences` (with salted FNV-1a digest for local demo password verification), and `Validators.validatePhone`.
Built reusable profile components: `ProfileAvatar` (photo URL with graceful fallback, gradient initials, camera badge), `ProfilePhotoSheet` (avatar preset picker and optional photo URL with live preview), `EditProfileSheet` (validated name, email, phone, and photo editing), and `ChangePasswordSheet` (current-password check, live strength meter, and confirmation match).
Upgraded `ProfileScreen` with a responsive hero card, Personal details card, Account & security section, preserved Appearance/Preferences/About cards, and a confirmed Log out dialog; wired profile persistence and password handlers into `SplitraApp`.
Verified with `flutter analyze` (0 issues), `flutter test` (69/69 passing including compact `320x640` overflow check and updated navigation smoke test), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__15-02-03.log` (0 bytes), preceded by `2026-12-31__14-23-40.log` (2732 bytes, last modified 14:58:26).
File contents were not read or reproduced into the changelog.
All user profile models, sheets, screen updates, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [e11c2bf] - 2026-12-31 15:05:50 IST

- **Progression**: `8c08018` --> `485eef9` --> `e11c2bf`
- **Old Commit Hash**: `8c08018`
- **New Commit Hash**: `e11c2bf`
- **Timestamp (IST)**: `2026-12-31 15:05:50 IST`
- **Commit Message**: `feat(search): add global search and multi-facet filtering across Splitra`

### Progression Summary
Added Clean Architecture global search models (`SearchEntityType`, `DateRangePreset`, `AmountRangePreset`, `SearchFilterCriteria`, `GlobalSearchResult`) and `GlobalSearchUseCase` indexing groups, members, expenses, and payment transactions with multi-facet filtering for date, amount, category, and status.
Built `SearchFilterSheet` (with date, amount, category, and status chips plus a pinned `Apply filters` footer button), `SearchResultTile`, and `GlobalSearchScreen` (live search bar, scope tabs, active filter badge, removable `InputChip`s, result count, and tap-to-open detail/confirmation sheets).
Added `AppRoutes.search`, global search UI strings, and a tappable search bar card on `HomeScreen` wired to `_openGlobalSearch` in `SplitraApp`.
Verified with `flutter analyze` (0 issues), `flutter test` (64/64 passing including indexing/filtering unit tests, interactive widget test, and compact `320x640` overflow check), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` is `2026-12-31__15-02-03.log` (0 bytes), preceded by `2026-12-31__14-23-40.log` (2732 bytes, last modified 14:58:26).
File contents were not read or reproduced into the changelog.
All global search logic, filter sheets, UI screens, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [8c08018] - 2026-12-31 14:59:46 IST

- **Progression**: `e6a97d5` --> `aafb666` --> `8c08018`
- **Old Commit Hash**: `e6a97d5`
- **New Commit Hash**: `8c08018`
- **Timestamp (IST)**: `2026-12-31 14:59:46 IST`
- **Commit Message**: `feat(reminders): add automatic reminders for pending requests and unpaid balances`

### Progression Summary
Added Clean Architecture reminders layer: `PaymentReminder` entity (`ReminderSourceType`: `pendingRequest`, `unpaidBalance`), `ReminderRepository` contract, `SyncAutomaticReminders` use case (automatically deriving reminders from pending requests and unpaid balances while preserving completion states), `PaymentReminderModel`, and `LocalReminderRepository` backed by `SharedPreferences`.
Built `ReminderTile` (showing scheduled/overdue/completed reminder dates, source badge, amount, and Complete/Reopen button) and `RemindersScreen` (Active/Completed KPIs, filter chips, sync action, and separate Active/Completed sections).
Wired automatic reminder sync into `SplitraApp` whenever requests or payments change, and added entry points on `HomeScreen` (live active reminders card) and `ProfileScreen` (Reminders tile).
Verified with `flutter analyze` (0 issues), `flutter test` (60/60 passing including compact `320x640` overflow check), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__14-23-40.log` (0 bytes), preceded by `2026-12-31__13-03-19.log` (2357 bytes).
File contents were not read or reproduced into the changelog.
All automatic reminder logic, UI screens, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [e6a97d5] - 2026-12-31 14:54:27 IST

- **Progression**: `ac1b371` --> `4d542b0` --> `e6a97d5`
- **Old Commit Hash**: `ac1b371`
- **New Commit Hash**: `e6a97d5`
- **Timestamp (IST)**: `2026-12-31 14:54:27 IST`
- **Commit Message**: `feat(analytics): add analytics dashboard with monthly, category, group, and payment charts`

### Progression Summary
Added `BuildAnalyticsSummary` domain use case computing trailing 6-month expense buckets, category spending shares, group contribution totals, and payment collection progress from live data.
Built four custom-painted chart widgets in `analytics_charts.dart` (`MonthlyExpenseBarChart`, `CategoryDonutChart`, `GroupContributionChart`, and `PaymentProgressGauge`) with zero extra dependencies.
Built responsive `AnalyticsScreen` (single-column on phones, 2x2 grid on wide screens) and wired a one-tap insights button into `HomeScreen`'s header and `SplitraApp`.
Verified with `flutter analyze` (0 issues), `flutter test` (56/56 passing across `320x640`, `390x844`, and `840x900` viewports), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__14-23-40.log` (0 bytes), preceded by `2026-12-31__13-03-19.log` (2357 bytes).
File contents were not read or reproduced into the changelog.
All analytics charts, summary calculations, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [ac1b371] - 2026-12-31 14:50:45 IST

- **Progression**: `0734f11` --> `8b57050` --> `ac1b371`
- **Old Commit Hash**: `0734f11`
- **New Commit Hash**: `ac1b371`
- **Timestamp (IST)**: `2026-12-31 14:50:45 IST`
- **Commit Message**: `feat(history): add unified transaction history with search and filters`

### Progression Summary
Added `TransactionItem` domain entity (`TransactionKind`: `expense`, `payment`; `TransactionStatus`: `settled`, `paid`, `pending`) and `BuildTransactionHistory` use case merging saved expenses and payment records chronologically with multi-field search and filter logic.
Built `TransactionTile` showing icon badge, group, subtitle, category pill, status badge, relative date, and amount.
Upgraded `ActivityScreen` into a full unified Transaction History view with live KPI cards, search bar, type/status chips (`All`, `Expenses`, `Payments`, `Settled`, `Pending`), horizontal category chips, and interactive tap actions opening `ExpenseDetailsSheet` or `PaymentConfirmationSheet`.
Verified with `flutter analyze` (0 issues), `flutter test` (53/53 passing including compact `320x640` safety), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__14-23-40.log` (0 bytes), preceded by `2026-12-31__13-03-19.log` (2357 bytes).
File contents were not read or reproduced into the changelog.
All transaction history features, search/filter UI, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [0734f11] - 2026-12-31 14:46:53 IST

- **Progression**: `9792224` --> `53960eb` --> `0734f11`
- **Old Commit Hash**: `9792224`
- **New Commit Hash**: `0734f11`
- **Timestamp (IST)**: `2026-12-31 14:46:53 IST`
- **Commit Message**: `feat(notifications): add in-app alerts, reminders, and notification history screen`

### Progression Summary
Added Clean Architecture notifications layer: `AppNotification` entity (`NotificationType`: `request`, `approval`, `rejection`, `paymentReminder`, `groupUpdate`), `NotificationRepository` contract, `AppNotificationModel`, and `LocalNotificationRepository` backed by `SharedPreferences`.
Built `NotificationStyle`, `NotificationTile` (unread highlight, category badge, relative timestamps), and `NotificationsScreen` (category filter chips, unread counter, tap-to-mark-read, mark-all-read, remind-unpaid action, and clear history).
Wired automatic notification creation in `SplitraApp` for new expense requests, approvals, rejections, payment confirmations/reminders, and group creation/updates, and connected the `HomeScreen` bell badge to open `NotificationsScreen`.
Verified with `flutter analyze` (0 issues), `flutter test` (49/49 passing including compact `320x640` overflow check), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__14-23-40.log` (0 bytes), preceded by `2026-12-31__13-03-19.log` (2357 bytes).
File contents were not read or reproduced into the changelog.
All notification features, history UI, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [9792224] - 2026-12-31 14:40:17 IST

- **Progression**: `8998d38` --> `665c94f` --> `9792224`
- **Old Commit Hash**: `8998d38`
- **New Commit Hash**: `9792224`
- **Timestamp (IST)**: `2026-12-31 14:40:17 IST`
- **Commit Message**: `feat(payments): add payment tracking system with confirmation-gated status updates`

### Progression Summary
Added Clean Architecture payment tracking layer: `PaymentRecord` entity (`PaymentStatus`: `unpaid`, `paid`), `PaymentRepository` contract, `BuildPaymentSummary` use case (calculating paid/unpaid member lists, total contributions, remaining balances, and completion ratio), `PaymentRecordModel`, and `LocalPaymentRepository` backed by `SharedPreferences`.
Built `PaymentConfirmationSheet` (confirming method/note before marking Paid or reverting to Not paid), `PaymentMemberTile` (Paid/Not paid pill, progress bar, remaining balance), and `PaymentsScreen` (progress hero card, Paid/Not paid KPI cards, group & status filters, clear `Not paid yet` and `Paid members` sections).
Wired `Settle up` actions on `HomeScreen` to open `PaymentsScreen` and persisted all confirmed updates in `SplitraApp`.
Verified with `flutter analyze` (0 issues), `flutter test` (46/46 passing including confirmation cancel/confirm flow and compact `320x640` safety), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__14-23-40.log` (0 bytes), preceded by `2026-12-31__13-03-19.log` (2357 bytes).
File contents were not read or reproduced into the changelog.
All payment tracking logic, confirmation UI, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [8998d38] - 2026-12-31 14:36:38 IST

- **Progression**: `a5ba968` --> `10a6e71` --> `8998d38`
- **Old Commit Hash**: `a5ba968`
- **New Commit Hash**: `8998d38`
- **Timestamp (IST)**: `2026-12-31 14:36:38 IST`
- **Commit Message**: `feat(requests): add accept/reject actions, approved/rejected labels, and live dashboard sync`

### Progression Summary
Updated `RequestStyle` status labels and icons to display **Pending**, **Approved**, **Paid**, and **Rejected** clearly while preserving backward-compatible local storage serialization.
Added explicit **Accept** and **Reject** action buttons to `ExpenseRequestCard` (plus `Approve request` / `Reject request` menu options) and instant confirmation snackbars in `RequestsScreen` with live Pending/Approved/Rejected KPI cards.
Embedded pending expense requests directly on `HomeScreen` with inline `Accept`/`Reject` actions so the dashboard's Pending count, Approved/Completed totals, and notification badge update automatically.
Verified with `flutter analyze` (0 issues), `flutter test` (42/42 passing including end-to-end dashboard KPI auto-sync test), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__14-23-40.log` (0 bytes), preceded by `2026-12-31__13-03-19.log` (2357 bytes).
File contents were not read or reproduced into the changelog.
All request approval, status label, dashboard sync, test, and commit steps in this progression were performed through the AI assistant workflow.

---

## [a5ba968] - 2026-12-31 14:31:47 IST

- **Progression**: `40a0d6e` --> `789f70c` --> `a5ba968`
- **Old Commit Hash**: `40a0d6e`
- **New Commit Hash**: `a5ba968`
- **Timestamp (IST)**: `2026-12-31 14:31:47 IST`
- **Commit Message**: `feat(requests): add shared expense request system with due dates and statuses`

### Progression Summary
Added Clean Architecture request layer: `ExpenseRequest` entity (`ExpenseRequestStatus`: `pending`, `accepted`, `paid`, `declined`), `ExpenseRequestRepository` contract, `CreateExpenseRequest` use case (batch creation, validation, unique `REQ-XXXXXX` IDs, optional equal split), `ExpenseRequestModel`, and `LocalExpenseRequestRepository` backed by `SharedPreferences`.
Built `SendRequestSheet` (group selector, multi-recipient chips, custom member add, optional equal split toggle, amount, reason, interactive due date picker) and `ExpenseRequestCard` (overdue warnings, status badges, quick Accept/Mark paid/Decline/Delete actions).
Built `RequestsScreen` with live Pending/Paid KPI cards and status filter chips, and wired live request metrics and navigation into `HomeScreen` and `SplitraApp`.
Verified with `flutter analyze` (0 issues), `flutter test` (41/41 passing including compact `320x640` safety), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` is `2026-12-31__14-23-40.log` (0 bytes), preceded by `2026-12-31__13-03-19.log` (2357 bytes).
File contents were not read or reproduced into the changelog.
All expense request features, UI screens, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [40a0d6e] - 2026-12-31 13:12:46 IST

- **Progression**: `29c943b` --> `93ac96b` --> `40a0d6e`
- **Old Commit Hash**: `29c943b`
- **New Commit Hash**: `40a0d6e`
- **Timestamp (IST)**: `2026-12-31 13:12:46 IST`
- **Commit Message**: `feat(split): add equal, custom amount, and percentage expense splitting`

### Progression Summary
Added `SplitMethod` (`equal`, `custom`, `percentage`), `MemberSplitShare` domain entity, and `CalculateExpenseSplit` use case with exact paise-level rounding and live balance validation.
Extended `ExpenseEntry`, `CreateExpenseEntry`, and `ExpenseEntryModel` to persist split method and each member's calculated share locally.
Built `ExpenseSplitSection` (member toggles, Equal/Custom/Percent segmented modes, `Even out` helper, share progress bars, live status banner) and `SplitShareBreakdown` inside `ExpenseDetailsSheet`.
Verified with `flutter analyze` (0 issues), `flutter test` (36/36 passing), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__13-03-19.log` (0 bytes), preceded by `2026-12-31__12-08-58.log` (4660 bytes).
File contents were not read or reproduced into the changelog.
All expense splitting logic, UI breakdown, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [29c943b] - 2026-12-31 13:06:26 IST

- **Progression**: `84bd16a` --> `44ac93d` --> `29c943b`
- **Old Commit Hash**: `84bd16a`
- **New Commit Hash**: `29c943b`
- **Timestamp (IST)**: `2026-12-31 13:06:26 IST`
- **Commit Message**: `feat(expenses): add expense entry screen, local persistence, and live expense list`

### Progression Summary
Added Clean Architecture expense layer: `ExpenseEntry` entity (`ExpenseCategory`, `PaymentMode`), `ExpenseRepository` contract, `CreateExpenseEntry` use case (validation + unique `EXP-XXXXXX` ID generation), `ExpenseEntryModel`, and `LocalExpenseRepository` backed by `SharedPreferences`.
Built the dedicated `ExpenseEntryScreen` supporting title, amount, category chips, interactive date picker, description, group selector, payer quick-chips, and payment mode (`UPI`, `Cash`, `Card`, `Bank transfer`).
Built `ExpenseDetailsSheet` and updated `ActivityTile`, `ActivityScreen`, `HomeScreen`, and `SplitraApp` so saved expenses persist locally, update live totals, appear in the expense list, and support full inspection and deletion.
Verified with `flutter analyze` (0 issues), `flutter test` (30/30 passing including compact `320x640` overflow checks), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` is `2026-12-31__13-03-19.log` (0 bytes), preceded by `2026-12-31__12-08-58.log` (4660 bytes).
File contents were not read or reproduced into the changelog.
All expense entry features, persistence, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [84bd16a] - 2026-12-31 13:01:56 IST

- **Progression**: `092388b` --> `0280ce9` --> `84bd16a`
- **Old Commit Hash**: `092388b`
- **New Commit Hash**: `84bd16a`
- **Timestamp (IST)**: `2026-12-31 13:01:56 IST`
- **Commit Message**: `feat(members): add member invites by name, email, or link with roles and statuses`

### Progression Summary
Added `GroupMember` domain entity (`MemberRole`, `ParticipationStatus`, `MemberInviteMethod`), `AddGroupMember` use case (manual name, validated email, or generated invitation link with duplicate checks), and `GroupMemberModel` JSON serialization with legacy migration support.
Extended `ExpenseGroup` and `LocalGroupRepository` to persist full member profiles, roles, emails, invite links, and active/pending/declined participation statuses across sessions.
Built `AddMemberSheet` (`Name` / `Email` / `Link` segmented modes, copyable invite link generator, role chips), `MemberProfileTile` (initials avatar, role/status badges, quick role/status/remove menu), and upgraded `GroupDetailsSheet` with live member management.
Verified with `flutter analyze` (0 issues), `flutter test` (26/26 passing including compact `320x640` overflow checks), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__12-08-58.log` (0 bytes), preceded by `2026-12-31__11-00-11.log` (1319 bytes).
File contents were not read or reproduced into the changelog.
All member management features, UI components, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [092388b] - 2026-12-31 12:50:51 IST

- **Progression**: `6dd3c24` --> `7c50b59` --> `092388b`
- **Old Commit Hash**: `6dd3c24`
- **New Commit Hash**: `092388b`
- **Timestamp (IST)**: `2026-12-31 12:50:51 IST`
- **Commit Message**: `feat(groups): add expense group creation, unique ID generator, and local persistence`

### Progression Summary
Added Clean Architecture group layer: `ExpenseGroup` entity, `GroupRepository` contract, `CreateExpenseGroup` use case (validating name/members and deduplicating), `GroupIdGenerator` (`GRP-XXXXXX` collision-free IDs), `ExpenseGroupModel`, and `LocalGroupRepository` backed by `SharedPreferences`.
Built `CreateGroupSheet` (name, description, category chips, comma-separated/chip members, live unique Group ID badge) and `GroupDetailsSheet` (copyable Group ID, description, balance badge, created date, and member list).
Updated `GroupPreviewCard`, `GroupsScreen`, `HomeScreen`, and `SplitraApp` so created groups persist locally, appear across both Groups and Dashboard, and remain searchable by name, description, ID, or member.
Verified with `flutter analyze` (0 issues), `flutter test` (20/20 passing including compact `320x640` overflow checks), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__12-08-58.log` (0 bytes), preceded by `2026-12-31__11-00-11.log` (1319 bytes).
File contents were not read or reproduced into the changelog.
All group creation logic, UI sheets, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [6dd3c24] - 2026-12-31 12:38:16 IST

- **Progression**: `bd9103f` --> `e2843c2` --> `6dd3c24`
- **Old Commit Hash**: `bd9103f`
- **New Commit Hash**: `6dd3c24`
- **Timestamp (IST)**: `2026-12-31 12:38:16 IST`
- **Commit Message**: `feat(dashboard): add expense overview stat cards, pending requests, and completed payments`

### Progression Summary
Enhanced `SummaryStatCard` with optional badge chips, subtitles, and `FittedBox` overflow protection for crisp financial KPI presentation across screen sizes.
Added pending requests (`3 pending`, `₹1,640.00`) and completed payments (`4 settled`, `₹3,120.00`) metrics to `PreviewData` and `AppStrings`.
Upgraded `HomeScreen` with a responsive `Expense overview` section (`Total shared expenses`, `Pending requests`, `Completed payments`), custom `SplitraLogo` greeting header, notification count badge, quick actions, all group summaries, and recent activities.
Verified with `flutter analyze` (0 issues), `flutter test` (15/15 passing), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__12-08-58.log` (0 bytes), preceded by `2026-12-31__11-00-11.log` (1319 bytes).
File contents were not read or reproduced into the changelog.
All dashboard enhancements, tests, and commits in this progression were performed through the AI assistant workflow.

---

## [bd9103f] - 2026-12-31 12:29:33 IST

- **Progression**: `c428397` --> `f3269c7` --> `bd9103f`
- **Old Commit Hash**: `c428397`
- **New Commit Hash**: `bd9103f`
- **Timestamp (IST)**: `2026-12-31 12:29:33 IST`
- **Commit Message**: `feat(onboarding): add custom feature illustrations for three onboarding screens`

### Progression Summary
Added custom layered illustrations in `onboarding_illustrations.dart`: `SharedExpensesIllustration` (bill card + member avatars), `TrackContributionsIllustration` (donut chart ring + contribution pills), and `InstantUpdatesIllustration` (live notification stack + alert badge).
Upgraded `OnboardingScreen` to showcase Splitra's three requested features (`Manage shared expenses`, `Track contributions`, `Get instant updates`) with feature step badges, `Back`/`Next` buttons, `Skip` option, animated indicators, and `Get started` button.
Updated `splash_onboarding_test.dart` to verify all three onboarding titles and responsive overflow safety on `320x640` and `390x844` screens.
Verified with `flutter analyze` (0 issues), `flutter test` (15/15 passing), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__12-08-58.log` (0 bytes), preceded by `2026-12-31__11-00-11.log` (1319 bytes).
File contents were not read or reproduced into the changelog.
All onboarding illustrations, screen updates, testing, and commits in this progression were performed through the AI assistant workflow.

---

## [c428397] - 2026-12-31 12:23:39 IST

- **Progression**: `489d966` --> `2e83a6d` --> `c428397`
- **Old Commit Hash**: `489d966`
- **New Commit Hash**: `c428397`
- **Timestamp (IST)**: `2026-12-31 12:23:39 IST`
- **Commit Message**: `feat(auth): add login, registration, validation, and forgot password flow`

### Progression Summary
Added reusable form validation helpers (`Validators`) covering full name, email format, password rules, confirm-password matching, and password strength scoring.
Created `AuthTextField` (with show/hide password toggle) and `ForgotPasswordSheet` (validated email input with confirmation state), plus crisp error borders in `AppTheme`.
Built responsive `LoginScreen` and `RegisterScreen` with password strength meter and wired `SplashScreen` -> `OnboardingScreen` -> `LoginScreen` / `RegisterScreen` -> main shell, plus sign-out and user display on `ProfileScreen`.
Verified with `flutter analyze` (0 issues), `flutter test` (15/15 passing), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__12-08-58.log` (0 bytes), preceded by `2026-12-31__11-00-11.log` (1319 bytes).
File contents were not read or reproduced into the changelog.
All auth screen, validation, testing, and commit steps in this progression were performed through the AI assistant workflow.

---

## [489d966] - 2026-12-31 12:17:23 IST

- **Progression**: `b88a0fb` --> `dfe3656` --> `489d966`
- **Old Commit Hash**: `b88a0fb`
- **New Commit Hash**: `489d966`
- **Timestamp (IST)**: `2026-12-31 12:17:23 IST`
- **Commit Message**: `feat(splash): add animated Splitra splash screen and onboarding flow`

### Progression Summary
Added a custom geometric `SplitraLogo` widget drawn with `CustomPaint` reflecting Splitra's emerald-teal and warm amber palette.
Built an animated `SplashScreen` featuring the logo with a pulsing halo ring, app name, tagline `"Share expenses, stay connected"`, animated progress bar, pulsing dots, and automatic transition to onboarding.
Built a 3-slide responsive `OnboardingScreen` with skip/next/get-started controls and wired the smooth `SplashScreen` -> `OnboardingScreen` -> main shell flow inside `SplitraApp`.
Verified with `flutter analyze` (0 issues), `flutter test` (8/8 passing including splash auto-navigation and compact `320x640` layouts), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` is `2026-12-31__12-08-58.log` (0 bytes), preceded by `2026-12-31__11-00-11.log` (1319 bytes).
File contents were not read or reproduced into the changelog.
All splash, onboarding, test, and commit steps in this progression were performed through the AI assistant workflow.

---

## [b88a0fb] - 2026-12-31 11:17:15 IST

- **Progression**: `6df50ab` --> `2132996` --> `b88a0fb`
- **Old Commit Hash**: `6df50ab`
- **New Commit Hash**: `b88a0fb`
- **Timestamp (IST)**: `2026-12-31 11:17:15 IST`
- **Commit Message**: `feat(ui): design modern responsive Splitra interface and smooth navigation`

### Progression Summary
Upgraded Splitra's Material 3 design system with a refined emerald-teal and amber palette, layered light/dark surface tokens, typography scale, and responsive layout helpers (`Responsive`, `ResponsiveContainer`).
Added polished reusable UI widgets (`BalanceHeroCard`, `CategoryIconBadge`, `QuickActionTile`, `GroupPreviewCard`, `ActivityTile`, `QuickAddExpenseSheet`) and UI-only preview data for visual showcase.
Redesigned Home, Groups (with search & category chips), Activity (with summary stats & filter chips), and Profile (with Auto/Light/Dark segmented switcher), plus smooth fade-indexed navigation transitioning to `NavigationRail` on expanded screens.
Verified with `flutter analyze` (0 issues), `flutter test` (6/6 passing across 320x640, 390x844, and 840x900 viewports), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` remains `2026-12-31__11-00-11.log` (11 bytes), preceded by `2026-12-31__10-54-25.log` (790 bytes).
File contents were not read or reproduced into the changelog.
All UI implementation, responsive verification, and commits in this progression were performed through the AI assistant workflow.

---

## [6df50ab] - 2026-12-31 11:11:43 IST

- **Progression**: `a95a8d8` --> `6df50ab`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `6df50ab`
- **Timestamp (IST)**: `2026-12-31 11:11:43 IST`
- **Commit Message**: `feat(setup): scaffold Splitra app with clean architecture and reusable widgets`

### Progression Summary
Rebranded the Flutter template in `Source-Code/` from `rainwater_calculator` to `splitra` (`com.example.splitra`) across Dart, Android, and Web configs.
Established a Clean Architecture folder layout under `lib/` (`core/`, `data/`, `domain/`, `presentation/`, `di/`) with Material 3 light/dark themes and local storage setup.
Added reusable UI components (`AppButton`, `AppCard`, `EmptyStateView`, `SectionHeader`, `SplitraAppBar`, `SummaryStatCard`) and a 4-tab navigation shell (Home, Groups, Activity, Profile).
Verified with `flutter analyze` (0 issues), `flutter test` (4/4 passing), and `flutter build web --release`.

### Keylogger Report
Latest file in `setup/keylogger/Windows/logs/` is `2026-12-31__11-00-11.log` (11 bytes), preceded by `2026-12-31__10-54-25.log` (790 bytes).
File contents were not read or reproduced into the changelog.
All project scaffolding, verification, and commits in this progression were performed through the AI assistant workflow.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
