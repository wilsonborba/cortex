## v2.13.0 - 2026-12-27


### Features

- Upgrade `asodya_ui` to `v0.6.0` and enforce `AS3.CHROME.MATRIX.01` responsive top-bar and right-drawer rules across landing and workspace shells while keeping the VR teenager and robot cast intact
- Synchronize the locked Cortex L1 Extruded Cube mark across Web, Android, iOS, macOS, Linux, Windows, and bundled brand assets
- Add `apple-release-ipa.yml` on `macos-15-intel` to build and publish `cortex-<version>-ios-manual.ipa` and `SHA256SUMS` on GitHub Releases


## v2.12.0 - 2026-12-27


### Features

- Upgrade `asodya_ui` to `v0.5.0`, regenerate web favicon and PWA icons from L1 Extruded Asodya Cube cortex mark, expose separate `AsodyaLanguageSelector` (`EN` / `PT` / `TH`) and Sun/Moon `AsodyaThemeToggle` controls on desktop top bars, and configure `288px` responsive drawers


### Bug Fixes

- Capture `Uri.base` before `usePathUrlStrategy()` so `/sync?auth_exchange_token=...` is preserved cleanly across web startup (`AS3.SSO.CALLBACK.01`)


### Refactor

- Apply `AS3.LAWS.v1` restraint across landing cards, install sections, usage metrics, settings, and native legal onboarding while keeping the VR teenager and robot cast intact


## v2.11.2 - 2026-12-27


### Features

- Replace woman cast with futuristic robot, VR teenager, and robot dog


## v2.11.1 - 2026-12-26


### Bug Fixes

- Add canonical viewport meta tag


### Chores

- Synchronize development with v2.11.0

- Synchronize feature line with v2.11.0

## v2.11.0 - 2026-12-26


### Bug Fixes

- Remove core UI import, pin asodya_ui v0.1.0, and clean legacy refs


### Chores

- Promote v3 redesign to development


### Features

- Redesign Cortex with asodya_ui v3 and canonical portals

## 2.10.1

- Add desktop update checks for Linux and macOS.

## v2.10.0 - 2026-12-23


### Chores

- Synchronize development with v2.9.3

- Synchronize feature line with v2.9.3

- Promote web dictation to development


### Features

- Add microphone dictation to chat and remote composers

## 2.9.3

- Simplify Apple downloads to one universal macOS app and separate direct iPhone and iPad actions, using the existing gateway downloads.
- Use a generic Download app Home action that opens all platform choices independently of Android metadata.
- Keep installation instructions secondary and preserve Android and CLI choices in English, Portuguese and Thai.

# Changelog

## v2.9.2 - 2026-12-16

- Add public Downloads navigation and individual iPhone/iOS and iPad/iPadOS cards, with manual IPA installation instructions and separately verified App Store/TestFlight availability.
- Expose the tested Mac development ZIP with its notarization status and contextual Linux/macOS/Android-Termux CLI archives through fixed API download routes, preserving the existing one-command installer and Android APK.

## v2.9.1 - 2026-12-15

- Remove restricted Keychain sharing entitlements from standalone Mac builds and disable implicit Release debugging entitlement injection, preserving sandbox, network, file and audio permissions.
- Use the user login Keychain consistently for standalone Mac handoff and authenticated requests, migrate accessible older entitled entries, and preserve logout/cancel tombstones against stale credential restoration.
- Verify the actual native Log in button reaches the OS browser launcher and restores its pending handoff; Apple distribution still requires an approved signed channel.

## v2.8.1 - 2026-12-13

### Architecture

- Move the eight landing image assets from root `assets/images/` into `lib/presentation/frontend/assets/images/` to align with the presentation layer structure, update `pubspec.yaml`, `LandingImages`, and landing asset tests, and remove the empty root `assets/` directory.
- Add `/.cache/` to `.gitignore` for project-local build and verification caches.

## v2.8.0 - 2026-12-11

### Fixes

- Show failed Remote CLI turns and error details (`parent_error`, `turn_end`, and persisted `errorNumber`/`errorMessage`), refresh conversation history on completion or failure, handle `/new` conversation switches without replaying stale SSE events, and stop infinite 404 stream retries on unavailable output journals.
- Measure Remote sidebar layout width with `LayoutBuilder` so sidebar collapse works inside `AppShell` navigation rail layouts and preserve active remote sessions across navigation or resize rebuilds (#101).
- Sync Cortex API process error numbers 1069 through 1077 across English, Portuguese, and Thai localizations.

## v2.7.3 - 2026-12-10

- Collapse and restore the Remote session sidebar while keeping the selected session, connection and prompt draft. The conversation uses the available space (#101).

## v2.7.2 - 2026-12-09

### Fixes

- Admin telemetry reads the event user as `user_uuid_id`, the name Cortex API v2.11.0 returns. The usage view shows the user again (#100).
- The web exchange and the native handoff status, finish and cancel calls name the application `app_id` (gateway v1.5.1) (#100).

## v2.7.1 - 2026-12-08

### Fixes

- Fix the web release build: the file picker removes its hidden input in a closure, because dart2js refuses tear-offs of browser interop members. Version 2.7.0 did not compile for the web.

## v2.7.0 - 2026-12-08

### Features

- Show the CLI install command and the Android download in the landing hero, next to Start chat.
- Show the running build version (version, commit and build time) in the account menu.
- Add Settings > Chats for the account chat defaults. The chat options menu now changes only the current chat, marks the default value and can go back to the account defaults.

### Fixes

- Upload each attachment alone with a 10 minute limit and an explicit error for each file. Attachments no longer need a vision model, and images wait until a vision model is selected.
- Hide `/resume` from the phone command picker for Remote sessions.

## v2.6.1 - 2026-12-08

### Fixes

- Remove direct client-side GitHub fallback URLs for Android APK downloads; rely solely on the `api.asodya.com` backend proxy (`/apps/cortex/v1/downloads/android` and `/downloads/android/apk`).
- Add `scripts/package_android_app.sh` for verified release-signed Android APK packaging.

## v2.6.0 - 2026-12-08

### Features

- Move Usage from the sidebar/rail to the User account button and Settings tabs (`/v1/settings/usage`), keeping Remote sessions in the primary sidebar/rail.
- Subscribe to user events (`GET /me/events`) for cross-device `chat_deleted` synchronization and active route closing across Chat and Remote views.
- Add multi-file batch upload (`POST /files/batch`, max 10 attachments per turn) with saved `input_attachments` hydration and per-turn effort/memory-scope controls backed by `/me/settings` and `PATCH /chats/{id}/settings`.
- Display the workspace path on Remote CLI sessions and add a collapsible work trace accordion on Remote turns.
- Sync Cortex API process numbers 1051..1068 across EN, PT, and TH localizations.

### Bug Fixes

- Handle `RemoteCliFailure` when deleting a Remote CLI conversation or session so real gateway/API error details surface cleanly.

## 2.5.5

Fall back to the GitHub Releases Android APK download when the gateway download service is unavailable.

## 2.5.4

Preserve chronological order for Remote slash commands across transcript refreshes, avoid blanking live streamed answers during running transcript sync, improve cross-client Remote event correlation, and add conversation/session delete controls in Remote.

## 2.5.3

Fix the public CLI installer shim for zero-argument invocations on macOS Bash 3.2.

## 2.5.2

Remote messages show their attached filenames after sending and when reopened. The API selects the document reader for Android and web uploads.

## 2.5.1

- Attach PDFs, Word documents, text files, and images to Remote CLI sessions from the file picker.

## v2.5.0 - 2026-12-06

### Features

- Restore complete saved CLI conversations in Remote, with chronological history pagination and canonical output replay.
- Resume an explicitly shared conversation on a compatible connected CLI, keeping private CLI history separate.

### Bug Fixes

- Correlate phone prompts and cancellation by command/output IDs without matching repeated message text.
- Fence stale history, device selection and binding responses; replace terminal snapshots without duplicating streamed answers.
- Reconcile completed answers while preserving explicitly active child execution.



## v2.4.6 - 2026-12-05


### Bug Fixes

- Resolve cancellation acknowledgements by their queued command IDs without clearing unrelated work

- Keep measured waveform inside its canvas

- Correlate early command results through bounded replay

- Preserve toolbar space during dictation

- Keep retry controls compact on phones

- Own mutable captured audio bytes


### Chores

- Synchronize Cortex 2.4.5 release

- Prepare Cortex 2.4.6 notes


### Features

- Add Android dictation and typed remote commands

- Display bounded typed command output

## v2.4.5 - 2026-12-05


### Bug Fixes

- Synchronize conversation CRUD state

- Refresh canonical order after pin changes

- Fit phone title editing and verify routed mutations


### Chores

- Synchronize Cortex 2.4.4 release

- Prepare Cortex 2.4.5 and refresh installer help


## v2.4.4 - 2026-12-05


### Bug Fixes

- Preserve failed attachment send state

- Stop stale attachment retries

- Integrate Cortex 2.4.4


### Chores

- Synchronize Cortex 2.4.3 release

- Synchronize Cortex 2.4.3 release

- Prepare Cortex 2.4.4

- Validate Cortex 2.4.4

- Stage Cortex 2.4.4

- Prepare Cortex 2.4.4 stable release

- Release Cortex v2.4.4


## v2.4.3 - 2026-12-05


### Bug Fixes

- Authenticate native chat and remote event streams

- Integrate authenticated native streams

- Enable bounded native file picking

- Integrate native attachment selection

- Prepare authenticated chat and attachments in 2.4.3

- Integrate Cortex 2.4.3 chat and attachment recovery

- Validate Cortex 2.4.3 recovery in development


### Chores

- Synchronize Cortex 2.4.2 release

- Synchronize Cortex 2.4.2 release

- Prepare Cortex 2.4.3 stable release

- Integrate Cortex 2.4.3 stable release

- Release Cortex v2.4.3


## v2.4.2 - 2026-12-05


### Bug Fixes

- Ensure native plugins register for sign-in (#85)

- Integrate native plugin registration recovery

- Integrate Cortex 2.4.2 native login recovery


### Chores

- Synchronize Cortex 2.4.1 release

- Synchronize Cortex 2.4.1 release

- Prepare Cortex 2.4.2 stable release

- Release Cortex v2.4.2


## v2.4.1 - 2026-12-05


### Chores

- Synchronize Cortex 2.4.0 release metadata

- Prepare Cortex 2.4.1 stable release

- Release Cortex v2.4.1


### Features

- Add legal acceptance and stale session recovery

- Integrate legal acceptance and session recovery

- Integrate Cortex 2.4.1 delivery


## v2.4.0 - 2026-12-05


### Bug Fixes

- Clarify desktop session selection

- Isolate CLI turns and in-flight prompts

- Constrain long model labels on narrow screens

- Preserve strict legacy input payloads

- Preserve model menu shadows

- Keep legacy T0 composer unchanged

- Keep CLI availability copy user-facing

- Keep installer out of SPA rewrite

- Resolve root review gates for Android manifest, session validation, and timeouts (#85)

- Resolve vault cleanup, startup error recovery, and 30m handoff expiry (#85)

- Fail closed on pre-clear errors before credential write (#85)

- Restore run metadata from history

- Render terminal history metadata accurately

- Simplify installation to the owner requested command (#88)

- Use official crisp Asodya 512 master for Android launcher and web icons (#85)

- Use the approved single command installer (#88)

- Refresh native and history review on accepted installation base (#85, #89)

- Restore reviewed saved history metadata (#89)

- Refresh pending platform review on accepted history (#85)

- Resolve cross-platform assets, launch screens, and identifiers (#85)

- Resolve Android splash bitmap, Windows multi-size ICO, and Linux bundle installation (#85)

- Integrate reviewed Asodya platform assets and installation wiring (#85)

- Bound artifact and turn history state

- Time out idle file errors and ignore stale artifacts

- Ignore orphan lifecycle events

- Align composer focus and turn rhythm

- Integrate reviewed Fluent conversation and composer (#86)


### Chores

- Merge v2.3.2 back to development

- Merge v2.3.2 back to feature/main

- Forward align with accepted feature/main 965078f

- Pin exact locked versions for crypto 3.0.7 and flutter_secure_storage 10.3.4 (#85)

- Include exact native session dependency pins (#85)

- Integrate reviewed Cortex 2.4.0 delivery

- Prepare Cortex 2.4.0 changelog

- Prepare Cortex 2.4.0 stable release

- Release Cortex v2.4.0


### Documentation

- Record Android login handoff for #85

- Record model selector compatibility fixes

- Record reviewed installation entry

- Record approved one-line installation

- Record reviewed history metadata recovery

- Record reviewed native entry and branding (#85)

- Record reviewed remote conversation (#86)


### Features

- Add Android remote session transport

- Add native account handoff for #85

- Add protected Android session controls

- Add Cortex CLI installation help

- Parse and send selected chat profiles

- Add profile selection to the chat composer

- Add stable CLI and Android install entry

- Integrate reviewed CLI installer entry and Android help (#88)

- Integrate reviewed Android native entry source (#85)

- Combine reviewed native entry and history recovery (#85)

- Replace CLI installer command with one-line curl snippet and refresh goldens (#88)

- Replace default launcher with Cortex brand logo and configure fail-closed release signing (#85)

- Include official Asodya Android assets and release signing gate (#85)

- Isolate remote CLI turns and preview images

- Reshape session conversation and composer

- Prepare Cortex v2.4.0 web and Android delivery


### Tests

- Keep phone composer visible during CLI activity

- Update full-page CLI screenshots

- Cover late null-id cancel events

- Align screen fixture with CLI event order

- Add remote navigation references

- Cover composer layout and tail following

- Await reconnect replay deterministically


### merge

- Reuse approved Android native entry

- Include accepted model selector compatibility fixes

- Review remote lifecycle and bounded error timeout corrections

- Review producer-shaped remote screen fixture and explicit test dependency

- Refresh reviewed remote navigation visual references

- Review Fluent remote conversation presentation

- Review final Fluent remote composer refinements

- Review deterministic reconnect regression gate


### style

- Format dart files in native session and auth (#85)


## v2.3.2 - 2026-11-16


### Bug Fixes

- Keep alternatives on Thai spans after a split vowel token (#83)

- Merge #83


### Chores

- Merge v2.3.1 back to development

- Merge v2.3.1 back to feature/main

- Prepare development for v2.3.2

- Prepare v2.3.2

- Release v2.3.2


## v2.3.1 - 2026-11-16


### Bug Fixes

- Show the inspection example in the prototype layout (#81)

- Merge #81 prototype layout


### Chores

- Merge v2.3.0 back to development

- Merge v2.3.0 back to feature/main

- Prepare development for v2.3.1

- Prepare v2.3.1

- Release v2.3.1


## v2.3.0 - 2026-11-16


### Chores

- Merge v2.2.3 back to release/v2.2.3

- Merge v2.2.3 back to development

- Merge v2.2.3 back to feature/main

- Prepare development for v2.3.0

- Prepare v2.3.0

- Release v2.3.0


### Features

- Add accessible saved-answer replay (#77)

- Merge #77

- Add honest text links and inspection controls (#78)

- Merge #78

- Inspect a saved answer in place with a hover cursor (#77)

- Merge #77

- Add certainty rail, text links and alternatives radar (#78)

- Merge #78

- Continue a saved answer from a radar alternative (#82)

- Merge #82

- Show the real inspection interaction in the hero (#81)

- Merge #81


## v2.2.3 - 2026-11-14


### Bug Fixes

- Show the signed-in state on the public pages (#75)

- Merge signed-in state on the public pages (#75)


### Chores

- Merge v2.2.2 back to release/v2.2.2

- Merge v2.2.2 back to development

- Merge v2.2.2 back to feature/main

- Prepare development for v2.2.3

- Prepare v2.2.3

- Release v2.2.3


## v2.2.2 - 2026-11-14


### Bug Fixes

- Make dark danger text pass 4.5:1 on raised surfaces

- Find Used in memories with the items search


### Chores

- Merge v2.2.1 back to release/v2.2.1

- Merge v2.2.1 back to development

- Merge v2.2.1 back to feature/main

- Prepare development for v2.2.2

- Prepare v2.2.2

- Release v2.2.2


## v2.2.1 - 2026-11-14


### Bug Fixes

- Show the original images beside clean text (#72)

- Merge original images beside clean text (#72)


### Chores

- Merge v2.2.0 back to release/v2.2.0

- Merge v2.2.0 back to development

- Merge v2.2.0 back to feature/main

- Prepare development for v2.2.1

- Prepare v2.2.1

- Release v2.2.1


## v2.2.0 - 2026-11-14


### Chores

- Merge v2.1.0 back to release/v2.1.0

- Merge v2.1.0 back to development

- Merge v2.1.0 back to feature/main

- Refresh the 11 bundled landing images from the updated archive

- Prepare development for v2.2.0

- Prepare v2.2.0

- Release v2.2.0


### Features

- Fluent 2 foundation tokens (#59)

- Merge Fluent 2 foundation tokens (#59)

- Replace Lucide icons with Fluent UI System Icons (#60)

- Merge Fluent UI System Icons (#60)

- Fluent 2 component themes and shared widgets (#61)

- Merge Fluent 2 component themes and shared widgets (#61)

- Fluent 2 navigation shell, account menu, settings tabs and basic pages (#62)

- Merge Fluent 2 navigation shell and settings tabs (#62)

- Fluent 2 chat transcript, answer blocks and wait states (#63)

- Merge Fluent 2 chat transcript and wait states (#63)

- Fluent 2 composer (#64)

- Merge Fluent 2 composer (#64)

- Readable memory overview in Settings (#65)

- Merge readable memory overview (#65)

- Master and detail personas, Fluent form and fields (#66)

- Merge master and detail personas (#66)

- Fluent 2 usage tabs, cards and tables (#67)

- Merge Fluent 2 usage tabs, cards and tables (#67)

- Bundle the 11 landing images from the local asset archive

- Fluent 2 landing and engineering pages with bundled assets (#70)

- Merge Fluent 2 landing and engineering pages (#70)


### Tests

- Add usage screen screenshots to the screen goldens (#60)

- Merge usage screen screenshots (#60)

- Fluent 2 verification and migration clean up (#69)

- Merge Fluent 2 verification and clean up (#69)


## v2.1.0 - 2026-11-12


### Bug Fixes

- Preserve quiet surfaces and selected list markers


### Chores

- Merge v2.0.1 back to release/v2.0.1

- Merge v2.0.1 back to development

- Merge v2.0.1 back to feature/main

- Prepare v2.1.0

- Merge v2.1.0 preparation

- Prepare development for v2.1.0

- Release v2.1.0


### Features

- Add neutral foundation and strict brand accent roles

- Merge neutral foundation for #49

- Use regular Lucide icons through the app icon map

- Merge Lucide icons for #50

- Unify buttons and accessible Material menus

- Verify control inventory and distinguish empty filter results

- Merge shared control design for #51

- Add account menu settings and persistent preferences

- Merge account settings redesign for #52

- Rebuild transcript with anchored history and clear answer states

- Merge transcript redesign for #53

- Rebuild composer with safe input and compact options

- Merge composer redesign for #54

- Replace graphview with a stable canvas (#55)

- Merge custom graph canvas (#55)

- Redesign list and schema forms (#56)

- Merge list and form redesign (#56)

- Explain the system and its decisions (#57)

- Merge architecture and source decisions (#57)


### Tests

- Review grouped graph and list screens (#55)

- Merge grouped screen evidence (#55)

- Verify the full redesign and review fixes (#58)

- Merge final visual verification (#58)


## v2.0.1 - 2026-11-11


### Bug Fixes

- Split-public-content-by-subject (#43)

- Keep-demo-layout-stable-and-soften-transitions (#44)

- Restore-chat-order-copy-and-local-timestamps (#45)

- Refine-chat-reading-and-composer-layout (#46)

- Preserve-isolated-memory-nodes-and-frame-graph (#47)

- Keep-composer-labels-readable-and-compact (#46)

- Remove-footer-credit-and-decorative-background (#48)


### Chores

- Merge v2.0.0 back to release/v2.0.0

- Merge v2.0.0 back to development

- Merge v2.0.0 back to feature/main

- Merge #43 split-public-content-by-subject

- Merge #44 keep-demo-layout-stable-and-soften-transitions

- Merge #45 restore-chat-order-copy-and-local-timestamps

- Merge #46 refine-chat-reading-and-composer-layout

- Merge #47 preserve-isolated-memory-nodes-and-frame-graph

- Merge #46 keep-composer-labels-readable-and-compact

- Merge #48 remove-footer-credit-and-decorative-background

- Prepare development for v2.0.1

- Prepare v2.0.1

- Release v2.0.1


## v2.0.0 - 2026-11-11


### Bug Fixes

- Loading-language (#38)

- Landing-role-language (#39)

- Landing-header-layout (#40)

- Landing-final-action (#41)

- Preserve-browser-path-on-startup (#42)


### Chores

- Merge v1.2.0 back to feature/main

- Add Flutter web project skeleton (#26)

- Merge #26 add Flutter web project skeleton

- Merge #27 design-system

- Merge #28 app-shell

- Merge #29 landing-page

- Merge #30 chat-screen

- Merge #32 memory-graph-and-cards

- Merge #33 persona-schema-forms

- Merge #34 usage-timing-stats-events

- Merge #38 loading-language

- Merge #35 messages-states-accessibility

- Merge #39 landing-role-language

- Merge #40 landing-header-layout

- Merge #41 landing-final-action

- Merge #36 prepare the production web build and deployment

- Merge #42 preserve-browser-path-on-startup

- Prepare v2.0.0 (#36)

- Merge #36 v2.0.0 preparation

- Prepare development for v2.0.0

- Finalize v2.0.0 changelog

- Release v2.0.0


### Documentation

- Update for #31


### Features

- Design-system (#27)

- App-shell (#28)

- Landing-page (#29)

- Chat-screen (#30)

- Add chat list and temporary chat banner (#31)

- Memory-graph-and-cards (#32)

- Persona-schema-forms (#33)

- Usage-timing-stats-events (#34)

- Messages-states-accessibility (#35)

- Prepare the production web build and deployment (#36)


## v1.2.0 - 2026-11-09


### Bug Fixes

- Compute X-Asodya-App-Proof header for unlimited proxy access

- Stop incognito draft leak and cross-conversation stream bleed

- Attach CSRF token to authenticated requests (403 on every chat)

- Correct token exchange gateway endpoint path to /apps/api/v1/exchange

- Attach CSRF token to authenticated requests (403 on every chat)

- Check the real session cookie instead of a stale localStorage flag

- Make the attachment-unsupported tooltip generic, not stale

- List actually-supported attachment types in the tooltip instead of a vague warning

- Drop the negative framing, just list supported attachment types

- Browser back button leaving the app instead of closing the graph screen

- Style every markdown element the bubble actually renders

- Conversation options menu invisible on touch devices

- Stop tracking a leftover agent worktree as an embedded repo


### Chores

- Scaffold Flutter multi-platform project

- Add encrypt and url_launcher packages for Asodya SSO

- Add file_picker and speech_to_text for chat attachments and voice input

- Update copy to reflect experimental MVP neural workspace across all languages

- Default endpoints to live Asodya Auth and API cloud services

- Replace Flutter default web branding with Cortex identity

- Prepare v1.2.0 (#25)

- Consolidate v1.2.0

- Prepare development for v1.2.0


### Features

- Implement adaptive monochrome chat UI locked to Tier 0

- Implement Asodya unified authentication via auth_apps SSO

- Add playful landing page with chromatic particle background

- Route through SessionGate between landing page and chat

- Stream chat completions and native execute through api_for_apps proxy

- Replace mocked delayed reply with real streaming and memory recall

- Wire memory recall toggle from the prompt dock into chat flow

- Add local-dev-only live log streaming panel

- Configure flutter_localizations with en/pt/th ARB files

- Add AppPreferencesService and AppPreferencesScope

- Localize UI strings and wire the theme/language switcher

- Model attachments, web search grounding and incognito capability flags

- Add attachment/voice services and route incognito + web search through ChatService

- Wire incognito chat, web search, attachments and voice recording into the UI

- Localize incognito, web search, attachment and voice strings

- Add resilient SSE reconnection with continue-generation retry

- Render fenced code blocks with a copy toolbar

- Add smart sticky auto-scroll with a scroll-to-bottom button

- Add per-chat draft persistence via DraftStore

- Implement monochrome neural workspace, clear all, and enforce mandatory auth sso

- Implement full 3-card architectural grid and hero layout on landing screen

- Improve language selector UI and display build timestamp version in footers

- Implement full 3-language translations (EN, PT, TH) across entire landing and chat UI

- Add standardized app_dev_run.sh and app_prod_deploy.sh with Cloudflare deployer

- Enrich SSO app context metadata and branding payload

- Wire up client-error telemetry, instrument auth exchange failures

- Implement issue #11's audio-message and attachment-rendering spec

- Implement all Option 2 UI/UX design refinements (#11)

- Feat: guest-mode removal, Memory Engine pill removal, conversation
persistence frontend wiring, and remove live-log frontend feature

Bundles the remaining live-edited work on this branch plus the
live-log frontend removal (issue #15, frontend half only, backend
route in cortex_api stays untouched for direct local use):

- Guest mode (continueAsGuest, guestModeStorageKey) fully removed.
- Memory Engine pill removed from the prompt dock.
- ChatService now fetches real conversation history from cortex_api's
  GET /conversations and GET /conversations/{id} instead of mock data.
- telemetry_panel.dart and cortex_logs_socket_adapter.dart deleted,
  along with their button in both chat screens and related settings/
  translations.

Verified: dart analyze clean (2 pre-existing harmless lint warnings
only), full test suite (35 tests) passes.

- Add cookie diagnostic report on successful auth exchange

- Conversation CRUD, real audio recording, and chat UX polish

- Draggable nodes, collapsible conversation clusters, reset-positions button

- Reconstruct historical attachments on conversation reload

- Port support tickets from certifications, add generic error CTA

- Add a copy button to every message bubble


### Refactoring

- Standardize proxy prefix to /apps/cortex/v1


### Tests

- Verify AppPreferencesController persists theme and locale

- Cover incognito memory-off enforcement and needs_web/attachments wiring


### merge

- Feature/4-auth-landing into feature/main

- Feature/3-cortex-api-integration into feature/main

- Fix/8-app-proof-header into feature/main

- Feature/5-i18n-theme-switcher into feature/main

- Feature/6-chat-features into feature/main

- Feature/7-resilience-features into feature/main


