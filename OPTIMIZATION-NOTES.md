# Lift It bandwidth update
Replace the matching files at the repository root. No SQL migration required.

- Blue theme; gold completion and strength tier colors retained.
- Workout uploads target 100 KB at <=800 px; avatars target 25 KB at <=384 px. Existing images unchanged.
- Browser-native lazy loading and HTTP caching; account/week scoped signed URL metadata reused for one hour. Browser may evict cached images. Existing signed URLs remain valid until expiry; this is not immediate revocation of previously downloaded bytes.
- Feed renders ten items at a time with Load more. Metadata is still fetched for the current week, not server-side pagination.
- Reaction state updates optimistically; no full reload on reaction.
- Group history queried on opening Groups; own calendar dates still fetched for the year to preserve annual counts and streaks. Group history is not individually fetched on expansion. No TanStack Query dependency added.
- Concurrent refreshes deduplicated; hidden tabs skip weekly clock work; retry screen for major request errors. No periodic data polling added.

Validation: TypeScript syntax transpilation only; full build and live Supabase tests not run. Before production, test signup/login, workout upload, group switching, historical stats, reactions, avatar crop, logout and weekly cutoff. Compare browser Network transferred bytes on repeat visits. This update cannot reset a Supabase quota restriction.
