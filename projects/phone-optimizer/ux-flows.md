# Phone Optimizer: UX Flows

Owner: UX/UI Designer. Issue #22. Inputs: `prd.md`, `requirements.md` (F1-F11, X1-X13), `vision.md`, `research/feasibility.md`. Design tokens and components: `design-system.md`. Screen specs: `screens/`. Labels: **[A]** assumption, **[U]** unverified. Single user (the owner), so no persona set; one persona below.

## 1. Persona, jobs, principles
- **Owner (Shubham), Nothing Phone (1), Android 15.** Technical, wants control and every feature, tolerates setup (Shizuku), distrusts "booster" apps. [A, from PRD]
- Jobs: (1) see what the phone really reports; (2) reach the right system screen fast; (3) clear space safely; (4) know exactly what an action did.
- Principles: Honest (source on every number), Tiered (feature works at its level, shows the next level), Safe (preview, confirm, protect, undo, history), Calm (no urgency, little motion), Modular (one pattern reused across features).

## 2. Information architecture and navigation
```
Shell (adaptive navigation)
 |- Home            -> Battery detail, Memory detail, Shortcuts, History (latest), Access summary
 |- Tools           -> Cache helper (F4), Brightness presets (F5)
 |                  -> Advanced (Wave B): Batch cache clear (F7), Stop apps (F8), Junk scan (F9),
 |                                        Photo finder (F10), Large files (F11)
 |- Settings        -> Appearance, Haptics and sound, Permission manager (X2), History (X10),
                       Help (X4), About (X5)
Onboarding (first run only, re-openable from Settings)
Widget (outside the app)
```
- Compact: `NavigationBar` with 3 destinations (Home, Tools, Settings). Medium: `NavigationRail`. Expanded: rail plus two panes where useful (section 6).
- Back: system back pops within a destination, then returns to Home, then exits (Home is the start). Each tab keeps its own back stack and scroll state. Predictive back supported. [A]
- Deep links (internal): widget buttons and notifications open `Home`, `Battery`, `Shortcuts`; no external deep links accepted (no INTERNET, no exported intent that performs actions). [A]
- Tools shows Wave B items under an "Advanced" header with an `AccessStateCard` reflecting elevated mode; they are always visible (so the owner sees what exists) but show their state; if the build excludes the advanced layer (X11) the section is absent, not disabled.

## 3. First run and onboarding
```mermaid
flowchart TD
  A[Launch first time] --> B[Welcome: what the app does, what it never does]
  B --> C{Per access card}
  C --> C1[Display settings access WRITE_SETTINGS: Allow / Skip]
  C --> C2[Usage access optional: Allow / Skip]
  C --> C3[Elevated mode Shizuku: Set up / Skip]
  C --> C4[Photos and videos: Allow / Skip]
  C --> C5[All files access: Allow / Skip]
  C1 & C2 & C3 & C4 & C5 --> D[Summary: what is on, what is off, what will ask later]
  D --> E[Home]
```
- Wave A needs nothing: the welcome has a prominent "Start" that goes straight to Home; the access cards are a second, optional step "Set up extra features" (skippable as a whole). Rationale: honest, low pressure; matches X1. [A]
- Each card states: what it enables, why Android requires it, what keeps working if skipped, how to undo it (Section "Permission manager"). Text is the Play prominent-disclosure draft.
- Onboarding never requests all at once; each Allow opens exactly one system screen/dialog and returns to the card with the new state.
- Re-openable from Settings > Permission manager. Completing or skipping sets `onboarding_done`; features still prompt at first use if their access is missing (X1).

## 4. Permission and access flows (every access in `requirements.md`)
General state machine for any access (cards use `AccessStateCard`):
```mermaid
stateDiagram-v2
  [*] --> NotAsked
  NotAsked --> Granted: user allows
  NotAsked --> Skipped: onboarding Skip
  NotAsked --> Denied: user declines or backs out
  Skipped --> Prompting: first use of dependent feature
  Denied --> Prompting: user taps dependent feature or "Try again"
  Prompting --> Granted
  Prompting --> Denied
  Granted --> Revoked: changed in system settings (seen on resume)
  Revoked --> Prompting
  Granted --> [*]
```
Rules: (1) State is always re-read on `ON_RESUME`, never trusted from memory. (2) A skip or denial is not nagged: re-prompt only on explicit use of a dependent feature or from Permission manager; at most one rationale per use. (3) After denial the feature stays usable at the lower level in the access table. (4) Granted state shows a "Manage in system settings" link.

| Access | Grant | Deny / back out | Skip (onboarding) | Re-prompt |
|---|---|---|---|---|
| **WRITE_SETTINGS** (F5) | Rationale card, then `ACTION_MANAGE_WRITE_SETTINGS` for this package. On return, `Settings.System.canWrite` true -> card "On", presets enabled. | Returns with canWrite false: card "Off"; preset buttons stay enabled and open Display settings (requirement F5.3 fallback); inline text "Needs display access to change brightness here". | Same as deny, no message. | Tapping any preset when off shows the rationale sheet once, then opens the grant screen. No "don't ask again" exists for special access, so Re-prompt is always possible. |
| **Usage access** (F4 sizes, optional) | Rationale, `ACTION_USAGE_ACCESS_SETTINGS`; verify via app-ops check on resume. | Cache list renders without sizes; a quiet inline banner "Sizes need usage access" with Allow. Queue works. | As deny. | Banner remains but is dismissible per session; Permission manager always shows it. |
| **Shizuku / elevated (L2)** | Four states, see below. After Shizuku is running, app shows Shizuku's permission dialog (via Shizuku API). Granted -> L2 On. | Dialog denied: card "Elevated access denied", button "Ask again". If the user chose "deny and don't ask again" in Shizuku, the card says "Allow this app in Shizuku's authorized apps" with Open Shizuku. | As deny. Wave B screens show their lower-level fallback. | From any Wave B screen's `AccessStateCard` or Permission manager. |
| **All-files access** (F9, F11 part) | Rationale ("lets the app list files outside media folders; never reads inside other apps' private folders"), `ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION`; verify with `Environment.isExternalStorageManager()` on resume. | Scan uses a user-picked folder (SAF `ACTION_OPEN_DOCUMENT_TREE`): button "Pick a folder to scan". Large files limited to media and Downloads. | As deny. | At first use of Junk scan / Large files "other folders". Always available in Permission manager. |
| **READ_MEDIA_IMAGES / READ_MEDIA_VIDEO** (F10, F11) | Runtime dialog after a rationale card. On Android 14+ the dialog may offer "Select photos and videos": treat as **Limited access** (state "Some photos only"), scan only the granted set, show "Allow all" action. | Denied once: Photo finder offers picker mode (`PickVisualMedia`, user selects a set to compare); card "Photos not allowed". Denied twice, the system stops showing the dialog: card text changes to "Android won't ask again. Open app settings to allow" with a button; picker mode remains. | As deny. | Rationale sheet on next entry to Photo finder / Large files; after "won't ask again" only the settings route is offered. |
| **Photo-picker fallback** (F10) | Not a permission: always available, no rationale needed. | n/a | n/a | n/a. Copy states honestly: "Compares only the photos you pick." |
| **System delete/trash request** (F10, F11) | `MediaStore.createDeleteRequest/createTrashRequest` system dialog is the confirmation. | User declines in the system dialog: nothing deleted, result "Nothing deleted". | n/a | Re-selects. |

### Elevated mode (Shizuku) states, as the user sees them
| State | Card title and body | Primary action | Wave B screen behavior |
|---|---|---|---|
| Not installed | "Elevated mode is off. Needs the Shizuku app." | "How to set up" (opens Help guide; link to Shizuku's official page, verified at build [U]) | Fallback path shown (guided queue / App Info link / folder picker) |
| Installed, **not running** | "Shizuku is installed but not running. Start it again, for example after a restart." | "Open Shizuku" and "Show steps" (sheet: 1 Turn on Developer options and Wireless debugging; 2 Open Shizuku, start via wireless debugging; 3 Return here; "Check again") | Same fallback; screen does not hang; no spinner longer than 3 s, then this card |
| Running, permission not granted | "Shizuku is running. Allow this app to use it." | "Allow" (Shizuku dialog) | Fallback until granted |
| Running and granted (L2 On) | "Elevated mode is on." plus the exact capabilities shown | "Manage", "Learn what it can do" | Full Wave B feature |
- Step text for Nothing OS and A063 specifics is **[U]**: Wireless-debugging steps and the restart-needs-restart behavior must be confirmed by the owner in the first spike; Help copy is updated from that result.
- Elevated state is re-checked on resume, every time a Wave B screen opens, and when Shizuku's binder dies. The screen switches to the "not running" card without crash and keeps any previewed selection. [A]
- If Shizuku stops during an action: stop the queue, report partial result honestly ("Cleared 3 of 8 before Shizuku stopped"), history entry says "Interrupted".

## 5. Destructive and stopping actions (F7, F8, F9, F10, F11; X10)
Pattern: **Scan or list -> Preview -> Confirm -> Act -> Measured result -> Undo where possible -> History.**
```mermaid
flowchart LR
  A[List / scan real data] --> B[Preview: grouped, sizes, per-item select]
  B --> C{Protected items?}
  C -->|yes| D[Shown, locked, reason; never selectable]
  C --> E[ConfirmSheet: exact count, size, what will NOT be touched]
  E -->|Cancel| B
  E -->|Confirm| F[Act with real progress and Cancel]
  F --> G[Result: measured before/after, items failed, items skipped]
  G --> H{Undo possible?}
  H -->|trash/restore| I[Snackbar Undo, window length shown]
  H -->|no| J[Statement: cannot be undone]
  G --> K[Local history entry]
```
- **Preview:** nothing selected by default for deletions (explicit opt-in); for cache clear, "selected = largest N" is a convenience button, not preselected. Sizes shown with `ProvenanceLabel`. Items grouped by category; each group collapsible with select-all.
- **Protected items:** system UI, launcher, keyboard, dialer, this app, user-defined list (F8.1); allow-list of paths (F9.4); user media is never in junk scan. Shown as locked rows with `ProtectedBadge` and the reason, so the user sees why something is absent.
- **Confirm:** a `ConfirmSheet` states verb + count + size ("Delete 12 files, 48 MB"), what is not affected, and whether undo exists. The confirm button repeats the verb. No pre-ticked "don't ask again". No countdown. The action button is not at the same spot as the cancel button's previous position (avoids accidental double tap). [A]
- **Progress:** determinate where counts are known, with Cancel; screen stays usable; no fake sweep.
- **Undo:** Photos/videos use trash where available (`createTrashRequest`, Android 11+) with Snackbar "Moved 4 items to trash. Undo" and the system's trash retention stated as "about 30 days [U, depends on device]". Cache clear and force stop cannot be undone: the sheet says so and force stop says "Apps may restart on their own".
- **Result:** "Freed 312 MB (measured)" = measured before/after free space for that storage volume; if the measured number is 0 or negative (other writes occurred), the screen says "No measurable change" rather than the sum of estimates. Partial failures listed.
- **History (X10):** every action logs what, when, how many, result, locally only. Keep last 200 entries or 90 days [A, owner can change]. Clear history is a Settings action with confirm. Screen: `screens/history.md`.

## 6. Adaptive layouts
Width classes (Compose `WindowSizeClass`): Compact < 600dp, Medium 600-839dp, Expanded >= 840dp. Height classes: Compact < 480dp matters for landscape phones and tabletop.
| Context | Navigation | Content |
|---|---|---|
| Phone portrait (Compact) | Bottom `NavigationBar` | Single column; max one pane |
| Phone landscape / split-screen (Compact height or width) | Rail if width >= 600dp, else bar; bar hides on scroll only if height compact | Single column; Home cards in 2 columns if width >= 480dp |
| Foldable closed (cover) | Treated as phone Compact | Same |
| Foldable open flat (Medium/Expanded) | Rail (Medium) / Wide rail or drawer (Expanded) | Two-pane: list and detail (`ListDetailPaneScaffold`) for Cache helper, Preview lists, History; Home 2-3 column grid |
| Foldable **tabletop** (half-opened, horizontal hinge) | Navigation stays on the first/top pane edge | Content on the top half, controls and primary action on the bottom half; no interactive element across the hinge; applies mainly to Photo finder compare view and Battery detail. Driven by `currentWindowAdaptiveInfo()` posture. [U exact API name; adaptive 1.3.0 supports posture per docs claim, not read] |
| Foldable **book** posture (vertical hinge) | Rail | Two panes split at the hinge; no text across the hinge |
| Tablet / large screen (Expanded) | Wide rail or permanent drawer | Two or three panes, content max width 840dp for reading panels |
- Rules: content never clipped at 360dp wide; no fixed heights for text areas; state (scroll, selection, preview) survives rotation and fold/unfold (state lives outside composition; Architect owns mechanism); buttons stay reachable with one hand on compact (primary action in bottom area).
- Design assumptions [A]: only the owner's phone (A063, not foldable) is available; no foldable and no emulator.
- **Verification without an emulator (design intent; test mechanics deferred to Architect/QA in #21):**
  1. Compose previews at 360, 411, 600, 840dp wide and 1.0 / 1.3 / 2.0 font scale, in light/dark, checked by the Designer against the spec.
  2. On the A063: Developer options > "Smallest width" set to 600 and 840dp (changes the window size class) plus Settings > Display > Font size and Display size at maximum. Reset afterwards. [U exact menu names on Nothing OS]
  3. Split-screen and pop-up/freeform window on the A063 produce small windows that exercise the same size-class code.
  4. Posture logic tested by injecting fake posture/fold values into the adaptive-info provider (unit test); real hinge behavior stays **unverified** until a foldable or emulator is available. Mark foldable acceptance criteria "not verified on device" in QA reports. [A]

## 7. Honest design checklist (applies to every screen)
- No scan theater: scans show real counts and real file names; no animated "analyzing" beyond real progress.
- "Nothing found" is a valid result: states what was searched ("Searched Downloads, Documents and cache folders: 0 files matched"), when, and what was not searched. Never "Your phone is clean" or a score.
- No fear prompts: no red alarm styling for normal states; `statusCaution` only for measured values the phone itself flags (for example battery health class "overheat").
- No fake urgency, no notification nags, no badges on unused features.
- Limits stated where they matter: "Android decides which apps stay in memory" on Memory; "Opens the system screen. You tap Clear cache" on Cache helper.
- Every number: `ProvenanceLabel` (Reported / Measured / Estimate / Not reported).
- Requirement flags (nothing needs a deceptive pattern). Gaps sent to Product: see `design-decisions.md` section 3.

## 8. Core flow summaries (happy path plus edge states; details in screen specs)
| Flow | Steps | Edge states covered |
|---|---|---|
| Check battery | Home -> Battery card -> `screens/battery.md` | no cycle count; no design capacity; charging/discharging change; hot |
| Open a power-saving setting | Home or Shortcuts -> tap -> system screen | target missing -> fallback message |
| Dim screen | Brightness -> preset -> done -> Restore | no WRITE_SETTINGS; restore after app killed (persisted previous values) |
| Guided cache clear | Cache helper -> select -> Start -> per-app App Info -> Next/Skip -> summary | sizes unavailable; app uninstalled mid-queue; user leaves and returns |
| Batch cache clear (L2) | Advanced -> select -> preview -> confirm -> result | not running; interrupted; zero measured change |
| Stop apps (L2) | list -> preview -> confirm -> result | protected apps; apps restart |
| Junk scan | choose scope -> scan -> preview -> confirm -> result | no All-files access; nothing found; deletion failures |
| Photo finder | permission/picker -> scan (cancellable) -> groups -> compare -> choose keeps -> system dialog | limited access; no duplicates; 5k+ library; user declines dialog |
| Large files | list -> open or delete -> confirm | media only; file vanished |

## 9. Success measures (heuristic, local only; no analytics per X8) [A]
Task success and time on task are measured in the owner's usability sessions (`design-decisions.md` section 4). In-app "events" are only local history entries; no telemetry. Per-screen "Events" fields therefore read "none (X8)" or name the local history entry.
