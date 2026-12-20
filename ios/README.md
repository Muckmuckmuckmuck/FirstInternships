# FirstInternships iOS
Native SwiftUI app targeting iOS 17+. No account required. Explore the full public catalog, search/filter by exact published college year or field, open official applications, and locally track application status. No resume uploads, newsletter sign-in, purchases, analytics, or server-side planner synchronization in this initial app.

## Build
From repo root:
```sh
node scripts/mobile-catalog.mjs
cd ios
swift make-icon.swift
xcodegen generate
open FirstInternships.xcodeproj
```
Choose your Apple Developer team and confirm the provisional bundle identifier. The build bundles an offline catalog and refreshes from the static HTTPS /mobile-catalog.json endpoint after the website deployment. No private keys are needed. Generated project/catalog are ignored. The release archive still needs screenshots, device accessibility and offline testing, signing, privacy disclosure and App Store Connect submission.

## Shared backend
No mobile catalog or planner Supabase credentials are necessary: the catalog is public and the planner stays on device. Existing newsletter and talent website accounts stay separate from this mobile release.
