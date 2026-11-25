# MacBook handoff — Make Korean Name v1

Only the steps below need the MacBook. Everything else is done in the VM.
Do NOT push from the VM (no repo exists yet).

## 1. Create the GitHub repo (2 minutes, browser)

1. Open https://github.com/new
2. Owner: `busstop22106`, Repository name: `make-korean-name`, Public, no README / .gitignore / license (Muse pushes the code).
3. Tell Muse "repo created" — Muse will push the first snapshot from the VM via the connector.

## 2. Clone + verify (paste into Terminal, one block)

```bash
cd ~/jino
git clone https://github.com/busstop22106/make-korean-name.git
cd make-korean-name
flutter pub get
flutter analyze
flutter test
```

Expected: `flutter analyze` → "No issues found!", `flutter test` → "All tests passed!" (26 tests).

## 3. Real AdMob IDs (AdMob console, then 3 file edits)

1. AdMob console → add app (Android, name "Make Korean Name") → create one banner ad unit.
2. Replace the test IDs:
   - `lib/services/ad_service.dart`: `testAppId` and `testBannerAdUnitId` (keep the `TODO` comments removed when done).
   - `android/app/src/main/AndroidManifest.xml`: the `com.google.android.gms.ads.APPLICATION_ID` meta-data value.
3. Commit + push (paste into Terminal):

```bash
cd ~/jino/make-korean-name
git add -A
git commit -m "Use real AdMob IDs (banner + app ID)"
git push origin main
```

## 4. App icon + splash (before the first build)

No icon assets exist yet (v1 uses the default Flutter icon). Generate a 1024×1024 gold-star-on-navy PNG (same motif as 작명별, do NOT redraw the character — this app has no character; a plain star is fine) and wire it with `flutter_launcher_icons`, or ship the default icon for the internal test and fix it later.

## 5. Release build + Play Console (first internal test)

Paste into Terminal:

```bash
cd ~/jino/make-korean-name
flutter build appbundle --release
```

- Signing: create a NEW upload keystore for this app (do NOT reuse the 작명별 keystore). Back up the `.jks` + passwords the same way as 작명별. `key.properties` goes in `android/` (never commit it).
- Play Console: create app "Make Korean Name", package `com.make.korean.name`, category, English (US) listing, countries: United States, Canada, United Kingdom, Australia, New Zealand, Ireland (English-speaking only — no EEA, no Korea in v1).
- Seller declaration: non-seller (same as 작명별 — EEA/UK not distributed).
- Content rating questionnaire + English privacy policy (state: birth data is processed on-device only, no account, ads by Google).
- Upload the AAB to internal testing, install on the phone via the opt-in link, and check: input → results → detail → share card → saved names → banner ad shows (real device shows a real ad once IDs are live; use the test device ID in AdMob if needed).

## 6. Nothing else is outstanding

- `flutter pub get` succeeded in the VM — no failed dependencies, no stubs. All four deps resolved: `shared_preferences`, `google_mobile_ads`, `share_plus`, `path_provider`.
- No APK/AAB was built in the VM (no Android toolchain there) — the first build must happen on the MacBook (step 5).
- Known v1 limits (by design, not bugs): transliteration is a spelling approximation (user-editable); true-solar-time correction is v2; results use only the curated hanja pool; the detail screen shows English summaries, not the engine's Korean detail strings.
