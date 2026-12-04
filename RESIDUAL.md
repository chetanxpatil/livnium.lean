# Follow-up on the 28 remaining Livnium entries

All 28 entries now have a scoped Lean result. **18** concern program behavior or a mathematical model. **10** concern captured artifacts, including prediction traces, dependency files, published service descriptions and a missing guide. Several entries share the same theorem. A catalog link can establish that the archive advertises a service. Client delivery needs a separate record. This pass adds **41 public theorems**, bringing the project to **616 across 64 proof modules** at that point. The subsequent [702/1,500 classifier recovery](CLASSIFIER-702.md) adds nine theorems.

| Finding | Evidence |
|---|---|
| The combined classifier settings gained 675 correct test answers | MiniLM features, a 0.15 spawn threshold, a cap of 16 per label, and the changed reward/decay schedule together scored 4,587 of 9,824, up from 3,912 for the recovered baseline. MiniLM alone scored 3,245. [All nine runs](remaining/anchor-comparison.md) |
| A larger anchor bank lost accuracy at fixed threshold | At a fixed spawn threshold of 0.15, raising the cap doubled the bank from 24 to 48 anchors. The smaller bank got 3,546 of 9,824 test pairs right. The larger bank got 3,464. [All configurations and scores](remaining/anchor-comparison.md) |
| App persistence held, while timestamp-only pagination lost a result | The original CLI recovered the member profile and both saved posts after an Express process restart. When two posts shared a timestamp, a page size of one returned one of them and the next page was empty. [API and database replay](#prod-078-ure-api) |
| Reversing a vote left the score lower | Starting at 150, long-press down, tap down, tap down returned the control to neutral with a displayed count of 149. [Native callbacks and general Lean proof](#prod-082-social-media-prototype) |
| A shared Git revision did not make the archived working files identical to it | The three WikiExtractor checkouts have the same commit. In each checkout, 10 of 12 tracked files match the committed bytes and two differ. [Exact filenames and byte offsets](#family-arc-41) |
| Four starter-app targets built on the available host | The generated starter built for Android, the iOS simulator and macOS in debug mode. The web release succeeded with icon tree shaking disabled after the default build failed. [Builds, host limits and missing evidence](#prod-060-livgpt-cross-platform) |

The tests used isolated app copies, disposable local accounts and database fixtures, a reference implementation for the written rotation specification, and archived model weights for the classifier comparisons. File and source lists below identify the assumptions that affect each finding. [Anchor experiment](checks/replay_anchor_limits.py) · [Observer, rotation and provenance replay](checks/replay_residual_research.py) · [Documentation path check](checks/AuditDeveloperGuide.lean) · [IDE replay](checks/replay_residual_ide.py) · [Server and CLI replay](checks/replay_residual_apps.py) · [UI and mail replay](checks/replay_residual_ui.py) · [Publication replay](checks/replay_residual_public.py)


## Every entry

| Claim | Result |
|---|---|
| [Memory capacity and anchor growth](#chat-10) | The per-label limit holds. More anchors can lower accuracy |
| [Memory-aware feedback and anomaly-triggered healing](#prod-033-meta-memory-future) | Explicit local weight repair works. Opposite errors escape the adaptive trigger |
| [LivGPT Flutter development environment](#prod-054-livgpt-ide) | Current starter round trip holds. Legacy readback fails |
| [Natural-language requirements to app specification](#prod-058-livgpt-ai-parse) | Validation and one repair run. Semantic accuracy remains open |
| [Visual widget canvas and live preview](#prod-059-livgpt-drag-drop) | Pasted UI persistence and reload dispatch hold. Drag-and-drop is open |
| [Cross-platform builds and continuous integration](#prod-060-livgpt-cross-platform) | Four generated-app targets built. Default web release failed |
| [LivGPT plugin extension points](#prod-061-livgpt-plugins) | Project design extensions work. Invalid targets can enter the merged registry |
| [Collaborative project editing](#prod-062-livgpt-collab) | Local whole-document saves can lose an independent edit |
| [Starter template library](#prod-063-livgpt-templates) | One reusable starter is verified |
| [Build performance and analytics](#prod-064-livgpt-perf-analytics) | A displayed project metric counts navigation as a widget |
| [Developer documentation](#prod-065-livgpt-docs) | Local setup instructions exist. Named developer guide remains missing |
| [Livnium URE community mobile application](#prod-067-ure-app) | Dashboard navigation holds |
| [Authentication, account access and roles](#prod-068-ure-auth) | Invited registration, login and profile hold locally |
| [Cult Server API and persistent domain data](#prod-078-ure-api) | Persistence holds on restart. Timestamp-only pagination can skip a post |
| [Terminal client for community services](#prod-080-ure-cli) | Archived CLI and server interoperate locally |
| [Independent Livnium multimedia feed prototype](#prod-082-social-media-prototype) | Returning to neutral can reduce the displayed vote count |
| [Team webmail workspace](#prod-093-livnium-mail) | Reply composition and binary attachment encoding hold within tested scope |
| [Publication and application narrative](#family-arc-43) | Book mechanism checked against the archived visualization |
| [Original React homepage preview](#prod-084-website-preview) | Shared observer tests pass. The engine time steps differ |
| [One company with three delivery directions](#prod-086-livnium-company) | Three distinct directions resolve in the generated site |
| [Business systems and automation](#prod-087-services-business) | Service link, catalog entry and generated service-page text agree |
| [Custom product engineering](#prod-088-services-software) | Service link, catalog entry and generated service-page text agree |
| [Web and mobile applications](#prod-089-services-apps) | Service link, catalog entry and generated service-page text agree |
| [Applied AI and data](#prod-090-services-ai) | Service link, catalog entry and generated service-page text agree |
| [Cloud and API integration](#prod-091-services-cloud) | Service link, catalog entry and generated service-page text agree |
| [Modernization and ongoing support](#prod-092-services-modernization) | Service link, catalog entry and generated service-page text agree |
| [Project identity and staged execution](#chat-12) | Randomizing unique labels still gives exactly 24 reachable states under global rotations |
| [GitNexus and external dependencies](#family-arc-41) | The three Git pins agree. Their working files contain edits |

## Memory and proposed experiments

<a id="chat-10"></a>

### Memory capacity and anchor growth · CHAT-10

**The per-label limit holds. More anchors can lower accuracy.** With 6,000 training pairs, the eight-anchor cap was reached for each of the three labels at thresholds 0.30, 0.15 and 0.10. At fixed threshold 0.15, changing only the cap from 8 to 16 doubled the final anchor count from 24 to 48. Correct predictions fell from 534 to 520 on 1,500 development pairs and from 3,546 to 3,464 on all 9,824 valid test pairs. At the original cap and threshold 0.30, changing just the reward/decay schedule improved the final test score from 3,912 to 4,040. MiniLM features alone scored 3,245 on the test set. Combining MiniLM, the 0.15 threshold, the larger cap and the modified schedule scored 4,587/9,824 and 718/1,500 on development. The joint result gained 675 correct test predictions over baseline. The source’s conditional spawn rule and the March transcript are checked separately from these new scores.

**Evidence still missing.** A general capacity claim needs repeated training seeds and independent tasks with a defined success criterion. A contemporaneous prediction export would independently authenticate the original row-level decisions. The recovered March program now reproduces all recorded pass totals and confusion matrices, and its replay supplies the per-row comparison. [702 versus 608](CLASSIFIER-702.md)

test/livnium/basins.py:47–55,100–116 and test/experiment_snli.py:345–478,572–614. The CHAT-10 transcript records 702/1,500 for its historical third karmic pass. The current-source baseline gives 608/1,500 under the recorded sample sizes and schedule. The archived runner was used with empty stores, labels withheld from features, train seed 42 and evaluation seed 99. Final prediction streams for nine configurations were recounted row by row by the Lean kernel. Atlas entry (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/chat-10-memory-capacity-and-anchor-growth.md`)

Lean — [per_label_cap](Livnium/ResidualResearch.lean#L11) · [lowering_threshold_saturated](Livnium/ResidualResearch.lean#L20) · [same_threshold_capacity_comparison](Livnium/ResidualResearch.lean#L25) · [dev_recount](Livnium/ResidualAnchorScores.lean#L41) · [test_recount](Livnium/ResidualAnchorScores.lean#L82) · [capacity_changed_predictions](Livnium/ResidualAnchorScores.lean#L99)

<a id="prod-033-meta-memory-future"></a>

### Memory-aware feedback and anomaly-triggered healing · PROD-033-meta-memory-future

**Explicit local weight repair works. Opposite errors escape the adaptive trigger.** On the three-by-three-by-three lattice, the face centers (−1,0,0) and (1,0,0) each had expected symbolic weight 9. Replacing the two weights with 10 and 8 kept the total at 486 and the class counts unchanged. The anomaly detector found both cells, the aggregate drift was zero, and adaptive_calibration left them at (10,8). Calling auto_repair directly restored (9,9) with two recorded repairs. Lean proves opposite integer errors always cancel in a sum.

**Evidence still missing.** The proposed memory-fragmentation metric, autonomous trigger, memory-content consolidation transition and recovery target are still unspecified. End-to-end evidence would have to follow a damaged memory state through automatic detection and recovery without an explicit repair call.

Recovered python-lab/core/meta/meta_observer.py, anomaly_detector.py and calibration_engine.py in Livnium-Project/recovered/quantum. checks/replay_residual_research.py used the original observation and repair classes with a captured clean baseline. Atlas entry (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/prod-033-meta-memory-future-memory-aware-feedback-and-anomaly-triggered-healing.md`)

Lean — [balanced_weight_errors](Livnium/ResidualResearch.lean#L30) · [two_local_repairs](Livnium/ResidualResearch.lean#L35)

## Applications and products

<a id="prod-054-livgpt-ide"></a>

### LivGPT Flutter development environment · PROD-054-livgpt-ide

**Current starter round trip holds. Legacy readback fails.** The current document reader recovered the generated starter object. The archived legacy test writes {"foo":"bar"} and reads back the empty string. Its writer emits “Map<String, dynamic>” while the reader splits on “Map<String,dynamic>”. A separate readiness check returned true with an empty flutrix.dart, the comment “// json_dynamic_widget” as main.dart and only a comment naming the dependency in pubspec.yaml.

**Evidence still missing.** A full IDE-driven create, device launch and rendered hot-reload trace on each supported device. Readiness only checks file presence and two literal markers.

livgpt/lib/flutrix/flutter_handle/{flutrix_file.dart:15–34,75–88,flutrix_project.dart:36–49,72–85}. The archived Flutter test suite ran locally from a source copy, 46 passed and 2 failed. The second failing test tried to decode the multi-screen Dart source as bare JSON. The new round-trip and readiness fixtures ran against the archived classes. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-054-livgpt-ide-livgpt-flutter-development-environment.md`)

Lean — [legacy_write_read_mismatch](Livnium/ResidualIde.lean#L16) · [comment_only_runtime_ready](Livnium/ResidualIde.lean#L25)

<a id="prod-058-livgpt-ai-parse"></a>

### Natural-language requirements to app specification · PROD-058-livgpt-ai-parse

**Validation and one repair run. Semantic accuracy remains open.** The actual requirements pipeline accepted a valid canned reply in one call, accepted an invalid-then-valid pair in two, and rejected “no JSON” followed by “{}” after two. The request “Build a timer” reached all first prompts. A finite source-derived proof covers the retry bound for every valid/invalid response pair. The validator also accepted a spec missing app.primaryGoal and constraints even though the prompt schema lists both.

**Evidence still missing.** Actual model responses paired with independent reference requirements, scored for meaning and coverage, plus the planned comparison between candidate models.

livgpt/lib/agents/{ui_generation_pipeline.dart:31–36,146–176,prompts.dart:6–33}, lib/spec/spec_registry.dart:139–316 and test/spec_prompt_test.dart. Native harness used the real registry and deterministic reply provider. The app includes an in-code schema and provider adapter. The roadmap’s docs/livgpt_schema.json is absent in this snapshot. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-058-livgpt-ai-parse-natural-language-requirements-to-app-specification.md`)

Lean — [exactly_one_repair](Livnium/ResidualIde.lean#L33)

<a id="prod-059-livgpt-drag-drop"></a>

### Visual widget canvas and live preview · PROD-059-livgpt-drag-drop

**Pasted UI persistence and reload dispatch hold. Drag-and-drop is open.** A Flutter widget test sent a one-screen scaffold containing Text("Hi") through the real Chats send button. The saved document matched its input in both stopped and running sessions. The recording manager saw zero and one reload requests respectively. This fixture initialized the animation manager and observed dispatch rather than a device frame. A cold fast-paste replay saved the document and also raised LateInitializationError in hide() because the opacity controller had not yet been initialized.

**Evidence still missing.** An actual drag from a widget palette to a canvas, the resulting widget-tree delta, and a rendered before/after comparison on a running preview.

livgpt/lib/project/chats/chats.dart:105–125,209–235,249–277 and lib/project/chats/prompt.dart. Scanned 52 LivGPT and flutter_manager library Dart files for standard Draggable, DragTarget and LongPressDraggable constructors, with no matches. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-059-livgpt-drag-drop-visual-widget-canvas-and-live-preview.md`)

Lean — [preview_dispatch](Livnium/ResidualIde.lean#L43)

<a id="prod-060-livgpt-cross-platform"></a>

### Cross-platform builds and continuous integration · PROD-060-livgpt-cross-platform

**Four generated-app targets built. Default web release failed.** The six UI targets map to distinct CLI names. Using the archived runtime writer in a fresh six-target Flutter scaffold, Android debug APK, iOS simulator debug and macOS debug built. Default web release failed at json_theme 11.0.0 theme_decoder.functions.dart:1145:16 because its IconData is nonconstant. The same source built with --no-tree-shake-icons. The LivGPT IDE itself also produced a separate web release bundle.

**Evidence still missing.** Linux and Windows builds on eligible hosts, release-mode builds for mobile/desktop, device smoke tests and a six-platform CI log. No .github/workflows directory appeared in the LivGPT snapshot.

livgpt/lib/projects/components/add_project.dart:9–18,54–56,633–645; lib/flutrix/setup/project_setup.dart:51–92; package/flutter_manager/lib/src/flutter_create_base.dart:117–133. Build inputs used Flutter 3.44.0 and the cached json_dynamic_widget 12.0.0+9; the native build artifacts were inspected on this Mac. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-060-livgpt-cross-platform-cross-platform-builds-and-continuous-integration.md`)

Lean — [platform_names_distinct](Livnium/ResidualIde.lean#L53)

<a id="prod-061-livgpt-plugins"></a>

### LivGPT plugin extension points · PROD-061-livgpt-plugins

**Project design extensions work. Invalid targets can enter the merged registry.** The real loader inherited six base recipes, replaced text.body, and added fixture.card for seven merged recipes. The cached base stayed at six. A recipe fixture.bad with appliesTo="absent_widget" was loaded successfully. Explicit validateIndexes() then reported the unknown component. Thus successful loading alone does not certify that every recipe targets an available component.

**Evidence still missing.** A versioned third-party executable plugin API, a sample plugin and a host invocation trace. Recipe overlays test the declarative extension mechanism.

livgpt/lib/spec/registry_loader.dart:19–43,66–77; lib/spec/spec_registry.dart:79–108. Flutter fixture used the original rootBundle indexes and the project-local .livgpt/design.extensions.json hook. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-061-livgpt-plugins-livgpt-plugin-extension-points.md`)

Lean — [recipe_precedence](Livnium/ResidualIde.lean#L59)

<a id="prod-062-livgpt-collab"></a>

### Collaborative project editing · PROD-062-livgpt-collab

**Local whole-document saves can lose an independent edit.** Two instances of ProjectArtifacts read {"title":"old","count":0}. A saved {"title":"new","count":0}. B then saved {"title":"old","count":1} from the original snapshot. The final read returned {"title":"old","count":1}. This is a counterexample to preservation of both changes by the local writer. The WebSocket collaboration roadmap has no demonstrated implementation in this test.

**Evidence still missing.** A two-client synchronization implementation and an event log for concurrent edits, ordering/conflicts, reconnect, and convergence.

livgpt/lib/spec/project_artifacts.dart:21–28,44–62, with two native store instances and one temporary project. No WebSocket token appeared in the 52 inspected library source files. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-062-livgpt-collab-collaborative-project-editing.md`)

Lean — [stale_edit_witness](Livnium/ResidualIde.lean#L66)

<a id="prod-063-livgpt-templates"></a>

### Starter template library · PROD-063-livgpt-templates

**One reusable starter is verified.** Names Todo, Blog and Dashboard each yielded the same complete starter after substituting the display-name text. Each had one screen home, label Home, stack navigation, and body text “Waiting for a spec…”. Lean verifies that changing the name leaves the navigation projection equal. Choosing those names in this generator supplies no distinct template behavior.

**Evidence still missing.** A selectable template library, distinct runnable todo/blog/dashboard projects and a selection-to-generation replay.

livgpt/lib/flutrix/flutter_handle/flutrix_document_source.dart:113–173 and flutrix_project.dart:220. Native test compared the three generated JSON documents. The planned templates/ directory is absent in the LivGPT snapshot. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-063-livgpt-templates-starter-template-library.md`)

Lean — [starter_same_navigation](Livnium/ResidualIde.lean#L73)

<a id="prod-064-livgpt-perf-analytics"></a>

### Build performance and analytics · PROD-064-livgpt-perf-analytics

**A displayed project metric counts navigation as a widget.** On a one-screen document with exactly two widget nodes, scaffold and text, the original count helper returns 2 for the root widget tree and 3 for the whole document. navigation.type="stack" contributes the third. Lean checks this exact tally. This tests a project-summary counter adjacent to the proposed dashboard.

**Evidence still missing.** A benchmark with pinned workloads, warm/cold cache policy, baseline and revised timing and peak memory, plus an implemented dashboard that consumes the recorded data. One successful timed build alone cannot establish an improvement.

livgpt/lib/project/chats/chats.dart:272–312. Executed the extracted unmodified _countWidgets helper on the document returned by the archived legacyDocument routine. The app calls it on the entire document. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-064-livgpt-perf-analytics-build-performance-and-analytics.md`)

Lean — [navigation_counted_as_widget](Livnium/ResidualIde.lean#L80)

<a id="prod-065-livgpt-docs"></a>

### Developer documentation · PROD-065-livgpt-docs

**Local setup instructions exist. Named developer guide remains missing.** The local README contains prerequisites and setup steps. docs/ contains AI_AGENT_APP_SIGHT_PLAN.md and WHERE_TO_SEE_CHANGES.md. The task’s specified docs/DEVELOPER_GUIDE.md does not exist in this working tree, and a local all-refs path-history scan found no entry with that name. This is a documentary check.

**Evidence still missing.** The promised guide or a documented replacement covering project structure, setup and contributions, API reference coverage, and a publication record. The missing path alone cannot rule out publication elsewhere.

livgpt/README.md (Development Setup), tasks.md (task 10) and docs/; inspected disk and locally available Git history. The Lean IO check read tasks.md, README.md and the actual directory contents, then tested the required path on disk. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-065-livgpt-docs-developer-documentation.md`)

Lean — [promised_guide_absent](Livnium/ResidualDocumentation.lean#L12)

<a id="prod-067-ure-app"></a>

### Livnium URE community mobile application · PROD-067-ure-app

**Dashboard navigation holds.** From any of the four selectable panes, More opens a sheet and keeps the current selection. Home, Events and Social select their corresponding pages. Tapping Cells selects stack index 3, whose widget class is NGO. The stand-alone cells route builds CellsListPage. The native handler passed all 20 starting-pane/button combinations.

**Evidence still missing.** A recorded Flutter device or widget integration run covering the router, rendering, data loading and return navigation together.

cult/livngo-ui-main/lib/features/dashboard/presentation/pages/dashboard_page.dart:34–44,135–145,235–272 and lib/app/router/app_router.dart:130–143. checks/replay_residual_ui.py exercised the original callback body with synchronous notifier, menu and haptic stubs and checked the stack/label declarations. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-067-ure-app-livnium-ure-community-mobile-application.md`)

Lean — [dashboard_more_keeps_pane](Livnium/ResidualApps.lean#L21) · [dashboard_cells_destination](Livnium/ResidualApps.lean#L23)

<a id="prod-068-ure-auth"></a>

### Authentication, account access and roles · PROD-068-ure-auth

**Invited registration, login and profile hold locally.** Using a valid fixture invitation, the archived CLI and Express app registered a member named Ana Example in core, logged the same user in and returned that member profile again after a process restart. The original Dart session object keeps the existing user when copyWith receives null. A newly constructed empty session is logged out. Lean checks the name fallback and copy semantics.

**Evidence still missing.** Mobile registration UI, role administration across devices, expiry/revocation and production identity-provider integration require separate runs.

cult/cult_server/routes/auth.js:30–88, db/repositories/users.js:26–53; cult/livngo-ui-main/lib/core/auth/session_state.dart:22–43. checks/replay_residual_apps.py used a fresh database, synthetic issuer/member, and loopback HTTP. checks/replay_residual_ui.py instantiated the original session and user classes. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-068-ure-auth-authentication-account-access-and-roles.md`)

Lean — [account_names_and_fallback](Livnium/ResidualApps.lean#L31) · [session_copy_semantics](Livnium/ResidualApps.lean#L39)

<a id="prod-078-ure-api"></a>

### Cult Server API and persistent domain data · PROD-078-ure-api

**Persistence holds on restart. Timestamp-only pagination can skip a post.** The original Express process created two posts and exited. A fresh process using the same SQLite file returned both texts (alpha and beta), the same author and the same member profile. For the pagination fixture, both posts had created_at equal to 2030-01-01 00:00:00. A limit of two retrieved both, a limit of one retrieved one, and the next page with that timestamp as its cursor was empty. The outcome is independent of which tied post comes first.

**Evidence still missing.** The local restart covers one file and a clean process exit. Production durability under faults or concurrent load, live socket delivery and Firebase notifications require separate observations.

cult/cult_server/src/app.js, routes/posts.js:7–25, db/repositories/posts.js:5–40 and db/database.js. checks/replay_residual_apps.py fixed the two fixture timestamps through SQLite after normal API insertion, then queried the unmodified HTTP route and restarted the server. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-078-ure-api-cult-server-api-and-persistent-domain-data.md`)

Lean — [cursor_excludes_tied_pair](Livnium/ResidualApps.lean#L59) · [equal_timestamp_page_misses_row](Livnium/ResidualApps.lean#L62)

<a id="prod-080-ure-cli"></a>

### Terminal client for community services · PROD-080-ure-cli

**Archived CLI and server interoperate locally.** The Dart CLI reached health, registered and logged in the invited member, read the profile, listed events, chat groups and NOVA threads, and created and listed posts. The health URL matched in all four combinations of an optional trailing slash on the base and leading slash on the path. Lean checked the exact URL strings.

**Evidence still missing.** A two-client socket chat and an actual NOVA worker reply are separate from listing groups and threads. Neither was observed in this run.

cult/cult_cli/bin/cult.dart:70–75,209–290,320–376,419–424. checks/replay_residual_apps.py ran the actual CLI against the unmodified Express app on loopback with a fresh scratch client configuration. checks/replay_residual_ui.py executed the original URI helper. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-080-ure-cli-terminal-client-for-community-services.md`)

Lean — [cli_health_paths](Livnium/ResidualApps.lean#L49)

<a id="prod-082-social-media-prototype"></a>

### Independent Livnium multimedia feed prototype · PROD-082-social-media-prototype

**Returning to neutral can reduce the displayed vote count.** The first sample post starts at 150. Long-press down puts it at 149 (cringe), tap down gives 148 (ordinary down), and tap down again returns to neutral at 149. Lean proves the loss of exactly one from any starting score under that sequence. The four upload tabs have empty submit callbacks in this snapshot.

**Evidence still missing.** A Flutter-rendered gesture-to-display trace and a working upload pipeline with durable media storage and retrieval.

flutter/livnium/lib/dashboard_page/components/post.dart:47,212–222,266–301,519–521 and lib/upload_page/upload_page.dart. checks/replay_residual_ui.py ran the original Dart handlers with synchronous setState and checked all four empty handler bodies. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-082-social-media-prototype-independent-livnium-multimedia-feed-prototype.md`)

Lean — [neutral_vote_count_drift](Livnium/ResidualApps.lean#L86) · [first_sample_post_vote_trace](Livnium/ResidualApps.lean#L90)

<a id="prod-093-livnium-mail"></a>

### Team webmail workspace · PROD-093-livnium-mail

**Reply composition and binary attachment encoding hold within tested scope.** Replies quote each source line and preserve an existing case-insensitive Re: prefix. Synthetic messages differing only in thread IDs thread-A and thread-B produced byte-identical plain reply MIME with no In-Reply-To or References header. The send body in this snapshot contains only raw MIME. A binary attachment containing all 256 byte values survived MIME assembly and independent Base64 decoding byte for byte.

**Evidence still missing.** Provider-side threading, actual delivery, account-approved mailbox synchronization and server-backed draft save/reload require an authorized integration test. Gmail may independently group messages using other signals.

lets_clean_it/livnium/apps/mail/app.js:780–859,884–889,903–914. checks/residual_apps_mail.cjs ran the archived reply and MIME helpers in JavaScript with an in-memory compose sink. Synthetic messages used the same sender, date, subject and body. No mail was sent. Atlas entry (`LIVNIUM_IDEA_ATLAS/07_SHIP_PRODUCTS_AND_BUSINESSES/IDEAS/prod-093-livnium-mail-team-webmail-workspace.md`)

Lean — [same_content_reply_omits_thread_id](Livnium/ResidualApps.lean#L106) · [reply_quote_fixture](Livnium/ResidualApps.lean#L109)

## Publication and service claims

<a id="family-arc-43"></a>

### Publication and application narrative · FAMILY-ARC-43

**Book mechanism checked against the archived visualization.** All 300 saved examples have seven states for six updates. The nearest anchor by final cosine matches the displayed prediction in 300/300. The initial nearest anchor gives exactly the same 300 predictions. Both readouts score 208/300 against the recorded labels. For row 0 the final entailment, contradiction and neutral cosines have numerators (−36,020,264, 14,383,417, 31,487,250) over 67,108,864. Its displayed prediction is neutral and the gold label is entailment. The six updates changed zero endpoint class decisions on these examples.

**Evidence still missing.** The book also describes a learned SNLIHead. Relating that classifier to this visualizer needs checkpoint identity and paired head outputs on the same examples. Establishing application acceptance or a readiness level requires an independent assessment and its test protocol. These traces are archived observations.

DOWNLOADS SAVE/livnium-main/book/page_1_what_is_livnium.md, lines 10–20 and 94–110. The visualizer uses its own nearest-anchor rule at extract_viz_data.py, lines 281–300. Re-extracted all initial and final cosine triples, predicted classes and gold labels from demo/viz_data.json. Lean compares exact scaled integers for each row. The two named iDEX proposal documents are present in livnium-SAVES. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/family-arc-43-publication-and-application-narrative.md`)

Lean — [archived_anchor_readout](Livnium/ResidualPublic.lean#L373) · [first_trace_labels](Livnium/ResidualPublic.lean#L379)

<a id="prod-084-website-preview"></a>

### Original React homepage preview · PROD-084-website-preview

**Shared observer tests pass. The engine time steps differ.** The same four geometry tests passed in each original observer module, covering selection, restoration, formation and quarter-turns. The engines differ on an accepted, unpaused frame after 100 milliseconds. The React version adds 40 ms to its phase and the static version adds 100 ms. For nonnegative whole-millisecond gaps, the two source clamp expressions agree exactly through 40 ms.

**Evidence still missing.** Pixel parity and end-to-end timing require matched browser, GPU, viewport, event timing, camera settings and rendered frames. The native comparison covers the observer module and the two accepted-frame arithmetic expressions.

livnium-homepage-preview/app/core-engine.ts, lines 272–276 and livnium-static/src/core-engine.ts, lines 284–292. Ran livnium-static/tests/core-observer.test.mjs against each tree’s original core-observer.ts and Three.js dependencies. Executed each source time-step expression in Node and checked both caps in Lean. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-084-website-preview-original-react-homepage-preview.md`)

Lean — [frame_step_agreement](Livnium/ResidualPublic.lean#L361) · [frame_step_witness](Livnium/ResidualPublic.lean#L366)

<a id="prod-086-livnium-company"></a>

### One company with three delivery directions · PROD-086-livnium-company

**Three distinct directions resolve in the generated site.** The company page generates exactly three direction links. Client services goes to /services, Our products to /products, and Livnium Labs to /labs. All three destination pages were generated in the same isolated build. All three routes are distinct.

**Evidence still missing.** Measuring actual client workflow improvements needs a particular engagement, matched before-and-after observations and client acceptance. The link structure establishes the public description within the generated archive copy.

livnium-static/templates/pages/company.html, .company-directions; scripts/render.ts. Also inspected CLIENT-ASSETS.md, which attributes five displayed client logos to the archive owner and explicitly scopes what they represent. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-086-livnium-company-one-company-with-three-delivery-directions.md`)

Lean — [company_directions](Livnium/ResidualPublic.lean#L356)

<a id="prod-087-services-business"></a>

### Business systems and automation · PROD-087-services-business

**Service link, catalog entry and generated service-page text agree.** The generated homepage link /services#business-systems identifies exactly one article in the services page. Its machine-readable OfferCatalog entry points to the same fragment. The article lists six capabilities including “Data movement and reconciliation” and labels its scenario “EXAMPLE SCOPE”.

**Evidence still missing.** Evidence for service execution would require a named approval or reconciliation workflow, a defined error or turnaround metric, baseline and post-change measurements, and acceptance.

livnium-static/templates/pages/index.html and services.html; scripts/seo.ts and scripts/render.ts. Rebuilt the actual generator in a temporary directory and extracted links, body sections, capability text and JSON-LD. Lean checks all six distinct destinations and their service claims. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-087-services-business-business-systems-and-automation.md`)

Lean — [six_offer_links](Livnium/ResidualPublic.lean#L337) · [six_example_scopes](Livnium/ResidualPublic.lean#L341) · [six_recorded_capabilities](Livnium/ResidualPublic.lean#L348)

<a id="prod-088-services-software"></a>

### Custom product engineering · PROD-088-services-software

**Service link, catalog entry and generated service-page text agree.** The generated homepage link /services#product-engineering identifies exactly one article in the services page. Its machine-readable OfferCatalog entry points to the same fragment. The article lists six capabilities including “Launch and product improvement” and labels its scenario “EXAMPLE SCOPE”.

**Evidence still missing.** Evidence for service execution would require a scoped delivery, release artifact, acceptance-test record and post-launch evidence from that engagement.

livnium-static/templates/pages/index.html and services.html; scripts/seo.ts and scripts/render.ts. Rebuilt the actual generator in a temporary directory and extracted links, body sections, capability text and JSON-LD. Lean checks all six distinct destinations and their service claims. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-088-services-software-custom-product-engineering.md`)

Lean — [six_offer_links](Livnium/ResidualPublic.lean#L337) · [six_example_scopes](Livnium/ResidualPublic.lean#L341) · [six_recorded_capabilities](Livnium/ResidualPublic.lean#L348)

<a id="prod-089-services-apps"></a>

### Web and mobile applications · PROD-089-services-apps

**Service link, catalog entry and generated service-page text agree.** The generated homepage link /services#applications identifies exactly one article in the services page. Its machine-readable OfferCatalog entry points to the same fragment. The article lists six capabilities including “Offline and local-first workflows” and labels its scenario “EXAMPLE SCOPE”.

**Evidence still missing.** Evidence for service execution would require an identified mobile build, offline edits and reconnect traces under specified conditions, release evidence and client acceptance.

livnium-static/templates/pages/index.html and services.html; scripts/seo.ts and scripts/render.ts. Rebuilt the actual generator in a temporary directory and extracted links, body sections, capability text and JSON-LD. Lean checks all six distinct destinations and their service claims. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-089-services-apps-web-and-mobile-applications.md`)

Lean — [six_offer_links](Livnium/ResidualPublic.lean#L337) · [six_example_scopes](Livnium/ResidualPublic.lean#L341) · [six_recorded_capabilities](Livnium/ResidualPublic.lean#L348)

<a id="prod-090-services-ai"></a>

### Applied AI and data · PROD-090-services-ai

**Service link, catalog entry and generated service-page text agree.** The generated homepage link /services#intelligence identifies exactly one article in the services page. Its machine-readable OfferCatalog entry points to the same fragment. The article lists six capabilities including “Evaluation, controls, and monitoring” and labels its scenario “EXAMPLE SCOPE”.

**Evidence still missing.** Evidence for service execution would require a named deployment or engagement, task, held-out evaluation, baseline and operating measurements for the advertised AI service.

livnium-static/templates/pages/index.html and services.html; scripts/seo.ts and scripts/render.ts. Rebuilt the actual generator in a temporary directory and extracted links, body sections, capability text and JSON-LD. Lean checks all six distinct destinations and their service claims. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-090-services-ai-applied-ai-and-data.md`)

Lean — [six_offer_links](Livnium/ResidualPublic.lean#L337) · [six_example_scopes](Livnium/ResidualPublic.lean#L341) · [six_recorded_capabilities](Livnium/ResidualPublic.lean#L348)

<a id="prod-091-services-cloud"></a>

### Cloud and API integration · PROD-091-services-cloud

**Service link, catalog entry and generated service-page text agree.** The generated homepage link /services#infrastructure identifies exactly one article in the services page. Its machine-readable OfferCatalog entry points to the same fragment. The article lists six capabilities including “Security and observability” and labels its scenario “EXAMPLE SCOPE”.

**Evidence still missing.** Evidence for service execution would require a specific deployed integration, its workload and reliability targets, observed service logs and client acceptance.

livnium-static/templates/pages/index.html and services.html; scripts/seo.ts and scripts/render.ts. Rebuilt the actual generator in a temporary directory and extracted links, body sections, capability text and JSON-LD. Lean checks all six distinct destinations and their service claims. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-091-services-cloud-cloud-and-api-integration.md`)

Lean — [six_offer_links](Livnium/ResidualPublic.lean#L337) · [six_example_scopes](Livnium/ResidualPublic.lean#L341) · [six_recorded_capabilities](Livnium/ResidualPublic.lean#L348)

<a id="prod-092-services-modernization"></a>

### Modernization and ongoing support · PROD-092-services-modernization

**Service link, catalog entry and generated service-page text agree.** The generated homepage link /services#continuity identifies exactly one article in the services page. Its machine-readable OfferCatalog entry points to the same fragment. The article lists six capabilities including “Maintenance and release support” and labels its scenario “EXAMPLE SCOPE”.

**Evidence still missing.** Evidence for service execution would require a specific legacy release and its successor, comparable baseline and post-change timings or incident records, plus a handover or support record.

livnium-static/templates/pages/index.html and services.html; scripts/seo.ts and scripts/render.ts. Rebuilt the actual generator in a temporary directory and extracted links, body sections, capability text and JSON-LD. Lean checks all six distinct destinations and their service claims. Atlas entry (`LIVNIUM_IDEA_ATLAS/08_COMMUNICATE_RESEARCH_AND_DESIGN/IDEAS/prod-092-services-modernization-modernization-and-ongoing-support.md`)

Lean — [six_offer_links](Livnium/ResidualPublic.lean#L337) · [six_example_scopes](Livnium/ResidualPublic.lean#L341) · [six_recorded_capabilities](Livnium/ResidualPublic.lean#L348)

## Project history and provenance

<a id="chat-12"></a>

### Project identity and staged execution · CHAT-12

**Randomizing unique labels still gives exactly 24 reachable states under global rotations.** All 24 proper rotations give distinct images of the three positive unit axes. Lean proves that any labeling injective on their six possible destinations distinguishes all 24 rotations. The rotation closure confines any finite walk to these 24 states. For N=3 and N=5, both the identity start and a seed-42 shuffled start visited exactly 24 byte-distinct states during 10,000 steps each. Every applied operation passed a bytewise inverse check. The coordinate weight totals were 486 and 1,350. Randomization changes the initial labeling while preserving its orbit size.

**Evidence still missing.** Attributing the Phase 1 deliverables to a shipped historical AxionGrid release requires an identifiable source revision, its own test logs and the visualization. The naming and staging decision itself is documentary.

CHAT-12 transcript at lines 43–115 and 143–165 fixes unique tokens, global proper rotations and little-endian uint32 serialization. The native walks in checks/replay_residual_research.py are a new reference implementation of that written specification. The Lean proof uses the already verified generated rotation group. Atlas entry (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/chat-12-project-identity-and-staged-execution.md`)

Lean — [all_labelings_have_24_views](Livnium/ResidualResearch.lean#L50) · [walk_yields_listed_view](Livnium/ResidualResearch.lean#L77) · [generated_iff](Livnium/CubeMoves.lean#L74)

<a id="family-arc-41"></a>

### GitNexus and external dependencies · FAMILY-ARC-41

**The three Git pins agree. Their working files contain edits.** The three WikiExtractor repositories point to attardi/wikiextractor commit 8f1b434a80608e1e313d38d263ed7c79c9ee75a9. Lean compared all 12 tracked working files in each copy with the committed blobs. Ten per copy matched. In WikiExtractor.py the first changed byte is at zero-based offset 5,767, 0x72 → 0x23 (22,719 → 22,824 bytes). In extract.py it is at offset 12,804, 0x27 → 0x28 (64,233 → 64,431 bytes). The same two files differ in each checkout. Two sampled CocoaPods lock/manifest pairs matched exactly. The GitNexus package names Abhigyan Patwari, version 1.3.11 and the GitNexus upstream URL. The saved MiniLM checkpoint was also fingerprinted.

**Evidence still missing.** The pinned commits establish the local baseline. Attribution of the working edits requires their own commit history or author records. An independently published digest for the precise model revision is required to establish byte identity with upstream model weights.

test/.codex_memory_staging/PROJECT_REGISTRY.md:53–55,72–74 and the three named wiki_extractor_src repositories. Local Git supplied each committed blob. checks/CompareTracked.lean read both full byte sequences independently. checks/replay_residual_research.py also read the GitNexus manifest, two iOS dependency locks and MiniLM checkpoint. Atlas entry (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/family-arc-41-gitnexus-and-external-dependencies.md`)

Lean — [tracked_file_witnesses](Livnium/ResidualResearch.lean#L85)
