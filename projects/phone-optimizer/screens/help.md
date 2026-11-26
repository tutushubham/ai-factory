# Screen: Help
Req: X4 | Access: L0 | Route: Settings > Help (also "?" in top bar of each feature screen, deep-linking to that entry)
## Purpose
Plain-language description of each feature, its limits, and the setup guides. Every feature has an entry (X4).
## Layout
Searchless short list (under 20 entries) of `ListItem`s, grouped: Battery, Shortcuts, Widget, Cache helper, Brightness, Memory, Batch cache clear, Stop apps, Junk scan, Photo finder, Large files, History, Elevated mode setup, Privacy. Detail: heading, "What it does", "What it cannot do", "Access it needs", "What if I skip it". Medium+: list/detail panes.
## Content rules per entry
Source: `requirements.md` limits; no marketing. Examples: Memory "Android manages memory; this screen only reports it." Cache helper "Opens each storage screen; you tap Clear cache." Stop apps "Apps may restart on their own." Photo finder "Similar photos are not identical; you choose what to keep."
## Guides (steps)
Elevated mode setup (Shizuku start, steps marked "Check on your phone", Nothing OS specifics **[U]** until spike), Allow display settings access, Allow usage access, Allow all files access, Photos limited vs all.
## States
| State | Behavior |
|---|---|
| Normal | Offline static content (no network) |
| Feature excluded from build | Entry absent |
| Guide step not matching the phone | "Menu names differ by phone" note and system search hint |
## A11y checks (A1-A6 plus)
Headings hierarchical; numbered steps as a list semantic; no screenshots (text only) so nothing is image-only; links open system settings via buttons with destination text.
## Events
None.
## Acceptance
Every F-feature has an entry (U check against feature registry); copy review for banned terms.
