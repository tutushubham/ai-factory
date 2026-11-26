# Screen: Settings (incl. Permission manager)
Req: X2, X3, X7, X10 | Access: L0 | Route: Settings tab
## Purpose
Appearance, haptics/sound, access management, history, help, about.
## Layout
Grouped `ListItem` list with section headers: **Appearance** (Theme: System/Light/Dark as radio sheet; "Use wallpaper colors" switch, Android 12+ only), **Feedback** (Haptics switch, Sound switch; supporting text "Also follows your phone's touch feedback setting"), **Access** (Permission manager), **Data** (History, Clear history), **Info** (Help, About).
Medium+: list left, detail right (`ListDetailPaneScaffold`). Persist across restart (X3).
## Permission manager (sub-screen)
One `AccessStateCard` per access, ordered by need: Display settings access, Usage access, Elevated mode (Shizuku), Photos and videos, All files access. Each shows state, what it enables, what depends on it (feature names), actions, and system link.
| Access | States shown | Actions |
|---|---|---|
| Display settings (WRITE_SETTINGS) | On / Off | Open system screen; "What it does" |
| Usage access | On / Off (optional) | Open system screen |
| Elevated mode | Not installed / Installed, not running / Running, not allowed / On / Allowed but interrupted | Open Shizuku, Show steps, Allow, Check again |
| Photos and videos | All / Some photos only / Not allowed / Not allowed, Android won't ask again | Allow, Allow all, Open app settings |
| All files access | On / Off | Open system screen |
Top of screen: summary "3 of 5 on". Footer: `Run setup again`. Re-read on every resume; a revoked access shows "Turned off in system settings".
## States
| State | Behavior |
|---|---|
| Dynamic color unavailable (API under 31) | Switch hidden |
| Haptics switch off | No app haptics; system setting still honored when on |
| Sound switch on while system touch sounds off | Supporting text "Your phone's touch sounds are off, so nothing will play" |
| Advanced layer excluded from build | Elevated, Photos and All files cards absent |
| History cleared | Snackbar "History cleared" (no undo; stated in confirm dialog) |
| Shizuku API unavailable/crash | Card "Cannot check elevated mode" + Check again |
## Copy
Confirm clear history: "Delete the list of past actions? This cannot be undone. It does not change anything on your phone."
## A11y checks (A1-A6 plus)
Switches have labels and state; radio group labelled; each card heading is a heading; buttons descriptive ("Open usage access settings"); state not by color alone.
## Events
None.
## Acceptance
Persist after restart (I, X3); permission states match system (M, X2); every state in the table is reachable by fake input in a screenshot test (U/I).
