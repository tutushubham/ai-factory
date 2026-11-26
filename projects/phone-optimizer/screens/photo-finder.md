# Screen: Photo finder (Wave B, F10)
Req: F10.1-F10.4 | Access: READ_MEDIA_IMAGES (+VIDEO for large videos); fallback photo picker | Route: Tools > Advanced > Photo finder
## Purpose
Find exact duplicates and large media, optionally similar shots, and let the user choose what to keep. All on device.
## Layout
- Mode `SegmentedButton`: Duplicates / Large / Similar (experimental). Scan button with Cancel.
- Results: groups (thumbnails, count, size); group detail = compare view (2-4 photos side by side on Medium+, swipe pager on Compact; tabletop: photos on top half, actions on bottom half). Per photo: keep/remove toggle (nothing preselected except a suggested keep = largest/oldest, always changeable and labelled "Suggestion"). `Review` -> `ConfirmSheet` -> system delete/trash dialog.
## Access states
| State | Behavior |
|---|---|
| All allowed | Full library scan |
| Limited ("Some photos only", Android 14+) | Scan granted set only; banner `Allow all` |
| Denied / not asked | Card + `Pick photos to compare` (photo picker, selection compared only) |
| Denied twice (system won't ask) | "Android won't ask again. Open app settings" + picker mode stays |
| Video large files | Only with READ_MEDIA_VIDEO; else hidden with reason |
## States
| State | Behavior |
|---|---|
| Scanning | Determinate "Checked 1,200 of 5,000", Cancel, UI responsive (F10.4) |
| No duplicates | "No exact duplicates in 5,000 photos." (honest; not "all clear") |
| Similar group | Labelled "Similar" never "identical" (F10.2) |
| Confirm | "Move 8 photos to trash? You can restore them from the trash for about 30 days [U, system dependent]" |
| System dialog declined | "Nothing deleted" |
| Done | "Moved 8 photos, 22 MB" (size known from files; labelled "Reported size"), Undo snackbar where trash |
| Photo disappeared | Skipped with note |
## A11y checks (A1-A6 plus)
Thumbnails have descriptions like "Photo, 3 MB, taken 12 Mar, group of 2 duplicates" (no content analysis); compare view operable without gestures (Next/Previous buttons); keep/remove has text not only color; reduced motion disables shared-element transitions.
## Events
Local history: counts and size; never thumbnails or names beyond what the user selected.
## Acceptance
Seeded duplicates found (M); no deletion without system dialog (I); 5,000-image scan keeps UI responsive (M).
