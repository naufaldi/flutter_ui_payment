# PRD: Design system — foundations, components, patterns

Date: 31 October 2026 (revision 3, owner decision "full Stripe parity")
Status: **Approved foundation requirements with implementation and decision history retained.** The register in §8 includes later amendments and supersession. D98 is an approved customization direction; its family review and host adoption are implemented (Button D100, radius roles D101, fields D102, toast theme scope D103, two host checkout compositions in the example app), with combined tests, Android light/dark captures and independent review passed locally on 3 November 2026 (not published or deployed); older **New**, Have and rollout labels are historical planning evidence, not a live API inventory.
Builds on: `PRD.md` §2, §4, §7, §10, §11 and §16a; `docs/decisions.md`; `docs/foundation-plan.md`; the docs catalog in PR #1; the charts and KYC capture work in PR #4; Stripe's component pages (`https://docs.stripe.com/stripe-apps/components/<slug>.md?app-sdk-version=9`, read 31 Oct 2026).
Tracked by: issue #2.

## How to read

Start with the [daily guide](design-system.md) and [documentation map](README.md). This PRD defines normative specs; §8 records approved decisions, applying the latest relevant amendments and supersession. Exported source, generated API data and component docs describe what ships, without replacing approved requirements. Read the relevant topic spec rather than the whole register.

§0 is historical baseline evidence; §11 is the historical rollout; §13 retains resolved owner questions and earlier open-question context; §14 is the historical issue checklist and implementation notes. Their original headings and anchors remain. Read their claims in context, not as today's backlog.

**Overridden by the parity decision** (each is marked "Superseded" where it appears):

| Revision-2 item | Replaced by |
| --- | --- |
| 21 "Refuse" rows; the "Not in the kit" list; the admission clause "'Stripe has it' is not evidence" (for Stripe entries only) | §5: every Stripe entry is Have, Adopt, Extract, In progress or Build. Admission clause (c) (D28) |
| D4 (no DateField, no Select) and Q1 | `PaymentDateField`, `PaymentSelect`; `IdentityFieldSpec` gains field kinds (D36) |
| D5 (PropertyList documented only) | `PaymentPropertyList` (§6.12) |
| D6 (no ButtonGroup) | `PaymentButtonGroup` (§6.12) |
| D7 (no TaskList) | `PaymentTaskList` (§6.12) |
| D8 (no Chip) | `PaymentChip`, `PaymentChipList` (§6.11) |
| D9 (no Img); its `errorBuilder` fix stays | `PaymentImage` (D42) |
| D13 (no FormFieldGroup, TextArea, DateRangePicker) | §6.11 |
| D16 (no `PaymentText`) | `PaymentInline` (D33) |
| D17 (one height) and Q7 | `PaymentSize` on `PaymentButton`, with the D29 hit-area rule |
| D19, in part (no `value` slot, no image leading, no density enum) and Q8 | `PaymentListItem` gains `value`, `image` and `size` (D41). Separate classes per semantics stay |
| D21, in part (no dismiss) | `PaymentBanner.onDismiss` (D38) |
| D26 (no spacing API) | `PaymentSpace` enum (D33) |
| §6.5 "no tristate" checkbox | `indeterminate` (§6.5) |
| §13 non-goals: matching Stripe's list, app shells, page templates, tables, a `Box` layout DSL | §13 (rewritten) |

## Ringkasan

Pemilik proyek melihat sidebar komponen Stripe dan memutuskan **paritas penuh dengan katalog Stripe Apps**. Ke-48 komponen Stripe wajib ada di kit sebagai komponen Tier 1, atau sebagai view/halaman bila sifatnya memang halaman. Setiap komponen memenuhi standar Button (B1–B13) dan punya halaman dokumentasi sendiri. Keputusan ini membatalkan 21 penolakan di revisi 2, beserta D4–D9, D13, D16, D17 dan D26, sebagian D19 dan D21, Q1, Q7 dan Q8, serta klausul "Stripe punya bukan bukti" (lihat tabel di atas). Pembatalan itu hanya berlaku untuk komponen di daftar Stripe. Komponen di luar daftar tetap tunduk pada aturan penerimaan lama.

Status 48 komponen: 10 Have, 5 Adopt, 4 Extract, 4 In progress, 25 Build. Props Stripe menjadi varian. Props khusus web (`css`, `href`, `target`, `aria-*`) diterjemahkan menjadi callback host atau tidak diikuti.

Batas yang tidak berubah:

- Hanya Flutter SDK, tanpa jaringan.
- Host memiliki keputusan, data, clipboard, URL, kamera dan aturan tanggal.
- Tidak ada field password, PIN atau OTP. Itu satu-satunya props Stripe yang ditolak (`TextField type: "password"`).
- `PaymentSignInView` hanyalah layar masuk tanpa input kredensial. Tombolnya memanggil host.

Keputusan utama yang baru:

- **Ukuran tanpa melanggar 48 dp (D29).** Ukuran small/medium/large hanya mengubah tampilan. Kotak layout dan area sentuh tetap ≥ 48 dp.
- **Tabel di ponsel (D30).** Pada lebar < 600 dp atau teks besar, setiap baris tabel menjadi baris daftar. Paginasi dan seleksi berjalan lokal atas baris dari host.
- **View dan halaman (D31).** View dan halaman adalah body tanpa `Scaffold` dan tanpa router. FocusView memakai sheet yang sudah ada.
- **Primitif token (D33).** `PaymentBox`, `PaymentInline`, `PaymentIcon` dan `PaymentImage` hanya menerima enum token.
- **Penamaan (D34).** Format `Payment<NamaStripe>`. Kelas di `main` yang berganti nama mendapat alias `@Deprecated` selama satu rilis minor.

Fase baru menambah Phase 4 (pembangunan paritas: 4A primitif layout, 4B form, 4C konten, 4D view dan halaman), Phase 5 (adopsi di contoh) dan Phase 6 (sidebar Components alfabetis seperti Stripe). Setiap komponen paritas wajib tampil di minimal satu layar contoh dengan pemakaian pembayaran yang nyata.

## 0. Branches and evidence

> **Historical snapshot.** Baseline observations below retain their original context. Use the [daily guide](design-system.md), current shipped API and latest applicable §8 decision for current work.

| Short name | Ref | Contents |
| --- | --- | --- |
| `main` | `f74b882` | Released 0.1.0, plus this PRD (PR #3, merged). |
| `#1` | `docs/component-catalog` @ `ea78224`, open PR #1 | Per-component docs catalog. Public `PaymentCheckbox`, `PaymentRadio`, `PaymentSwitch`, `PaymentTabs`, `PaymentTooltip`, `PaymentSpinner`, `PaymentDivider`. Adds `PaymentButtonVariant.destructive`. |
| `#4` | `feat/charts-kyc-capture` @ `8a78eb1`, open PR #4, base `docs/component-catalog` (stacked on #1) | `PaymentLineChart`, `PaymentBarChart`, `PaymentMeterChart`, `PaymentSparkline`, `ChartModule`, `MoneyFormat.compact`, `showCaptureSourceSheet`, `KycCaptureGuide`, `CaptureFrameOverlay`, the `patterns/chart-layout` docs page, and inspected native catalog screenshots. |
| `#5` | `docs/design-system-prd`, open PR #5 | This PRD, revisions 2 and 3. |

**Release status** (drives D34). `CHANGELOG.md` on `main` says 0.1.0 is "unreleased … Not published". The public surface on `main` is still treated as released: the docs site and the example cite it. Names that exist only on #1 or #4 are unreleased and may change without deprecation.

**How evidence is cited.**

- Every `file:line` refers to commit `8a78eb1`, read with `git show 8a78eb1:<path>`. File names are under `lib/src/` unless a path is given.
- Between `5550bfa` (revision 1) and `8a78eb1`, `lib` changed in three files:
  - `charts.dart` lines after ~312 moved by +13.
  - `capture_widgets.dart` lines after ~91 moved.
  - `primitives.dart` reordered its imports.
- Every other line cited in revision 1 is unchanged.

## 1. Problem and goal

**Owner requests.**

- 31 Oct 2026: "a reusable component foundation, Button, Chart and so on, like Stripe, where each single component is a foundation with its own level and page."
- On revision 1: "That's good, but it needs more: Button and its variants; Font and its variants; List and its variants — like we're making a design system. Update the PRD."
- On revision 2, showing Stripe's component sidebar: "Do we have this? I already told you to check the Stripe docs for the components they have — we need to have them. Update the PRD."

**Decision (31 Oct 2026): full Stripe Apps component parity.**

- All 48 components in Stripe's sidebar must exist in the kit. Revision 2 counted 46; it missed DetailPagePropertyList and DetailPageTable.
- Each one is a Tier 1 component, or a view or page where it is inherently one. Each meets the Button bar (B1–B13) and has its own docs page.
- Stripe's props are the source for variant parity. They are translated per D28.
- The decision overrides the revision-2 refusals for Stripe entries. The admission rule still applies to anything not on Stripe's list.

**The tension.** PRD.md §2 prefers "five to ten components used in a full flow" to "a big catalog without real behavior". It names the biggest risk: "the library becomes only a screenshot gallery". Parity adds 25 Build components and raises that risk directly.

**Mitigation.**

- Every parity component appears in at least one example screen and in its own specimen.
- Every parity component meets B1–B13 before its docs page lists it as Have.
- Each one gets a real payment use where one is natural (table below). §11 Phase 5 builds those screens. B13 is checked against this table.

| Component | Payment use in the example |
| --- | --- |
| `PaymentDataTable` | Settlement statement (date, reference, description, status, amount) |
| `PaymentTable` | Fee schedule per payment method (method, fee, arrival) |
| `PaymentTaskList`, `PaymentOnboardingView` | KYC checklist: identity, documents (sub-tasks: KTP, selfie), review |
| `PaymentDateRangePicker`, `PaymentChip` | History date filter, shown as a closeable active-filter chip next to the status tabs; the applied promo code |
| `PaymentSelect`, `PaymentDateField`, `PaymentFormFieldGroup` | Identity field kinds: occupation (select), date of birth (date), place and date of birth (group) |
| `PaymentSearchField` | Province picker in KYC (38 options), bank picker for transfer instructions |
| `PaymentTextArea`, `PaymentFocusView` | "Report a problem" with a transaction, opened from its detail |
| `PaymentSettingsView` | Payment and notification settings: refund notifications (`PaymentSwitch`), default method (`PaymentRadio`) |
| `PaymentSignInView` | Example sign-in screen; "Sign in" and "Continue with bank app" call the host |
| `PaymentDetailPage`, `PaymentDetailPagePropertyList`, `PaymentDetailPageTable` | Transaction detail: a payment details module and an attempts table (`PaymentAttempt`) |
| `PaymentOverviewPage`, `PaymentPageModule` | Spending overview: `ChartModule` with bar and line charts, recent transactions |
| `PaymentCode` | VA number block with copy; transaction reference |
| `PaymentContextView`, `PaymentFullPageView` | Order context panel beside checkout on wide windows; history as a full page with tabs |
| `PaymentButtonGroup` | Receipt actions (share, download, report) |
| `PaymentPropertyList` | Payment details on status and receipt |
| `PaymentBox`, `PaymentInline`, `PaymentIcon`, `PaymentImage` | Layout and text in every new example screen; promo media, the KYC guide photo |

**The evidence.** The kit already has a design system in code. It is partly undocumented, partly internal, and partly duplicated:

- **Tokens exist but are only half public.**
  - Color, spacing and radius live on `PaymentTheme` (`foundation/payment_theme.dart:29`). Motion lives on `PaymentMotion` (`foundation/payment_motion.dart:10`). Both are exported.
  - The type scale `PaymentType` (`foundation/payment_type.dart:14`) is internal. Hosts cannot use the kit's "Font and its variants".
- **Variants exist but are not stated as closed sets.**
  - `PaymentButtonVariant` has four values (`primitives.dart:240`).
  - `StatusTone` has five (`payment_theme.dart:7`), and `PromoLayout` has two (`promo.dart:57`).
  - Row variants are expressed through slots (`ActionTile.trailing`, `destructive`, `disabledReason`, `interaction.dart:22`), but no page names them as a family.
- **Public controls the kit's own patterns bypass.**
  - Raw `CheckboxListTile` at `verification_widgets.dart:111` and `checkout.dart:492`.
  - A private `_Radio` (`checkout.dart:393`).
  - A raw `CircularProgressIndicator` (`video.dart:299`).
  - 11 raw `Divider(… theme.outline)` calls, one of them inside the Tier 1 `ActionTileGroup` (`interaction.dart:157`).
  - The confirm dialog builds its own `TextButton`/`FilledButton` instead of `PaymentButton` (`interaction.dart:290-314`). Neither has the focus ring.
- **Duplicates that already drift.**
  - Four text-field decorations (§5 Forms).
  - Two copy controls with different feedback.
  - Five inline text actions.
  - **Ten `IconButton`s with three treatments.** This was missed in revision 1:
    - Six have the focus ring, the 0.96 press scale and a 48 dp target: `sheets.dart:66`, `promo.dart:159`, `video.dart:462, 488`, `payment_status.dart:175`, `payment_receipt.dart:136`.
    - One has the ring only: `interaction.dart:219`.
    - Three have neither: `transactions.dart:340`, `payment_extras.dart:512`, `navigation.dart:307`.

**Goal.**

- Three layers, each with one docs section:
  - **Foundations:** token tables and the public API that exposes them.
  - **Components:** Tier 1, each with a variant matrix and a specimen screenshot.
  - **Patterns:** Tier 2, composed only from Tier 1.
- Every variant name in the docs traces to code. Proposed ones are marked **New** until they ship.
- All 48 Stripe entries ship. The docs overview maps each Stripe name to its kit class. The only Stripe props not mirrored are the web-only ones and the constraint conflicts in D28.

**Platforms (D64).** Phase 1 platform targets are iOS on iPhone and iPad, and Android phones and tablets. Web is documentation only (the docs site and its Flutter gallery preview at `/play/`), not a product target, so it gets no web-specific design or fixes. Desktop (macOS, Windows, Linux) is out of scope. "Phase 1" here is the first platform phase, not §11 Phase 1.

**PRD.md §16a amendment** (revision 2 row added 31 Oct 2026; revision 3 updates it in `PRD.md`):

| Kelompok | Komponen | Batas |
| --- | --- | --- |
| Design system (Fondasi + Tier 1), paritas penuh Stripe Apps (48 komponen) | Token publik `PaymentTheme`, `PaymentType`, `PaymentMotion` dan enum token baru; ke-48 komponen Stripe Apps sebagai Tier 1 atau view/halaman, masing-masing dengan halaman dokumentasi dan standar B1–B13; pola pembayaran wajib memakai komponen Tier 1. Spesifikasi lengkap di `docs/prd-foundation-components.md` | Props Stripe diterima sebagai varian; varian atau komponen di luar daftar Stripe tetap butuh dua pemakaian nyata atau kebutuhan pola Tier 2; tidak ada field password/PIN/OTP/rahasia (`PaymentSignInView` tanpa input kredensial); hanya Flutter SDK, tanpa jaringan; data, keputusan, clipboard, tautan, kamera dan aturan tanggal dijalankan host lewat callback; target sentuh ≥ 48 dp di semua ukuran |

## 2. Definitions

### Layers

| Layer | What it is | Public surface | Docs section |
| --- | --- | --- | --- |
| **Foundations** | Tokens and rules with no widget of their own | `PaymentTheme`, `ToneColors`, `StatusTone`, `PaymentMotion`, `MoneyFormat`, `Money`; `PaymentType` after D15 | `Foundations` |
| **Components** | Tier 1, including the views and pages of §6.13–6.14 | §6 matrices | `Components` (one alphabetical list, §11 Phase 6) |
| **Patterns** | Tier 2 | §7 | `Patterns` |

The layer rule:

- Components read only Foundations.
- **Views and pages** (D31) are Tier 1 components that lay out other components. They take host widgets in named slots and never take a Tier 2 type. A host or the example may put a pattern in a slot.
- Patterns read Foundations and render Components.
- Nothing reads a raw value that a token covers.

### Tier 1: foundation component

A single-purpose building block. Its parameters use only:

- Flutter types.
- Foundation types: `Money`, `StatusTone`, `AmountParseResult`, `HostError`.
- Its own small types: `ChartPoint`, `PaymentNavItem`, `PaymentVideoController`.
- Other Tier 1 components as typed slots, such as `PaymentButton` or `PaymentBanner`. Views, pages and groups use these (D31).

A Tier 1 component may be money-aware, such as `AmountText`, `AmountInput` or `CountdownText`.

### Tier 2: payment pattern

A widget that meets either of these:

- It takes a host verdict, status or content type defined in `lib/src/payment`, `verification`, `receipt` or `promo`. Examples: `PaymentQuote`, `PaymentAttempt`, `BalanceState`, `PromoCodeStatus`, `PromoContent`, `CaptureKind`, `DocumentSlotState`, `TransactionRecord`, and `MerchantHeader.verified`.
- It enforces a rule from PRD §8, §11 or §16a "Batas". Examples: consent starts unchecked, fees are never folded, promotions are always labeled.

A Tier 2 widget may only render interactive controls through Tier 1 components. It must not keep private copies of them.

### Admission rule for a new Tier 1 component

A new Tier 1 component is admitted only if one of these is true:

- **(a) Extract.** A private or duplicated implementation already exists in `lib/`. Either it has two or more call sites, or a public Tier 2 API currently forces hosts to reimplement it.
- **(b) Needed by a pattern.** A Tier 2 pattern in the example app needs it. The need is shown by a concrete screen, field or scenario ID from PRD §9.
- **(c) Stripe parity** (owner decision, 31 Oct 2026; D28). It is one of the 48 Stripe Apps components in §5, or one of their sub-components. Its Stripe props are admitted as variants.

Anything else is refused and listed under "Not in the kit" with the Flutter alternative. For a component or variant that is not on Stripe's list, "Stripe has it" is still not evidence. For Stripe entries, that clause is superseded by (c).

The **Adopt** status covers existing public Tier 1 components that a Tier 2 pattern, or another Tier 1 component, bypasses. Adoption work comes before any new component.

New variants follow §9, Variant governance.

### Customization and composition contract (D98)

**Approved direction; family review and host adoption implemented, combined tests, Android light/dark captures and independent review passed locally on 3 Nov 2026 (not published or deployed).** Button under D100, radius roles under D101, fields under D102 (theme-only `PaymentFieldTheme`) and toast theme scope under D103. The [family disposition](decisions.md#d98-family-disposition) records each exported family's surfaces and deliberate limits. Two host checkout compositions live in the example app (`example/lib/compositions/host_checkout.dart`). The owner approved a package foundation that hosts can assemble into different UIs, including component size, colour and shape changes, on 3 November 2026. Existing APIs remain the source of truth until each migration lands. Proposed parameters must not be documented as available.

| Host need | Customization surface |
| --- | --- |
| Shared brand and design values | Semantic defaults from `PaymentTheme`, `PaymentType` and `PaymentMotion`; a scoped theme may change a subtree. |
| Defaults for a component family | A scoped component theme when the family needs defaults beyond shared tokens. Do not create a theme class for every component by convention. |
| Common intent and dimensions | Named `variant`, `size` and width options where they express real uses. A brand is not a new variant (§9). |
| Appearance of one instance | A typed `style` override where needed. Prefer an existing Flutter style type when its semantics and supported properties fit; avoid a parameter per visual property and state. |
| Content or structure | `child`, `children` or named widget slots. A builder is for content requiring component-owned data/state; style does not reorder content. |
| Product layout and integration | Host-owned Dart compositions of components and payment patterns. Future copyable blocks accept host data/callbacks, not `DemoCoordinator`; they are not a new mandatory runtime layer. |

**Resolution.** Resolve semantic defaults for the selected variant/size, apply the nearest component-family theme when provided, then apply non-null instance overrides. Missing overrides preserve the resolved value. Document precedence, supported properties and state resolution per migrated family. Derive scoped themes from their parent and preserve unrelated extensions. Label, icon and loading indicator use the same resolved appearance. An idle colour override alone does not establish usable pressed, focused, disabled and busy states.

**Token boundary.** B2 and §3.0 govern kit-owned defaults. Host-supplied values through documented theme/style APIs are allowed; this does not permit raw values scattered inside `lib/`. Repeated overrides belong in a shared host theme or a named host preset, per the adoption order below. Colour, radius, padding and text styling may be customized through supported properties. Exact property sets and new API names are implementation decisions per family; D98 does not promise unrestricted forwarding of Flutter `ButtonStyle`.

**Adoption and documentation order.** Docs, examples and host code use the supported surfaces in this order: shared semantic theme defaults; an app or scoped family theme for a product-wide or subtree look; a named host preset (a host function or value, not kit API) for an intentionally repeated subset or feature-specific look; an inline instance override only for a one-off exception, setting only the differing fields. The everyday example omits `style` and uses semantic variant/size/width. Repeated raw inline styling is not the default teaching. Theme-dependent presets resolve from the current `BuildContext`, so light/dark and brand changes apply. Only themes and properties a family's Props table lists are available; this order adds no runtime API, variant or styling DSL.

**Preserved contracts.** Overrides cannot disable the 48 dp target, focus indication, semantics, busy/repeated-action protection, reduced motion, or reachable primary action at 320 dp and 200% text. Document and enforce unsupported/constrained geometry properties rather than blindly forwarding fixed sizes. Slots/builders retain the component's accessibility and interaction wrappers; host content and colour-pair responsibilities must be documented and verified in the host composition. Patterns retain visible fees, changed-terms re-approval and honest pending/unknown outcomes. Business decisions, transport, credentials and platform effects stay host-owned (B11); dependencies remain Flutter-only. Existing state ownership stays intact, including controlled payment state.

**Migration, not a blanket rewrite.** Review every exported visual family. Change an API only for a demonstrated gap; models/formatters and already-composable components need no artificial style or builder. Preserve source compatibility and default rendering unless a separate recorded decision authorizes a change; follow D34 for deprecations.

1. **Button pilot:** prove existing variant/size usage, scoped family styling and one-instance styling, including disabled/busy states. Select supported style properties and any needed content slot from these stories. Existing call sites keep working.
2. **Family batches:** cover controls/forms, content/layout, navigation/overlays, then payment/receipt/history/verification/promotion patterns. Each implementation PR records the family's existing customization path, actual gap, supported properties, compatibility impact and disposition; API shapes need not be identical.
3. **Host adoption:** prove two structurally different checkout layouts with the same foundation and host data/callbacks, without demo dependencies. Keep pattern guidance alongside future block source.

**Implementation acceptance.** Follow [risk-scaled proof](../AGENTS.md#proof-scaled-to-risk) for changed host-visible stories and affected kit rules. Capture and inspect before/after screenshots for UI changes under the device lock when using Android. Follow final-head repository checks, confirm B11/dependencies, regenerate API data after public changes, and update usage/migration docs. Styling adds no I/O, polling, recurring work or animation to previously static paths; measure rebuild/scroll performance when a concrete implementation risk warrants it. Completion means every visual family has a disposition, affected stories pass, and both host compositions work. This documentation decision adds no runtime API and requires no device run; it authorizes no merge or deployment.

### The Button bar (Tier 1 quality checklist)

Each item is testable. The proof column gives representative checks; it is not a requirement to add new tests for each rule. Follow the [risk tiers](../AGENTS.md#proof-scaled-to-risk) and reuse existing coverage where applicable.

| # | Requirement | How it is checked |
| --- | --- | --- |
| B1 | Exported from `lib/rakit_ui.dart` (D109); dartdoc on the class and on every parameter | `flutter analyze` (`public_member_api_docs` where enabled); appears in `website/src/data/api.json` after `pnpm gen:api` |
| B2 | Kit-owned default color, radius, spacing, type and motion come only from `PaymentTheme`, `PaymentType` and `PaymentMotion`. No `Color(0x…)` or `Colors.*` literals, except a documented scrim like the camera overlay. No literal spacing outside the §3.3 multiples. Host customization follows D98. | Review grep on the new file; renders under both example brands: Hairline (`DemoBrand.ruangBayar`) and Contrast (`DemoBrand.lumen`) (`example/lib/themes.dart:5`) |
| B3 | Light and dark | Widget test pumps both; specimen screenshot pair (§10) |
| B4 | 200% text at 320 dp width: no overflow, nothing clipped, primary action reachable | Widget test with `TextScaler.linear(2)` and no `FlutterError`; `_200` specimen when text-heavy |
| B5 | Every interactive target is at least 48×48 dp at every `PaymentSize`. A visual size may be smaller only under D29: the layout box, which is the hit area, stays ≥ 48 dp | Widget test on `tester.getSize` (pattern in `test/controls_test.dart:80`) for each size; a tap at the box edge outside the visual activates the control |
| B6 | Contrast: text ≥ 4.5:1; control edges and state marks ≥ 3:1, light and dark | `contrast()` helper (`test/controls_test.dart:32`) on resolved token pairs |
| B7 | Semantics: one node per control, with label, role and state (checked, selected, enabled, busy, value). State is never carried by color alone | Widget test with `matchesSemantics` or `getSemantics` |
| B8 | Keyboard: reachable with Tab, activates with Enter or Space. Focus shows as the `PaymentFocusRing` on controls, or as the 2 px `accent` border on text inputs, never both | Widget test in the style of `test/focus_press_test.dart` |
| B9 | Reduced motion: no animation runs when `MediaQuery.disableAnimations` is true. B9 covers both flags: it also applies when `PlatformDispatcher.accessibilityFeatures.reduceMotion` is true, which is how iOS delivers Reduce Motion (D65, D66). The named SDK exceptions in §3.7 are outside it (D67) | Widget test: `expectStill` (nothing animating after one pump) under the `MediaQuery` override and under `FakeAccessibilityFeatures(reduceMotion: true)` (helper in `test/helpers/reduced_motion.dart`) |
| B10 | Built-in strings live in `PaymentLocalizations`/`KitStrings` in en and id, and are overridable by parameter | Both locales pumped; long Indonesian strings at 200% |
| B11 | Host ownership: no network, no clipboard or platform-channel call, no URL launching, no timers that poll, no secret input. SDK widgets the kit uses still call `Feedback.forTap` and `Feedback.forLongPress` (`InkWell.enableFeedback`, the tooltip's long press); that is SDK-owned behaviour, not a kit call, and it stays (D73). The kit itself has no haptic API | `grep -rn "Clipboard\|dart:io\|http\|launch" lib` stays empty; `pubspec.yaml` dependencies stay `flutter` only |
| B12 | Docs page in catalog order: purpose, specimen, usage, **variants (closed set) and which variant when**, states, do/don't pairs, content guidelines, accessibility, Props table, See also | `pnpm build`, `pnpm check:links`, `pnpm check:snippets` |
| B13 | Used by at least one Tier 2 pattern or example screen (§1 payment-use table), or recorded as owner-approved without one | Inventory, §5 (D122: docs pages show example captures without scenario codes) |

## 3. Foundations

Each foundation lists:

- Its tokens: the name, the value or rule, where it is used, and do and don't.
- The public API that exposes it.
- The gap against today's code.

Light and dark values are the Hairline brand (`example/lib/themes.dart:10-37`). Hosts set their own.

### 3.0 Token layer rule

- Components use semantic tokens for kit-owned defaults, never raw values. D98 permits host values through documented theme/style APIs, not raw kit defaults. The allowed raw exceptions are the camera and video scrims (`Colors.black54`, `Colors.white` in `capture_widgets.dart:116, 158`, `video.dart:282-365`) and the side-sheet barrier (`sheets.dart:192`). Each one is documented on the Color page.
- A brand is a token change through `PaymentTheme.copyWith` (`payment_theme.dart:184`), never a variant (§9).

Which text color:

```
Is the control disabled?            → disabled
Is it a status word or status icon? → tone(t).foreground
Is it on an accent fill?            → onAccent
Is it a label, caption or muted icon? → textSecondary
Default                             → textPrimary
```

Which line:

```
Is the line how someone finds a control (input, secondary button, unchecked box)? → border (≥ 3:1)
Is it the selected or focused edge?  → accent (selected) / textPrimary ring (focus, §3.8)
Default (separates content only)     → outline (may be < 3:1)
```

### 3.1 Color

| Token | Light | Dark | Rule / derivation | Used for | Don't |
| --- | --- | --- | --- | --- | --- |
| `surface` | #FFFFFF | #131417 | `scheme.surface` | Page, sheets, dialogs, flat sections | Tint sections; they sit flat on it |
| `surfaceMuted` | #F5F6F8 | #1C1E23 | `scheme.surfaceContainerHighest` | Disabled fills, skeleton blocks, selected nav item | Use as a card background for normal content |
| `outline` | #E3E6EC | #2C2E35 | `scheme.outlineVariant` (`payment_theme.dart:90-92`) | Dividers, method-list edge, action-bar top, sheet footer | Use for a control edge |
| `border` | #868C9A | #7E838E | Default `textSecondary` lerped 25% to `surface` (`:125`) | Inputs, secondary buttons, unchecked boxes, switch track | Go below 3:1 on `surface` |
| `cardBorder` | = `border` | = `border` | Defaults to `border` (D150) | Resting edge of tappable cards: product tile, unselected category chip | Lighten it without giving the card another control cue, such as an add button |
| `textPrimary` | #1A1F36 | #ECEDF0 | `scheme.onSurface` | Titles, values, body; also the focus ring and tooltip fill | Use for a muted label |
| `textSecondary` | #5E6678 | #A2A8B5 | `scheme.onSurfaceVariant` | Labels, captions, icons beside text, unselected radio | Use for body paragraphs |
| `disabled` | #A6ABB5 | #62656E | Default `textSecondary` lerped 45% to `surface` (`:129`) | Disabled label, icon, mark | Use opacity instead |
| `accent` | #1A1F36 | #ECEDF0 | `scheme.primary` | Primary fill, selected radio/tab/checkbox, link text, focused input border | Use for status; use for focus ring |
| `onAccent` | #FFFFFF | #131417 | `scheme.onPrimary` | Text and icons on `accent` | Fall below 4.5:1 on `accent` |
| `neutral` | scheme | scheme | `onSurfaceVariant` / `surfaceContainerHigh` | Neutral badge, toast, canceled/expired status | — |
| `info` / `success` / `warning` / `danger` `.foreground` | #2A55A8 / #1D6B45 / #8A5300 / #A8231C | #93B2F0 / #6FC79B / #E3A64C / #F2897F | Fixed (`:78-81`); ≥ 5.8:1 on white, ≥ 7.6:1 on #131417 | Status icon and words; `danger.foreground` is the destructive fill | Use a tone as a chart category (decisions.md, charts) |
| `….container` | computed | computed | foreground lerped 90% (light) / 84% (dark) to `surface` (`:62`) | Badge and banner fill | Use without the matching foreground and icon |

- **Public API:** `PaymentTheme.of(context)`, `.tone(StatusTone)` (`:146`), `ToneColors`, `StatusTone`, `copyWith`, `fromColorScheme`.
- **Brand override:** `PaymentTheme.fromColorScheme(scheme).copyWith(accent: …, border: …)`. Unset `border` and `disabled` re-derive from a later `textSecondary` or `surface` (`:222-226`).
- **Tone families:** a tone is a pair, `foreground` and `container`.
  - There is **no tone border token**, and none is proposed. Banners and badges are tinted fills without borders.
  - The one tone-colored edge is Stripe's Box `keyline: "critical"`, admitted by parity as **New** `PaymentBox(keyline: PaymentKeyline.critical)` (D33). It draws 1 px of the existing `danger.foreground`, so no new token is needed.

**Gaps.**

- Neutral and info share `Icons.info_outline` in both `NoticeBanner` (`primitives.dart:638-644`) and the toast (`interaction.dart:334-339`). The words still differ, so this is accepted. The duplicated map is a §3.6 item.
- The toast's background is not a kit token. It uses Material's `SnackBar` defaults (`interaction.dart:342`), which fails B2. See D22.

### 3.2 Typography ("Font and its variants")

The scale is `PaymentType` (`payment_type.dart:14`). It has 9 roles on 7 sizes and 2 weights (400 and 600), with explicit leading and zero tracking except `display`. The family is always the host's: every role copies `textTheme.bodyMedium.fontFamily` (`:29, 42-43`).

| Role | Size / line | Weight | Tracking | Color default | Use for | Don't |
| --- | --- | --- | --- | --- | --- | --- |
| `display` | 32 / 36 | `amountWeight` (600) | −0.32 | `textPrimary` | The one display amount per screen (`AmountText(emphasis: true)`) | Two per screen |
| `amountLarge` | 20 / 28 | `amountWeight` | 0 | `textPrimary` | Action-bar total, balance, VA number, entered amount, chart headline | Row amounts |
| `title` | 17 / 24 | 600 | 0 | `textPrimary` | Sheet, dialog, app-bar titles | Section titles |
| `heading` | 15 / 20 | 600 | 0 | `textPrimary` | Section and status titles, Total row label, button labels, list-item titles in history | Paragraphs |
| `body` | 15 / 22 | 400 | 0 | `textPrimary` | Paragraphs; use `bodyFor(context)` (1.3 leading above 1.5×) | Single-line rows |
| `label` | 15 / 20 | 400 | 0 | `textPrimary` | Row text, labels, values, tab labels, row amounts | Multi-line paragraphs |
| `caption` | 13 / 18 | 400 | 0 | `textSecondary` | Supporting lines, helper text, meta lines, legends, tooltip | Anything the user must read to act |
| `tag` | 12 / 16 | 600 | 0 | none (the tone sets it) | Badges, copy feedback | Any text over three words |
| `input` | 16 / 24 | 400 | 0 | `textPrimary` | Text inside fields (16 avoids iOS zoom) | Labels around the field |

**Modifiers** (`payment_type.dart:102-112`). Nothing else exists.

- `.tabular` adds tabular figures. Use it for every number that changes or aligns: amounts, countdown, axis labels.
- `.reference(theme)` adds tabular figures in `referenceFontFamily` (Menlo → `monospace` → Courier, `payment_theme.dart:133-138`). Use it for VA numbers, transaction and attempt IDs, and promo codes.
- **Weight.** `PaymentType` has no weight modifier. Emphasis comes from choosing `heading` over `label`.
  - Today three Total rows do it with a literal `TextStyle(fontWeight: FontWeight.w600)`: `payment_status.dart:82`, `checkout.dart:212`, `payment_receipt.dart:118`.
  - D24 replaces those with an `AmountText` variant.
  - The one exception is **New** `PaymentInline.weight` (`regular` 400, `semibold` 600, `bold` 700), from Stripe's Inline `fontWeight` (D33). It is for emphasis inside running text only.

**Stripe text roles → kit roles** (`PaymentInline.role`, D35; Q11 confirms):

| Stripe `font` | Kit `PaymentTextRole` | Note |
| --- | --- | --- |
| `title` | `title` | |
| `subtitle`, `heading`, `subheading` | `heading` | One 15/20 w600 heading level in the kit |
| `lead`, `body` | `body` | `lead` is not larger; one body size keeps one display amount per screen |
| `bodyEmphasized` | `body` + `weight: semibold` | |
| `caption` | `caption` | |
| `kicker` | `tag` | |

**Brand knobs** on `PaymentTheme`: the host font (via `textTheme`), `amountWeight`, `amountFontFamily`, `referenceFontFamily`. The Contrast brand sets `amountWeight: FontWeight.w700` (`themes.dart:61`).

**Rules.**

- **Minimum size.** 12 (`tag`). No kit text is smaller. Chart axis labels use `caption.tabular` (13).
- **200% text.**
  - `PaymentType.isLarge(context)` is true above 1.5× (`:66`). Rows then wrap the value under the label (`InfoRow`, `primitives.dart:186-200`), and paragraphs use 1.3 leading.
  - Amounts of 20 px and up are clamped at 1.6× and then scale down rather than clip (`primitives.dart:38-40, 44-46`).
  - Icons beside text grow up to 1.6× and center on the first line of a 15/20 role. That calculation, `scale(15) * 20 / 15`, is copied in 8 places (`interaction.dart:61, 599`, `primitives.dart:575, 722`, `controls.dart:262`, `navigation.dart:139`, `verification_widgets.dart:48`, `payment_extras.dart:178`). D15 makes it one helper.
- **Indonesian length.** Indonesian strings run longer than English, for example "Give consent to continue." against "Berikan persetujuan untuk melanjutkan." (`payment_localizations.dart:338-339`).
  - Rules: put the key words first; let titles wrap rather than truncate; reserve `maxLines` for list titles (2) and meta lines (2), as in `transactions.dart:125-130, 186-194`.
  - Checked by B4 and B10, not by a stated ratio.
- **One display amount per screen** (decisions.md, Hairline table).

**Public API today.** Only `PaymentTheme.amountStyle(context, {large})` (`payment_theme.dart:168`) is public. `PaymentType` is internal, and decisions.md says it "stays internal until owner approves".

**Gaps.**

- Hosts cannot use the scale. The docs page tells them to copy sizes by hand (`foundations/typography.mdx`, "The roles are internal").
- `amountStyle(large: false)` returns 15/20 at `amountWeight` (w600). But row amounts in `AmountText` use `label`, which is w400 (`primitives.dart:30-32`). The public helper contradicts the "only totals are heavy" rule, and no call site uses `large: false`.

**Decision D15 (approved, Q6).** Export `PaymentType` as the type foundation.

- **API:**
  - `PaymentType.of(context)` with the nine roles, plus `isLarge` and `bodyFor`.
  - **New** `PaymentType.firstLineHeight(context)`. It replaces the 8 copies of the first-line calculation.
  - **New** instance methods `type.tabular(TextStyle)` and `type.reference(TextStyle)`.
  - The export is `export 'src/foundation/payment_type.dart' show PaymentType;`, so the `PaymentTypeStyle` extension stays internal.
- **Why `PaymentType.of` and not `PaymentTheme.textStyles(context)`.** The second name is the one recorded in `foundation-plan.md:305`.
  - `PaymentMotion.of(context)` is already public with the same shape: a private constructor and an `of` factory (`payment_motion.dart:11-14`).
  - The class already exists with this API, so exporting it changes no call site.
  - `textStyles(context)` would still have to return a public role type, so it would expose the same class under a second name.
- **Why not export the extension.** A public `TextStyle.tabular` getter collides with any host extension of the same name wherever both are imported.
- **Deprecate `amountStyle(large:)`.** `amountStyle(context)` stays as an alias of `display`.
- **If the owner keeps it internal:** the token table above still ships on the Typography page as the documented contract, and the gap stays open.

### 3.3 Spacing

`PaymentTheme.spacing` (default 8) is used only in these multiples, and kit widgets resolve every value with `PaymentTheme.space(PaymentSpace.<role>)` instead of multiplying by hand (D46; UI review P1). One role uses one value. The role names are in the `PaymentSpace` dartdoc.

| Role | Value | Expression | Use for | Don't |
| --- | --- | --- | --- | --- |
| none | 0 | `0` | No gap | — |
| inline | 4 | `spacing * 0.5` | Label → caption, title → message, title → meta, a small glyph beside its text, a field's label above its box at large text | Between rows |
| related | 8 | `spacing` | Between stacked or adjacent actions and chips, text → trailing control, compact control padding | Icon → text |
| block | 12 | `spacing * 1.5` | Icon → text, band → title, list row and header padding, notice and banner padding | — |
| group | 16 | `spacing * 2` | Screen, sheet and field gutters, label → value, state message padding | A gutter other than 16 at any width |
| section | 24 | `spacing * 3` | Content → primary action, between field groups, ruled section gaps | — |
| major | 32 | `spacing * 4` | Largest gap; unused by kit widgets today | — |

Spacing values and standard component heights follow the 4 dp grid. Fixed bar thicknesses (`StatusBand` 6 dp at `primitives.dart:1063`, step bar 3 dp at `payment_extras.dart:349`) and strokes are component details outside that scale.

**Gaps.**

- `StateMessage` uses `group` (16) padding above and below (`interaction.dart:1759, 1790`), matching the `PaymentSpace` dartdoc.
- Charts use literal 16, 8, 4 and 72 (`charts.dart:301, 313, 427, 443`), which fails B2. That is Phase 2.
- ~~No new public spacing API (D26)~~ Superseded by D33. **New** `PaymentSpace` names the seven roles above, for `PaymentBox` padding and gap. `PaymentTheme.space(PaymentSpace)` resolves a value. There are no other getters. Stripe's seven sizes map as follows: `xxsmall` → `inline`, `xsmall` → `related`, `small` → `block`, `medium` → `group`, `large` → `section`, and both `xlarge` and `xxlarge` → `major`.
- The multiples table is still the contract. A review grep for numeric `EdgeInsets`, `SizedBox(width|height: <number>)` and `spacing: <number>` in `lib/src` enforces it.

### 3.4 Radius

Derived from `PaymentTheme.radius` (default 8), the box role and the base of the others. Since D101 a theme may set `tagRadius`, `controlRadius` or `sheetRadius` (each `double?`, finite and ≥ 0; zero is square). An unset role keeps its multiple of `radius`: tag 0.5, control 0.75, sheet 1.5. The getters and `PaymentRadius` resolve the role, so every consumer follows it; default values are unchanged.

| Getter | Value at 8 | Use for | Don't |
| --- | --- | --- | --- |
| `tagBorderRadius` | 4 | Badges, tags, skeleton blocks | Buttons |
| `controlBorderRadius` | 6 | Buttons, inputs, notices, menus, tooltip, toast | Sheets |
| `borderRadius` | 8 | Selectable boxes (method list), the promo `card` layout | Nested inside another 8 box |
| `sheetBorderRadius` | 12 | Top of bottom sheets, dialogs | Inline content |
| `PaymentRadius.none` | 0 | No rounding | — |
| `PaymentRadius.circle` | 999 (pill) | Existing navigation pill; round controls (`token_resolvers.dart:21`) | — |
| Icon-button focus ring | 24 (fixed) | Focus ring of 48 dp icon buttons (`actions.dart:101`); not the circle token | — |
| Band | 3 (fixed) | `StatusBand` (`primitives.dart:1052, 1066`) | — |
| Meter / chart bar tops | 2 (fixed) | `BalanceCard` limit bar (`payment_extras.dart:442`), verification meter (`verification_widgets.dart:668`), chart bar tops (`chart_painters.dart:407`; selected outline adds its offset at :325) | — |
| Step bar | 1.5 (fixed) | Step progress (`payment_extras.dart:352`) | — |
| Navigation indicator | 1 (fixed) | Selected indicator (`navigation.dart:181`) | — |

Nested radii are concentric. The inner radius is smaller.

**New** `PaymentRadius` names these for `PaymentBox` and `PaymentImage` (D33): `none`, `tag`, `control`, `box` (`borderRadius`), `sheet` and `circle`. They map from Stripe's `none`, `xsmall`, `small`, `medium`, `large` and `rounded`.

**Gap.** The Contrast brand's "tighter corners everywhere" comment (`themes.dart:40`) is not true. It sets `radius: 8`, the default (`:60`). Fix the comment or set 4, as a Phase 1 example fix.

### 3.5 Surfaces and elevation

The kit is flat. Edges are hairlines, not shadows.

| Surface | Recipe | Where | Don't |
| --- | --- | --- | --- |
| Flat (default) | On `surface`, no box | `PaymentSection` (`primitives.dart:647-650`), rows, lists | Box a section; it nests inside host cards |
| Ruled | `outline` 1 px top or bottom | `ExpandableSection`, `PaymentTabs`, action bar, sheet footer | Use `border` |
| Bordered box | `outline` 1 px + `borderRadius` 8 | Method list, `PromoCard` card layout (`promo.dart:231-234`) | Use for non-selectable content |
| Tinted | `tone.container` fill, no edge | `NoticeBanner`, `StatusBadge` | Use for the normal path (decisions.md: "tinted boxes are for problems") |
| Muted | `surfaceMuted` fill | Disabled fill, skeleton, selected nav item | — |
| Floating | `surface` + `outline` edge + elevation 2 | `ActionMenu` only (`interaction.dart:211`) | Add a shadow anywhere else |
| Overlay | `surface`, elevation 0, top radius 12, scrim | Bottom sheet (`sheets.dart:163`), side sheet with `Colors.black54` barrier (`:192`), dialog | Tint the surface (`surfaceTintColor` is transparent everywhere) |

### 3.6 Iconography

Icons are Material `Icons` from the Flutter SDK, with no icon package. **New** `PaymentIcon` renders them with a `PaymentIconSize` and a `PaymentTextColor` (D33, §6.10).

| `PaymentIconSize` (Stripe) | Size | Use for | Color |
| --- | --- | --- | --- |
| `xsmall` (12) | 14 | Inside a badge (`primitives.dart:531`) or chip. 14, not 12, is the kit's smallest icon | Tone `foreground` |
| `small` (16) | 16 | Inside a `small` button, a small spinner slot, a `kbd` code | Label color |
| `medium` (20), default | 20, scales with text up to 1.6×, first-line centered | Beside 15/20 text: row leading, button icon, banner, status header, state message, chevron, close, copy | `textSecondary`; tone `foreground` for status; `accent` only for an icon that is the action itself (copy) |
| `large` (32) | 32 | Empty-state art, task status in an onboarding sidebar | `textSecondary` |
| `xlarge` (64) | 48 | `PrivacyMask` (`primitives.dart:844`) | `textSecondary` |
| — | 32 / 36 | Video overlay only (`video.dart:281, 325`); documented media exception | `Colors.white` on scrim |

**Semantic set.** **New** `PaymentIcons` exposes the tables below as `static const IconData` constants, and **New** `PaymentIcon.tone(StatusTone)` renders a tone icon. Tone icons are used by `NoticeBanner` (→ `PaymentBanner`), the toast and the **New** `StatusBadge` (→ `PaymentBadge`) default (D20):

| Tone | Icon |
| --- | --- |
| success | `check_circle_outline` |
| warning | `warning_amber_outlined` |
| danger | `error_outline` |
| info, neutral | `info_outline` |

**Fixed meanings:**

| Icon | Meaning |
| --- | --- |
| `chevron_right`; the SDK mirrors it | Opens something |
| `open_in_new` | Leaves the app |
| `close` | Dismiss UI only |
| `copy_outlined` → `check` | Copy, then copied |
| `cloud_off_outlined` | Load failed |
| `search_off` | No matches |
| `hourglass_top` | Busy under reduced motion |
| `lock_outline` | Hidden content |

**Rules.**

- An icon never carries meaning alone. It always sits beside words, or has a tooltip on an icon button.
- One family: outlined. The exceptions `copy_outlined` and `warning_amber_outlined` are audited in Phase 1, and either replaced or recorded.

**Gaps.**

- The tone→icon map is written twice (`primitives.dart:638`, `interaction.dart:334`). Phase 1 makes it one internal helper.
- `StatusBadge`'s 14 px icon does not scale with text, though its label does. Phase 2 clamps it at 1.6× like other icons.
- Payment-status icons are mapped privately per pattern (`transactions.dart:80-95`, `_StatusLook` in `payment_status.dart:210`). That stays Tier 2, but it is listed on the Iconography page.

### 3.7 Motion

`PaymentMotion` (`payment_motion.dart`, public). Motion is feedback only.

| Token | Value | Use for | Don't |
| --- | --- | --- | --- |
| `press` | 100 ms | Press scale, color on press | — |
| `quick` | 150 ms | Selection, border/color change, button busy cross-fade, chevron rotation | — |
| `enter` / `exit` | 220 / 150 ms | Content and status swaps, disclosure size | Exits slower than enters |
| `sheetEnter` / `sheetExit` | 280 / 200 ms | Bottom and side sheets | — |
| `easeOut` | `Cubic(0.23, 1, 0.32, 1)` | Everything that enters or responds | — |
| `easeInOut` | `Cubic(0.77, 0, 0.175, 1)` | On-screen size or position change | — |
| `drawer` | `Cubic(0.32, 0.72, 0, 1)` | Sheets | — |
| `pressedScale` | 0.96 | Compact controls only (§3.8) | Full-width buttons, rows |
| `fadeScale` | from 0.95 | Compact element swaps: an icon, a glyph, a badge, a task status mark, the onboarding done mark (D94) | Full-width bands or rows (D69); animate from nothing |
| `fadeRise` | fixed 8 dp rise; back mode fades only, no rise (D70) | Forward content and step changes, including onboarding's loading → task → done (D94); back mode for going back | Animate from nothing |
| Full-width swap | fade at `enter` / `exit`, height eased by `AnimatedSize` (`enter`, `easeInOut`) (D69; `fullWidthSwap`, used by the payment and verification status views, the loading → ready handoffs and the kit-owned slots, D94) | Full-width status content; a skeleton handing off to its content; a kit-owned slot appearing or collapsing (D94) | Scale; ready-state data changes such as a search or filter result (D94) |
| `topLayout` | — | Keeps leaving widgets untappable, hidden from screen readers and out of keyboard focus during a swap; a leaving control loses focus (D94) | — |

**Reduced motion** (D65, D66). Motion is reduced when `MediaQuery.disableAnimations` is true (a host override, or Android's "Remove animations") **or** when `PlatformDispatcher.accessibilityFeatures.reduceMotion` is true. iOS delivers Reduce Motion only through the second flag, and `MediaQueryData` doesn't expose it. Reading it is `dart:ui` state, not a platform channel (B11). `PaymentMotion` reads both. Under either flag every kit duration is 0 and the scale is 1; there is no cross-fade variant. A host can force reduced motion on, but can't opt out of the OS setting. The spinner becomes a still hourglass, and video does not autoplay; autoplay also requires `accessibilityFeatures.autoPlayVideos`. An upload with unknown progress shows the still busy glyph beside "Uploading…" and no bar value (D76).

**SDK motion** (D67). Where the SDK offers an API, the kit call site follows the tokens and reduced motion: bottom sheets (`sheetAnimationStyle`), the side sheet (sheet exit timing and drawer curve), the toast (a 1 µs style when reduced, D89; tokens otherwise) and the wide confirm dialog's `animationStyle`. The rest are named SDK exceptions that keep their SDK motion under a `MediaQuery`-only or iOS reduced setting: the Checkbox and Switch stroke and thumb, the ink ripple and sparkle, the pressed-highlight fade, the InputDecorator label float, the Slider thumb and the phone Drawer panel. On Android the platform "Remove animations" setting compresses them; on iOS nothing does.

**No motion** for navigation selection, drawer items and selection, or menus opening (decisions.md). That rule covers drawer items, not the panel: the phone drawer panel keeps the platform slide and its edge-swipe gesture, as a native Android drawer does, and is an SDK exception above (D68).

**Full-width content** (D69). Full-width status content swaps fade only, at `enter` / `exit`, with the height eased by `AnimatedSize` (`enter`, `easeInOut`) and zero under reduced motion, through `PaymentMotion.fullWidthSwap`, which the payment and verification status views use. `fadeScale` is for compact elements only: scaling a full-width band moves its edges and reads as a lurch, the same reason full-width buttons don't scale on press (§3.8).

**Numbers** (D74). Amounts, balances, countdowns and totals change in place with tabular digits. They never count or roll, so a payment amount never shows an intermediate wrong value. The only allowed motion is the action-bar total's `quick` cross-fade after a re-quote.

**No spring token** (D75). Sheets keep the curve tokens. The SDK bottom sheet already carries the release velocity into its fling, and its dismiss and settle can be interrupted.

**Accordion reversal** (D126). `PaymentAccordionItem` drives its height-and-fade reveal with one controller whose value is the displayed progress itself; no curve layer sits on top. From rest it opens on `easeOut` at `enter` and closes on the flipped `easeOut` at `exit`, unchanged. Interrupting a running reveal reverses through a private, critically damped `SpringSimulation` on the matching `enter` or `exit` duration, seeded with the displayed value and velocity, so the motion slows, turns and settles as one movement. It is private to the accordion: D75's no-spring-token rule for shared tokens and sheets stands, and reduced motion still lands on zero (D66).

Copy confirmation glyphs use the compact `fadeScale` swap over `quick`; image loads fade over their placeholder until completion (#103, D69). Both are instant under reduced motion, including a mid-swap setting change (D66). Forward and back `fadeRise` keep the same wrapper structure, preserving leaving child state when direction changes mid-swap (#115, D70).

**Content handoffs** (D94). `PaymentOnboardingView` swaps loading, each task's content and done with `fadeRise` (`enter` in, `exit` out, `topLayout`), and the done mark settles in with `fadeScale`. The kit's skeletons hand off to content with `fullWidthSwap` at the loading → ready step only: `TransactionHistory`, `PaymentOverviewPage`, `PaymentDetailPagePropertyList` and `PromoSlot`. Ready-state changes (a search, a filter, new data) stay instant, height included. `ChartModule` keeps its plot swap instant: the plot slot has a fixed height, so nothing below moves. `PromoSlot` fades between all its states and eases its height, including the `collapseWhenEmpty` collapse, and `PaymentOnboardingView.error` fades in and out the same way. `PaymentTaskList` status marks swap with `fadeScale` over `quick`. Nothing plays on the first build, and all of it is instant under reduced motion. A banner the host adds or removes itself is the host's to animate, with `fullWidthSwap`.

### 3.8 Focus and press

| Token / rule | Value | Source |
| --- | --- | --- |
| Focus ring | 2 px stroke, 2 px outside the control, radius +3, in `textPrimary` (white on pictures), keyboard highlight mode only | `focus_ring.dart:6-12, 101-110` |
| Text input focus | 2 px `accent` border, never also the ring (B8) | D1 |
| Press, compact controls (≤ 48 dp wide icon buttons, links, tabs) | `PaymentPressScale` → 0.96 over `press`. The press releases as soon as the touch moves past the platform's touch slop, so a control under a scrolling finger returns to full size. Disabled controls don't scale. There is no press delay inside scroll views, so a touch that starts a scroll dips for a few frames before slop. Keyboard focus and selection reveal the tab at once. | `focus_ring.dart`, `controls.dart` |
| Press, full-width buttons and rows | Material pressed layer, no scale. The splash follows the host's `ThemeData.splashFactory`; the kit inherits it (D72) | `primitives.dart:423-426` |
| Hover/focus fill | Removed by `PaymentFocusRing.withoutFocusFill`; pressed and hovered layers are kept | `focus_ring.dart:32-44` |
| Clearance | ≥ 4 px between a focusable control and any clipping ancestor | `focus_ring.dart:11-12`, `PaymentTabs` side clip `controls.dart:353-361` |

`PaymentFocusRing` and `PaymentPressScale` stay internal (Q3).

### 3.9 Money formatting

`MoneyFormat` (`money.dart:100`). It has `id` and `en` separators only.

| Function | Output | Use for | Don't |
| --- | --- | --- | --- |
| `format(money, {withSymbol})` (`:109`) | `Rp102.500` / `$1,025.00` | Every displayed amount | Format by hand |
| `spoken(money)` (`:171`) | Words for screen readers | `AmountText` semantics, chart summaries | Show it |
| `compact(money)` (`:133`) | `1,2 jt` / `1.2M` (NBSP) | **Chart axes only** (decisions.md, charts) | Totals, buttons, confirmations |
| `AmountParseResult` / `AmountIssue` (`:263-276`) | Strict parse | `AmountInput` | Accept floats |

**Dates** (D36). `PaymentLocalizations.formatDateTime` (`payment_localizations.dart:47`) already gives "30 Oct 2026, 14:05" and "30 Okt 2026, 14.05" from en and id month tables. **New** `formatDate(DateTime)` drops the time ("30 Okt 2026"). **New** `dateInputPattern` is the typed-entry pattern, `DD/MM/YYYY` by default (Q12). Dates are calendar dates in the host's zone. The kit does no time-zone or business-day arithmetic.

## 4. Components: how to read the matrices

Each Tier 1 entry gives the following, in this order:

- **Use / not.** When to use it, and the alternative when not.
- **Anatomy.** The named parts.
- **Variants.** The closed set. An unlisted value is a bug. **New** marks proposed values.
- **Sizes.**
- **States.**
- **Tokens per part.**
- **Content.**
- **A11y.**
- **Gap → API change.**

The states vocabulary is: default, hovered, pressed, focused, disabled (with reason), busy, error, selected, indeterminate, pending (a page or module loading host data), empty. Each entry lists only the states that apply. Depth follows the owner's request: Button, Text and List are specified in full, and the rest compactly. Parity components (§6.10–6.14) also give **Stripe → kit** for every Stripe prop and a Dart sketch.

## 5. Inventory: Stripe Apps catalog → kit (48)

Status values. Each Stripe entry has exactly one:

- **Have:** public today; parity adds variants or a rename (§6).
- **Adopt:** Have, but a Tier 2 pattern or another Tier 1 component bypasses it. Adoption comes first.
- **Extract:** a private or duplicated implementation exists in `lib/`.
- **In progress:** on PR #4 (unreleased).
- **Build:** nothing equivalent exists. Admitted by parity, clause (c) of the admission rule.

"Refuse" no longer applies to Stripe entries. Names follow D34: `Payment<StripeName>`. Renamed classes on `main` keep a `@Deprecated` alias for one minor release. The docs slug is the Stripe name in kebab case.

| # | Stripe | Kit class (was) | Status | Evidence / parity gap | Sub-components | Docs page |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Accordion | **New** `PaymentAccordion` + `PaymentAccordionItem` (was `ExpandableSection`) | Have | `interaction.dart:365`; adds `media`, `actions` and a group container | AccordionItem → `PaymentAccordionItem` | `components/accordion` (redirect from `expandable-section`) |
| 2 | Badge | **New** `PaymentBadge` (was `StatusBadge`) | Have | `primitives.dart:503`; adds `PaymentBadge.urgent` (D38) and the D20 icon default | — | `components/badge` (from `status-badge`) |
| 3 | Banner | **New** `PaymentBanner` (was `NoticeBanner`) | Have | `primitives.dart:548`; adds `onDismiss` (D38) | — | `components/banner` (from `notice-banner`) |
| 4 | BarChart | `PaymentBarChart` | In progress | `charts.dart:44`; adds `axis`, `grid`, `showLegend`, `series`, `unit` (D39) | — | `components/bar-chart` |
| 5 | Box | **New** `PaymentBox` | Build | Token-typed layout primitive (D33) | — | `components/box` |
| 6 | Button | `PaymentButton` | Have | `primitives.dart:262`; adds **New** `size` (D29), `width`, `autofocus` | — | `components/button` |
| 7 | ButtonGroup | **New** `PaymentButtonGroup` | Build | Three ad-hoc groups today (`payment_status.dart:400`, `primitives.dart:626`, `transactions.dart:382`) | — | `components/button-group` |
| 8 | Checkbox | `PaymentCheckbox` | Adopt | `controls.dart:13`; raw `CheckboxListTile` at `verification_widgets.dart:111`, `checkout.dart:492`; adds `indeterminate`, `errorText`, `required`, `hiddenElements` | — | `components/checkbox` |
| 9 | Chip | **New** `PaymentChip` + `PaymentChipList` | Extract | Private applied-promo tag plus a separate remove `IconButton` (`payment_extras.dart:477-516`) | ChipList → `PaymentChipList` | `components/chip` |
| 10 | Code | **New** `PaymentCode` | Build | VA number and references are styled ad hoc with `.reference` (`payment_receipt.dart:126`); copy through the extracted `PaymentCopyButton` | — | `components/code` |
| 11 | ContextView | **New** `PaymentContextView` | Build | View body (D31); side-sheet or full-screen host | — | `components/context-view` |
| 12 | CurrencyField | **New** `PaymentCurrencyField` (was `AmountInput`) | Have | `checkout.dart:19`; adds `size`, `description`, a host-allowlisted currency switch | — | `components/currency-field` (from `amount-input`) |
| 13 | DataTable | **New** `PaymentDataTable<T>` | Build | Host rows; local paging and selection; collapses on phones (D30, D43) | DataTableColumn → `PaymentDataColumn<T>`; row actions → `PaymentRowAction<T>`, `PaymentRowActionGroup<T>` | `components/data-table` |
| 14 | DateField | **New** `PaymentDateField` | Build | Date of birth is typed text today (`verification_models.dart:64`) | — | `components/date-field` |
| 15 | DateRangePicker | **New** `PaymentDateRangePicker` | Build | History has no date filter (`kit_strings.dart:219`) | `PaymentDateRange`, `PaymentDatePreset` | `components/date-range-picker` |
| 16 | DetailPage | **New** `PaymentDetailPage` | Build | Page layout (D31); content stays Tier 2 (`TransactionDetail`, `transactions.dart:378`) | PageModule → `PaymentPageModule`; BreadcrumbLink → `PaymentBreadcrumb` | `components/detail-page` |
| 17 | DetailPagePropertyList | **New** `PaymentDetailPagePropertyList` | Build | Module with pending, empty and error states | DetailPagePropertyListItem → `PaymentDetailProperty` | `components/detail-page-property-list` |
| 18 | DetailPageTable | **New** `PaymentDetailPageTable<T>` | Build | Module wrapping `PaymentDataTable` | — | `components/detail-page-table` |
| 19 | Divider | `PaymentDivider` | Adopt | `primitives.dart:487`; 11 raw dividers (`transactions.dart:318, 462`, `payment_status.dart:74, 418, 440`, `checkout.dart:206, 276`, `payment_receipt.dart:112, 159`, `interaction.dart:157`, `video.dart:367`). Stripe has no props | — | `components/divider` |
| 20 | FocusView | **New** `PaymentFocusView` + `showPaymentFocusView` | Build | Composes `showPaymentSheet` / `showPaymentSideSheet` (`sheets.dart:145, 180`) | ConfirmCloseMessages → `PaymentConfirmClose` | `components/focus-view` |
| 21 | FormFieldGroup | **New** `PaymentFormFieldGroup` | Build | — | — | `components/form-field-group` |
| 22 | FullPageView | **New** `PaymentFullPageView` | Build | Body for the `AdaptiveNavShell` content area (`navigation.dart:244`) | — | `components/full-page-view` |
| 23 | Icon | **New** `PaymentIcon` | Build | Raw `Icon` with literal sizes in every file; the tone→icon map is written twice (§3.6) | `PaymentIcons` constants | `components/icon` |
| 24 | Img | **New** `PaymentImage` | Build | `KycCaptureGuide` `Image` has no `errorBuilder` (`capture_widgets.dart:260`) | — | `components/image` |
| 25 | Inline | **New** `PaymentInline` | Build | Replaces D16 (D33) | `PaymentSpan` | `components/inline` |
| 26 | LineChart | `PaymentLineChart` | In progress | `charts.dart:18`; same additions as BarChart | — | `components/line-chart` |
| 27 | Link | **New** `PaymentLink` | Extract | Five private `TextButton`s (§6.1) | — | `components/link` |
| 28 | List | **New** `PaymentList` + `PaymentListItem` (were `ActionTileGroup`, `ActionTile`) | Adopt | `interaction.dart:22, 145`; raw divider in the group (`:157`); adds `value`, `image`, `size`, `onAction` (D41) | ListItem → `PaymentListItem` | `components/list` (from `action-tile`) |
| 29 | Menu | **New** `PaymentMenu` (was `ActionMenu`) | Have | `interaction.dart:188`; adds groups and a custom trigger | MenuItem → `PaymentMenuItem` (was `ActionMenuEntry`); MenuGroup → `PaymentMenuGroup` | `components/menu` (from `action-menu`) |
| 30 | MeterChart | `PaymentMeterChart` | In progress | `charts.dart:255`; adds `onSegmentPressed`, `unit` | — | `components/meter-chart` |
| 31 | OnboardingView | **New** `PaymentOnboardingView` | Build | Composes `PaymentTaskList`; the example wraps `VerificationIntro` (`verification_widgets.dart:16`) | Tasks → `PaymentTaskListItem` | `components/onboarding-view` |
| 32 | OverviewPage | **New** `PaymentOverviewPage` | Build | Page layout; hosts `ChartModule` | PageModule → `PaymentPageModule` | `components/overview-page` |
| 33 | PropertyList | **New** `PaymentPropertyList` | Build | Today `PaymentSection` + `InfoRow` by convention (`primitives.dart:141, 650`) | PropertyListItem → `PaymentPropertyListItem` | `components/property-list` |
| 34 | Radio | `PaymentRadio<T>` | Adopt | `controls.dart:91`; private `_Radio` at `checkout.dart:393`; adds `errorText`, `required`, `hiddenElements` | — | `components/radio` |
| 35 | SearchField | **New** `PaymentSearchField<T>`; `PaymentTextField.search` stays the list filter | Extract | History search decoration (`transactions.dart:330-360`); Stripe's SearchField is a combobox (D37) | `PaymentSearchOption<T>` | `components/search-field` |
| 36 | Select | **New** `PaymentSelect<T>` | Build | — | Option → `PaymentSelectOption<T>` | `components/select` |
| 37 | SettingsView | **New** `PaymentSettingsView` | Build | — | — | `components/settings-view` |
| 38 | SignInView | **New** `PaymentSignInView` | Build | No credential inputs (D32) | — | `components/sign-in-view` |
| 39 | Sparkline | `PaymentSparkline` | In progress | `charts.dart:68`; adds `inspectable`, `series` | — | `components/sparkline` |
| 40 | Spinner | `PaymentSpinner` | Adopt | `primitives.dart:445`; raw indicator at `video.dart:299`; `size` becomes `PaymentSize`, adds `delay` | — | `components/spinner` |
| 41 | Switch | `PaymentSwitch` | Have | `controls.dart:162`; adds `errorText`, `required`, `hiddenElements`. Gains a real use in the settings example | — | `components/switch` |
| 42 | Table | **New** `PaymentTable` | Build | Static composition; collapses on phones (D30) | TableHead/Body/Footer → `head`, `rows`, `footer` slots; TableRow → `PaymentTableRow`; TableHeaderCell → `PaymentTableHeaderCell`; TableCell → `PaymentTableCell` | `components/table` |
| 43 | Tabs | `PaymentTabs` | Have | `controls.dart:333`; adds `size`, `fitted`, per-tab `disabled` | Tab → **New** `PaymentTab`; TabList → `PaymentTabs`; TabPanels/TabPanel → **New** `PaymentTabPanels` | `components/tabs` |
| 44 | TaskList | **New** `PaymentTaskList` | Build | — | TaskListItem → `PaymentTaskListItem`; status → `PaymentTaskStatus` | `components/task-list` |
| 45 | TextArea | **New** `PaymentTextArea` | Build | Built on `PaymentTextField` | — | `components/text-area` |
| 46 | TextField | **New** `PaymentTextField` | Extract | Four copies: `checkout.dart:102-137`, `transactions.dart:330-360`, `payment_extras.dart:562-590`, `verification_widgets.dart:234-282` | — | `components/text-field` |
| 47 | Toast | **New** `showPaymentToast` → `PaymentToastController` (was `showPaymentSnackBar`) | Have | `interaction.dart:326`; adds `pending`, `update`, `dismiss` (D38); ink restyle (D22) | — | `components/toast` |
| 48 | Tooltip | `PaymentTooltip` | Have | `controls.dart:450`; adds `placement`, `type`, `delay` (D40) | — | `components/tooltip` |

### Counts (48 Stripe entries)

| Status | Count | Entries |
| --- | --- | --- |
| Have | 10 | Accordion, Badge, Banner, Button, CurrencyField, Menu, Switch, Tabs, Toast, Tooltip |
| Adopt | 5 | Checkbox, Divider, List, Radio, Spinner |
| Extract | 4 | Chip, Link, SearchField, TextField |
| In progress | 4 | BarChart, LineChart, MeterChart, Sparkline |
| Build | 25 | Box, ButtonGroup, Code, ContextView, DataTable, DateField, DateRangePicker, DetailPage, DetailPagePropertyList, DetailPageTable, FocusView, FormFieldGroup, FullPageView, Icon, Img, Inline, OnboardingView, OverviewPage, PropertyList, Select, SettingsView, SignInView, Table, TaskList, TextArea |

### Kit-specific (no Stripe entry; the admission rule applies)

| Kit | Status | Evidence | Docs page |
| --- | --- | --- | --- |
| **New** `PaymentIconButton` | Extract (D18) | 10 `IconButton` sites, 3 treatments (§1) | `components/icon-button` |
| **New** `PaymentCopyButton` | Extract (D3) | `_CopyButton` at `payment_status.dart:152`; inline `IconButton` at `payment_receipt.dart:136` | `components/copy-button` |
| `showPaymentConfirmDialog` | Adopt (D23) | `interaction.dart:259`; own buttons at `:290-314` | `components/dialog` |
| `PaymentSheet`, `PaymentSheetHeader`, `showPaymentSheet`, `showPaymentSideSheet` | Have; the base of `PaymentFocusView` | `sheets.dart:14, 90, 145, 180` | `components/sheets` |
| `PaymentSection` | Have | `primitives.dart:650` | `components/section` |
| `AdaptiveNavShell`, `NavSidebar` | Have; the host of `PaymentFullPageView` | `navigation.dart:49, 244` | `components/navigation` |
| `PaymentStepIndicator` | Have | `payment_extras.dart:260` | `components/step-indicator` |
| `AmountText`, `InfoRow`, `MiddleEllipsisText`, `CountdownText`, `PrivacyMask` | Have | `primitives.dart:15, 141, 63, 858, 825` | one page each |
| `PaymentActionBar` | Have | `payment_extras.dart:18` | `components/action-bar` |
| `PaymentVideoPlayer`, `PaymentVideoController` | Have | `video.dart:97` | `components/media` |
| `StatusHeader`, `StatusBand`, `LoadingSkeleton`, `StateMessage` | Have | `primitives.dart:700, 761`; `interaction.dart:498, 573` | one page each |
| `ChartModule` | In progress | `charts.dart:349` | `patterns/chart-layout` |

### Internal foundations (not exported)

| Kit | Status | Evidence |
| --- | --- | --- |
| `PaymentType` | Internal → public, approved (D15, Q6) | `foundation/payment_type.dart`; not in `lib/flutter_ui_payment.dart` |
| `PaymentFocusRing`, `PaymentPressScale` | Internal (Q3) | `foundation/focus_ring.dart`, not exported |
| `ChartPainter`, `MeterPainter`, hatch painter | Internal | `charts/chart_painters.dart:9, 257`, `foundation/hatch.dart` |

**New shared types** (D29, D33, §9 rule 4): `PaymentSize` (`small`, `medium`, `large`), `PaymentWidth` (`fill`, `hug`; replaces the unimplemented `PaymentButtonWidth`), `PaymentSpace`, `PaymentRadius`, `PaymentTextRole`, `PaymentTextColor`, `PaymentFontWeight`, `PaymentIconSize`, `PaymentFieldPart` (`label`, `description`, `error`), `PaymentChartAxis`, `PaymentChartUnit`.

## 6. Component specs

### 6.1 Button family

The family has three members, each with one press rule:

| Member | Shape | Press | Status |
| --- | --- | --- | --- |
| `PaymentButton` | Labeled; `PaymentSize` 36 / 48 / 56 visual in a ≥ 48 dp box (D29) | No scale (pressed layer) | Have |
| **New** `PaymentIconButton` | 48×48 icon-only | 0.96 scale | Extract |
| **New** `PaymentLink` | Inline text | 0.96 scale | Extract |

Which one:

```
Is it the action that ends or advances the screen, or an alternative to it? → PaymentButton
Is it a single icon whose meaning is common (close, copy, more, clear, play)? → PaymentIconButton (tooltip required)
Is it inline with text, or opens something secondary (policy, "Edit", "Why this ad")? → PaymentLink
Is it a row in a list?                                                      → PaymentListItem (§6.3)
```

#### PaymentButton (`primitives.dart:262`)

**Use / not.**

- Use it for actions: pay, continue, retry, check status, share, remove.
- Not for navigation inside text. That is `PaymentLink`.
- Not for icon-only actions. That is `PaymentIconButton`.
- Not for list rows. That is `PaymentListItem`.

**Anatomy.**

| Part | Detail |
| --- | --- |
| Container | Fill, outline or none |
| Leading icon | Optional, 20 px, spacing 8 |
| Label | `heading` 15/20 w600, centered, wraps at large text |
| Busy indicator | `PaymentSpinner` 16 for small and 20 for medium/large in the label color. The label keeps its space (`:326-347`) |
| Focus ring | At the control radius |

**Variants** (`PaymentButtonVariant`, `:240-255`). These four, and nothing else exists:

| Variant | Container | Label / icon | Edge | Disabled | Use when | Not when |
| --- | --- | --- | --- | --- | --- | --- |
| `primary` (default) | `accent` | `onAccent` | none | `surfaceMuted` fill, `disabled` label | The one action that advances the screen (Pay, Continue, Check status) | A second action in the same view |
| `secondary` | none | `accent` | 1 px `border` (`disabled` when disabled) | `surfaceMuted` fill, `disabled` label and edge | An alternative to the primary (Change method, Share receipt, Retry in `StateMessage`) | Low-stakes dismissals |
| `quiet` | none | `accent` | none | `disabled` label | Low emphasis (Not now, Cancel, Contact support) | The only action on a screen |
| `destructive` | `danger.foreground` | `surface` | none | `surfaceMuted` fill, `disabled` label | Cannot be undone, usually the confirm step after `showPaymentConfirmDialog` | The pay button; anything reversible |

Hierarchy:

```
Does it advance or complete the screen's job?                 → primary (one per view or sheet)
Does it destroy something that cannot be undone?              → destructive (label names the object)
Is it an equal alternative the user may need?                 → secondary
Default                                                       → quiet
```

**Stripe → kit.**

| Stripe prop | Kit |
| --- | --- |
| `type`: primary / secondary / destructive | `variant`: `primary`, `secondary`, `destructive`; plus the kit-specific `quiet` (kept: four call sites) |
| `size`: small / medium / large | **New** `size: PaymentSize` (D29) |
| `width`, `alignX` | **New** `width: PaymentWidth.fill / .hug`; alignment is the parent's job |
| `pending` | `busy` (exists), or a `Future` from `onPressed` |
| `disabled` | `onPressed: null` |
| `onPress` | `onPressed` |
| `href`, `target` | Not mirrored. The host navigates in `onPressed`. An external destination is a `PaymentLink(external: true)` |
| Icon inside `children` | `icon` (leading) |

**Sizes** (**New** `size: PaymentSize`, D29; supersedes D17 and Q7). The size changes only the drawn container. The layout box, and so the hit area, is never below 48×48 dp.

| `PaymentSize` | Visual height | Side padding | Label | Icon | Use when |
| --- | --- | --- | --- | --- | --- |
| `small` | 36 (inside a 48 dp box) | 12 | `heading` | `PaymentIconSize.small` (16) | Inside a module header, a table row, a chip row; never the screen's main action |
| `medium` (default) | 48 (today's look, `:350`) | Material default (24; quiet 12), today's look | `heading` | 20 | Everything else |
| `large` | 56 | 24 | `heading` | 20 | The one primary action of a full-screen view on wide layouts (sign-in, onboarding) |

- **How B5 is preserved.** A `small` button lays out at 48 dp tall and at least 48 dp wide. The 36 dp container is centered inside it, as with Material's `MaterialTapTargetSize.padded`. A tap anywhere in the 48 dp box activates it, and the focus ring follows the visual container. In a row, two `small` buttons sit 8 dp apart visually, while their boxes still never overlap.
- The label role is the same at every size, so B4 (200%) behaves the same way: the label wraps and the container grows.
- **Width.** Today the button always fills its parent (`SizedBox(width: double.infinity)`, `:430-433`).
  - Three call sites fight that. `PaymentActionBar` wraps it in `IntrinsicWidth` with min 112 and max 240 (`payment_extras.dart:120-127`). `StateMessage` caps it at `maxWidth: 280` (`interaction.dart:633-634`). The dialog avoids `PaymentButton` entirely.
  - **New** `width: PaymentWidth.fill | PaymentWidth.hug`, default `fill`. `hug` sizes the button to its label, with min width 112. The label wraps rather than truncates.

**States.**

| State | Behavior | Source |
| --- | --- | --- |
| default | As the variant table | |
| hovered / pressed | Material state layer darkens the fill; **no scale at any width** | `:423-426` |
| focused | Neutral ring; Material focus fill removed | `:432`, `focus_ring.dart:32` |
| disabled | `onPressed: null`; every variant uses `disabled` | `:309, 361-415` |
| busy | `onPressed` returned a `Future` or `busy: true`. Further taps are ignored, the spinner shows, and the button is a live region whose value is `busyLabel` (default `working`) | `:287-302, 427-429` |

- The disabled reason is not part of the button. Put a caption under it, as `VerificationIntro` does (`verification_widgets.dart:131-135`).
- **Not added:** a `disabledReason` parameter. There is one call site, so it fails §9 rule 1. Revisit at a second use.
- **No error state.** Errors belong to a `PaymentBanner` or the field.

**Icon.**

- Leading only (`icon`, `:280, 319-322`). Use it when the icon adds meaning (delete, download), not on every button.
- **No trailing icon.** An external destination is a `PaymentLink(external: true)`.

**Groups.** These rules are now enforced by **New** `PaymentButtonGroup` (§6.12; D6 superseded):

- One `primary` per view or sheet.
- Stack vertically, full width, `spacing` (8) apart, in domain order: primary first, quiet last (`payment_status.dart:400-417`).
- `destructive` never sits next to `primary`. It appears alone or in a confirm dialog.
- In a confirmation (D45, D161): on phones, a bottom sheet with the primary or destructive confirm on top and an outlined Cancel below, both full width; at ≥ 600 dp, a centred dialog with one row of equal-width buttons, Cancel first and confirm trailing. The layout never depends on label length.

**Content.**

- Verb + object, sentence case, no end punctuation: "Pay Rp102.500", "Remove card".
- Put the amount in the pay button, formatted with `MoneyFormat`.

**A11y.**

- B5: 48 dp. B7: button role, enabled, busy value. B8: the ring.
- Color is never the only signal: the destructive label must name what is destroyed.

**Gap → API change.**

- (1) **New** `PaymentWidth`. The dialog uses it (D23). `PaymentActionBar` takes a host `action: Widget` (`payment_extras.dart:18-30`), so it cannot make that widget hug. The bar keeps its 112–240 constraint and `IntrinsicWidth` wrapper for compatibility, and its docs tell hosts to pass `width: PaymentWidth.hug`.
- (2) **New** `bool autofocus = false`. The dialog needs it to keep focusing the safe choice first (`interaction.dart:291, 302`; decisions.md, "Destructive confirmations put initial focus on the safe choice").
- (3) `StateMessage` keeps `fill` inside its 280 cap. *Superseded in UI review P2 (#61-5, D59): the action hugs its label with no cap.*
- (4) **New** `PaymentSize size = PaymentSize.medium`. `medium` is today's look, so no call site changes.

#### PaymentIconButton (**New**, D18)

- **Use / not.**
  - Use for a single common action: close, dismiss, copy, more, clear, menu, play.
  - Not when the action needs words to be understood. Use `PaymentLink` or `PaymentButton` then.
- **Anatomy.** A 48×48 target; a 20 px icon (not scaled with text); a circular focus ring (radius 24); a required `tooltip`, which is also the semantic label.
- **Variants:** **New** `PaymentIconButtonVariant`. Nothing else exists.

  | Variant | Icon color | Use when | Where today |
  | --- | --- | --- | --- |
  | `neutral` (default) | `textSecondary` | Close, dismiss, clear, remove, more, menu, video controls | Matches today: `sheets.dart:73`, `promo.dart:165`, `payment_extras.dart:516`. Recolored (visible change, listed in Risks): `ActionMenu` and the search clear button use the Material default icon color (`interaction.dart:222`, `transactions.dart:342`); the nav menu uses the app-bar foreground (`navigation.dart:309`); video controls use `textPrimary` (`video.dart:339`) |
  | `accent` | `accent` | The icon is the main affordance of a value (copy) | `payment_status.dart:182`, `payment_receipt.dart:148` |

- **States:**
  - default; pressed (0.96 scale); focused (ring); disabled (`onPressed: null`, icon `disabled`).
  - No busy state. `PaymentCopyButton` owns its own pending, copied and failed states.
- **Gap.** Migrate all 10 sites. Three of them gain the focus ring they lack today (B8): `transactions.dart:340`, `payment_extras.dart:512`, `navigation.dart:307`.
  - `navigation.dart:307` is an `AppBar.leading` that keeps its `focusNode`, so the API takes an optional `focusNode`.

```dart
PaymentIconButton({
  Key? key,
  required IconData icon,
  required String tooltip,                 // spoken label; never empty
  required VoidCallback? onPressed,
  PaymentIconButtonVariant variant = PaymentIconButtonVariant.neutral,
  FocusNode? focusNode,
})
```

#### PaymentLink (**New**, D11)

- **Use / not.**
  - Use inline or beside a section title: "Read the privacy policy", "Edit", "Why am I seeing this?", "Retry".
  - Not for the screen's main action.
- **Anatomy:** a label (`heading`, or `caption` when muted); an optional trailing `open_in_new` 20 px when `external`; a 48 dp target; the ring; the 0.96 press.
- **Variants:** **New** `PaymentLinkVariant`, mirroring Stripe's `type` (it replaces the unimplemented `PaymentLinkEmphasis`). Nothing else exists.

  | Value (Stripe) | Style | Use when | Where today |
  | --- | --- | --- | --- |
  | `primary` (default) | `heading` in `accent` | An action the user is likely to take | `verification_widgets.dart:100, 537`, `promo.dart:210`, `video.dart:386` |
  | `secondary` | `caption` in `textSecondary`, underlined | Disclosure next to content | `promo.dart:104` |

  Plus `external: bool` (Stripe `external`). It adds the trailing icon and the `opensExternally` hint. Stripe's `href`, `target` and `rel` become the host's `onPressed`. Stripe's `width` is not mirrored, because a link hugs its label.

- **States:** default, pressed, focused, disabled (Stripe `disabled` → `onPressed: null`).
- **Gap.** Five private `TextButton`s; two lack the ring (`verification_widgets.dart:100`, `video.dart:386`).

### 6.2 Text

~~D16, no `PaymentText` widget~~ Superseded by D33: Stripe's Inline ships as **New** `PaymentInline` (§6.10). Text is consumed in two ways:

- **`PaymentInline`** for any text that needs a role, color or weight token. This is the Stripe-parity text component.
- **Styles** (`PaymentType.of(context).caption`, D15) when a host builds its own widget.

The text components with behavior stay:

| Component | Behavior that justifies a widget |
| --- | --- |
| `AmountText` | Formats `Money`, speaks it, clamps and scales down instead of clipping |
| `MiddleEllipsisText` | Keeps both ends of an ID or file name, speaks the full text |
| `CountdownText` | Host clock, tabular, spoken remaining time, single elapsed callback |

#### AmountText (`primitives.dart:15`)

- **Use / not.** Use for every displayed `Money`. Not for amounts the user types (that is `PaymentCurrencyField`) or axis labels (`MoneyFormat.compact`).
- **Anatomy:** one line, tabular, end-aligned, with a semantics label of `spoken(money)`.
- **Variants today:** `emphasis: bool` (`display`), otherwise `label` tabular, plus a free `style`. Call sites pass five looks:

| Look | Call sites | **New** `AmountTextVariant` |
| --- | --- | --- |
| 13 caption | Meter legend `charts.dart:323-325` | `caption` |
| 15 regular | Row amounts `checkout.dart:198, 204`, `payment_receipt.dart:111` | `row` (default) |
| 15 w600 | Total rows `payment_status.dart:80-82`, `checkout.dart:210-212`, `payment_receipt.dart:116-118` | `total` |
| 20 `amountLarge` | Action bar `payment_extras.dart:79`, balance `:369`, chart headline `charts.dart:432` | `large` |
| 32 `display` | `emphasis: true` ×4 (`checkout.dart:178`, `payment_status.dart:363`, `payment_receipt.dart:101`, `transactions.dart:413`) | `display` |

- **States** are expressed through `style` color and decoration only:
  - Muted (`textSecondary`): any amount whose money has not moved.
  - Struck: failed or canceled only, never refunded (`transactions.dart:118-138`).
- **Gap → API.**
  - **New** `variant` parameter. Deprecate `emphasis` in favor of `variant: AmountTextVariant.display`.
  - `style` is documented as color and decoration only. **Amended by D147:** it may also set a size between roles, such as a 17/24 price.

#### CountdownText, MiddleEllipsisText

| Component | Variants | States | Gap |
| --- | --- | --- | --- |
| `CountdownText` (`primitives.dart:858`) | none (style override) | running, elapsed (calls `onElapsed` once) | Uses a literal `TextStyle()` base (`:949`). Default it to `label.tabular` |
| `MiddleEllipsisText` (`primitives.dart:63`) | `textAlign` only | fits, elided (full text spoken) | none |

### 6.3 List family ("List and its variants")

**One anatomy, several classes.** The rows already share one layout:

| Shared metric | Value |
| --- | --- |
| Minimum height | 48 dp |
| Vertical padding | `spacing * 1.5` |
| Leading slot | 20 wide, centered on the first line |
| Leading → text gap | `spacing * 1.5` |
| Title | `label` |
| Detail line | `caption` |
| Trailing | Centered on the first line |
| Side padding | None, so rows align with section titles (decisions.md) |
| Focus ring | Radius 0 |
| Press | Material pressed layer, no scale |

Where it appears: `ActionTile` (`interaction.dart:71-131`, → **New** `PaymentListItem`), `_ControlRow` (`controls.dart:240-323`), and the shells of `TransactionListItem` (`transactions.dart:155-163`) and `ExpandableSection` (→ **New** `PaymentAccordionItem`).

The family members stay separate classes because their **semantics differ** (button, checked, toggled, read-only). One class with a mode enum would give one widget four semantics contracts. This part of D19 is kept.

**Stripe → kit** (D41; supersedes D19's refusals and Q8):

| Stripe | Kit |
| --- | --- |
| `List` | **New** `PaymentList` (was `ActionTileGroup`); full-bleed hairlines between rows |
| `List.onAction(id)` | `PaymentList.onAction: ValueChanged<String>?`; each item's `id` is passed. An item's own `onPressed` wins |
| `ListItem.title` / `secondaryTitle` | `title` / `secondaryTitle` (was `subtitle`) |
| `ListItem.value` | **New** `value: Widget?`, end-aligned on the first line; typically `AmountText` or `PaymentInline` |
| `ListItem.icon` / `image` | `icon: IconData?` / **New** `image: PaymentImage?` (40×40, radius `control`); `image` overrides `icon`, as in Stripe |
| `ListItem.size`: default / large | **New** `size: PaymentListItemSize.standard / .large` |
| `ListItem.id` | `id: String?` |
| kit-only | `destructive`, `disabledReason`, `trailing` (kept) |

| Member | Class | Semantics | Leading | Trailing | Use when |
| --- | --- | --- | --- | --- | --- |
| Navigation row | `PaymentListItem(onPressed)` | button | Icon or image (optional) | Chevron, default when tappable and no `trailing` (`interaction.dart:117-131`) | Opens a screen or sheet |
| Value row | `PaymentListItem(value: …)` | button, or read-only when there is no `onPressed` | Icon or image | `value` | A settings row showing its current value; a merchant with its amount |
| Action row | `PaymentListItem(onPressed, trailing: …)` | button | Icon | Host widget; keeps its own size | Runs something; trailing is a 48 dp control |
| Destructive row | `PaymentListItem(destructive: true)` | button | Danger icon | Chevron | Irreversible; confirm with a dialog first |
| Disabled row | `PaymentListItem(onPressed: null, disabledReason:)` | button, disabled | Muted icon | none | Visible but unavailable; the reason replaces `secondaryTitle` |
| Toggle row | `PaymentSwitch` | toggled | none | Switch at the end (gap 16) | Takes effect immediately |
| Multi-select row | `PaymentCheckbox` | checked | Box mark | none | Consent, opt-in; applied by a button |
| Single-select row | `PaymentRadio<T>` | checked, mutually exclusive | Ring mark | none | 2 to about 5 options, all visible |
| Property row | `InfoRow` / `PaymentPropertyListItem` | read-only, merged | none | Value; optional `trailing` action (copy) | Label/value facts (§6.12) |

Which row:

```
Can the user act on the row?
 ├── No  → PaymentPropertyList (label/value facts) or PaymentListItem without onPressed (a titled item with a value)
 └── Yes
      ├── Does it change a setting immediately?      → PaymentSwitch
      ├── Is it one of several exclusive options?    → PaymentRadio (≤ ~5) / PaymentSelect (more)
      ├── Is it an agree/opt-in applied later?       → PaymentCheckbox
      └── Default (opens or runs something)          → PaymentListItem
```

**Variants.** `PaymentListItem`: `size`, `value`, `icon` or `image`, `destructive`, `disabledReason`, `trailing`. Nothing else exists.

- **Still refused:** embedding a switch, checkbox or radio in `value` or `trailing`. That creates two tap targets and two semantics nodes. Stripe lists the same restriction ("Unsupported components").
- `ActionTile` and `ActionTileGroup` stay as `@Deprecated` wrappers for one minor release (D34), because `onTap` and `subtitle` were renamed.

**Size** (Stripe `size`). There is still no compact density, because Stripe has none and it would break B5.

| **New** `PaymentListItemSize` | Min height | Title | Leading | Use when |
| --- | --- | --- | --- | --- |
| `standard` (default) | 48, padding 12 | `label` | 20 icon | Settings, actions, menus of rows |
| `large` | 64, padding 12 | `heading` | 40 image or 20 icon | Rows with an image or a two-line identity (bank, merchant) |

**Grouping.**

- `PaymentList` puts a full-bleed 1 px `outline` hairline between rows and no box around them, like `ActionTileGroup` today (`interaction.dart:145`).
- **Inset dividers are refused.** The rows have no side padding, and icons are optional per group, so an inset would align to nothing consistent.
- The group currently draws a raw `Divider` (`:157`). Adopt `PaymentDivider()`.

**Icon rule.** Give every row in a group an icon, or none, so the titles align.

**Property list.** **New** `PaymentPropertyList` (§6.12) wraps `PaymentSection` and `InfoRow` (D5 superseded). Its rows are `InfoRow` (`primitives.dart:141`), whose variants are:

| Variant (by parameter) | Rendering | Use when |
| --- | --- | --- |
| default (`valueText`) | Label `label` in `textSecondary`, value `label` in `textPrimary`, end-aligned, ≤ 60% width | Facts |
| `emphasis: true` | Label in `heading` | The Total row |
| amount (`value: AmountText`) | Keeps natural width | Money; amounts never squeeze |
| reference (`value: MiddleEllipsisText(style: label.reference)`) | Monospace, middle-elided | IDs, file names (`transactions.dart:451`, `payment_status.dart:420`) |
| selectable reference (`value: SelectableText`) | Monospace, selectable | VA number and receipt ID, where the user copies by hand (`payment_receipt.dart:126`) |
| with action (`trailing:`) | 48 dp action centered on the first line | Copy (D3) |
| `caption:` | `caption` under the label | Qualifier ("incl. tax") |

- **Large text:** the value wraps under the label only if they do not fit (`:186-200`).
- **Masking is not an `InfoRow` variant.** `VerificationReview` masks NIK values marked `maskInReview` before it passes `valueText` (`verification_widgets.dart:570`). Masking stays a pattern rule, so the row never receives the full value.

**How `TransactionListItem` is built** (Tier 2, `transactions.dart:103`). It is the row shell plus:

- title: `heading`, 2 lines;
- `AmountText` in the `row` variant, muted unless settled, struck if failed or canceled;
- meta: `caption`, merchant · date, 2 lines;
- `PaymentBadge` tags in a `Wrap`.

It is not a `PaymentListItem`, because its layout (an amount column and tags) is history-specific. The **New** internal helper `_RowShell` (Phase 2) gives `PaymentListItem`, `_ControlRow` and `TransactionListItem` one implementation of the shared metrics, so the family cannot drift.

### 6.4 Feedback

| Component | Use / not | Variants (closed; Stripe → kit) | States | Tokens | Gap → change |
| --- | --- | --- | --- | --- | --- |
| **New** `PaymentBadge` (was `StatusBadge`, `primitives.dart:503`) | Read-only state of an item / not for messages (Banner) or actions | `tone`: neutral→`neutral`, info→`info`, positive→`success`, negative→`danger`, warning→`warning`. **urgent → New `PaymentBadge.urgent(label)`**: solid `danger.foreground` fill, `surface` text, `error_outline` icon (D38). Pending and unknown share `warning` and differ by icon and word (`transactions.dart:81, 84`) | static | Fill `tone.container` (urgent: `danger.foreground`), radius `tag`, padding 8/4, icon `PaymentIconSize.xsmall`, `tag` text | D20: optional `icon` with the §3.6 tone default; icon scales to 1.6×. Rename with alias (D34) |
| **New** `PaymentBanner` (was `NoticeBanner`, `:548`) | Persistent inline message about a problem or required step / not the normal path, not transient feedback (Toast) | `tone`: default→`neutral` or `info`, caution→`warning`, critical→`danger`; `success` is kit-only. `title`, `message` (Stripe `description`), `actions`, **New** `onDismiss`, `announce` | static; announced when `announce`; dismissed (the host removes it) | Fill `tone.container`, radius `control`, padding 12, title `heading` in `tone.foreground`, message `bodyFor`, icon 20 (1.6×); dismiss is a `PaymentIconButton` (`close`, "Hide banner"). D48a anatomy (UI review P2): icon and close centred on the title's first line, one text column for title, message and actions (4, then 8), close target overlapping the padding | D21 in part superseded: `onDismiss` reports intent; the kit never hides the banner itself. Rule: no `onDismiss` on a `danger` banner that blocks the flow, nor on a changed-amount banner while the payment is open; that banner states old → new (D48). `actions`: at most one `hug` secondary `PaymentButton` (drawn small) plus one `PaymentLink` (asserted, D48a) |
| Toast: **New** `showPaymentToast` → `PaymentToastController` (was `showPaymentSnackBar`, `interaction.dart:326`) | Short outcome of an action the user just took ("Copied", "Refund requested") / not blocking errors (Banner) | Stripe `type`: success→`tone: success`, caution→`tone: warning`, none→`neutral`; **pending → New `pending: true`** (small spinner instead of the icon, no timeout). `actionLabel` + `onAction` | shown; updated (`update(message, {tone, pending})`); dismissed (`dismiss()`); auto-hides after 4 s, or 6 s with an action, never while pending. With `MediaQuery.accessibleNavigation`, a toast with an action waits for the user (Flutter `SnackBar` behavior) | D22 ink: fill `textPrimary`, text and icon `surface`, `label`, radius `control` | Stripe's 30-character limit is a content rule, not an assert, because Indonesian runs longer (B10). `showPaymentSnackBar` stays as a deprecated wrapper (D34) |
| `StatusHeader` / `StatusBand` (`:700, 761`) | Top of a status screen / not inside lists | `tone` ×5 × `hatched` (unknown outcome) | static | Band 6 px, radius 3, `tone.foreground`; title `heading` in tone; icon 20 (1.6×) | none |
| `StateMessage` (`interaction.dart:573`) | Replaces a list or module that is empty, has no matches, or failed / not page-level errors with no content (host) | By content and tone, see below | static; `danger` announces | Icon `textSecondary` 20 (1.6×), title `heading`, message `bodyFor` in `textSecondary`, action secondary `hug` `PaymentButton` (UI review P2) | Dartdoc says `major` (32) padding; the code uses 16 (§3.3) |
| `LoadingSkeleton` (`:498`) | Content loading into a known shape / not an action running (busy button) or an unknown wait (Spinner) | `rows`, `leading`. Shapes: list row and text block. **New** `table` shape (header bar + rows) for the table components' `pending` state | static (no shimmer) | `surfaceMuted`, radius `tag`, bars 14/10 | `table` shape is needed by §6.12 |
| `PaymentSpinner` (`primitives.dart:445`) | Unknown-length wait with no shape / not inside a button (use `busy`) | Stripe `size` → **New** `size: PaymentSize`: `small` 16 (chips, small buttons, a pending toast), `medium` 20 (default, inline), `large` 32 (standalone block). Stripe `delay` → **New** `delay: Duration` (default zero): the spinner stays invisible until the delay passes, so fast waits do not flash | waiting (delay), spinning; still hourglass under reduced motion | `textSecondary` default; stroke 12% of size | `double size` → `PaymentSize` (unreleased #1; no deprecation). The delay is one `Timer`, canceled on dispose; it never polls (B11). Adopt in `video.dart:299` |

**StateMessage variants.** These are by content. There is no enum, and nothing else exists:

| Case | Tone | Icon | Action | Example |
| --- | --- | --- | --- | --- |
| Empty | `neutral` | Domain icon | none, or a create action (tables, D43) | History empty `transactions.dart:310` |
| No results | `neutral` | `search_off` | none (clear search is in the field) | `transactions.dart:300` |
| Primary content failed | `danger` (announced) | `cloud_off_outlined` | Retry | History load `transactions.dart:290-291` |
| Secondary module failed | `warning` | `cloud_off_outlined` | Retry | Chart `charts.dart:403-404`, promo `promo.dart:373-374`, a page module (§6.14) |

- The different error tones are a rule, not drift (D25). `danger` is for the screen's main content. `warning` is for a module the user can ignore.
- Offline is not a separate variant. The host maps `HostErrorCategory.network` to copy.

**Which badge.** Did it already happen and fail? → `danger`. Must the user act now, or the payment or verification cannot continue? → `PaymentBadge.urgent` ("Action required"). Waiting on someone else? → `warning`. Default → `neutral`.

### 6.5 Forms

All fields take `size: PaymentSize` (D29). CurrencyField is the exception to the following visual-height table: medium retains its existing amountLarge layout, small subtracts 8 dp and large adds 8 dp. Description and limit helpers add their natural height. The visual heights are 40, 48 (default, today's look) and 56. The layout box is ≥ 48 dp at every size, and the input text stays `input` 16/24 at every size, which avoids iOS zoom. Stripe's `hiddenElements` becomes `hiddenElements: Set<PaymentFieldPart>`: a hidden part is not drawn but stays in semantics. `error` becomes `errorText`, and `invalid` is `errorText != null`.

| Component | Variants (closed; Stripe → kit) | States | Tokens | Gap → change |
| --- | --- | --- | --- | --- |
| `PaymentCheckbox` (`controls.dart:13`) | `description`, `disabledReason` (kit); **New** `indeterminate` (Stripe; mixed mark, spoken "mixed"; a tap sets checked), `errorText`, `required`, `hiddenElements` | unchecked, checked, indeterminate, error, disabled + reason, focused | Checked and indeterminate fill `accent`, mark `onAccent`; unchecked edge 2 px `border`; error icon + caption + unchecked/off edge `danger.foreground` | Adopt in `verification_widgets.dart:111`, `checkout.dart:492`. "No tristate" superseded; first use: the select-all header of `PaymentDataTable` |
| `PaymentRadio<T>` (`:91`) | same slots; **New** `errorText`, `required`, `hiddenElements` | unselected, selected, error, disabled + reason | as today | Adopt its mark in `PaymentMethodPicker` (D12) |
| `PaymentSwitch` (`:162`) | same slots; **New** `errorText`, `required`, `hiddenElements` | off, on (thumb check), error, disabled + reason | as today | Real use: `PaymentSettingsView` example (Q2) |
| **New** `PaymentTextField` (D1) | `size: PaymentSize`; **New** `type: PaymentTextFieldType` (`text`, `number`, `tel`, `url`, `email`, `search`), which sets keyboard, autofill and autocorrect. **No `password`** (D1a, the one refused Stripe value); `label`, `hint` (Stripe `placeholder`), `description` (was `helper`), `errorText`, `required` (spoken, plus an "(optional)" mark on optional fields when a group mixes them), `hiddenElements`, `width: PaymentWidth`, `readOnly`, `enabled`; kit `reference: bool`; named constructor `.search` (list filter, D2 kept) | empty, filled, focused (2 px `accent`), error, description (tone), read-only, disabled | Text `input`; label `label` in `textSecondary`; edge `border`; radius `control` | Sketch in §11 Phase 3A. The unimplemented `PaymentTextFieldSize.body/.amount` is dropped; the amount look is internal to `PaymentCurrencyField` |
| **New** `PaymentCurrencyField` (was `AmountInput`, `checkout.dart:19`) | `size`, `description`, `errorText`, `hiddenElements`; `currency` (kept); **New** `currencies: List<String>?` (Stripe `currencyAllowlist`, host-owned) + `onCurrencyChanged`, which adds a currency `PaymentSelect` before the amount; **New** `padFractionDigits` (Stripe `padAllFractionDigits`). Stripe `fractionDigitOffset` is refused (D28): `Money` is integer minor units | as text field + parse issues (`AmountIssue`) | `amountLarge`, clamped 1.6× | Rebuilt on `PaymentTextField`; `AmountInput` stays a deprecated typedef (D34) |
| **New** `PaymentCopyButton` (D3) | none (built on `PaymentIconButton` `accent`) | idle, pending (single call), copied (check + live "Copied"), failed (words under the icon) | Feedback `tag` in `success`/`danger` foreground | Sketch in §11 Phase 3B |

Which text-field variant:

| Variant | Use when |
| --- | --- |
| `.search` | Filtering a visible list (history) |
| `PaymentSearchField` (§6.11) | Picking one or more values from a long list |
| `PaymentCurrencyField` | Money entry |
| `type: number / tel / email / url` | That kind of value; sets the keyboard |
| `reference: true` | Codes people type digit by digit (promo code) |
| `PaymentTextArea` (§6.11) | More than one line of free text |
| default | Everything else |

There is no password, PIN or OTP variant (D1a).

### 6.6 Navigation and disclosure

| Component | Variants (Stripe → kit) | States | Tokens | Gap |
| --- | --- | --- | --- | --- |
| `PaymentTabs` (`controls.dart:333`) = Stripe TabList | **New** `tabs: List<PaymentTab>` (`label`, `disabledReason`; Stripe Tab `disabled`) replaces `labels` (unreleased #1); `size: PaymentSize` (label `caption` / `label` / `heading`, padding 8 / 12 / 16; target always ≥ 48); **New** `fitted: bool` (equal widths across the bar; default false = hug and scroll, as today); `selectedIndex` + `onSelected` (Stripe `selectedKey` + `onSelectionChange`) | unselected (`textSecondary`), selected (`accent` + 2 px underline, same weight), disabled, pressed (0.96), focused | `label`, padding 12 | **New** `PaymentTabPanels(selectedIndex, children)` = Stripe TabPanels/TabPanel: keeps each panel's state; hidden panels are offstage and not focusable |
| **New** `PaymentMenu` (was `ActionMenu`, `interaction.dart:188`) | **New** `entries: List<PaymentMenuEntry>` with **New** `PaymentMenuItem` (was `ActionMenuEntry`: `label`, `icon`, `onSelected`, `destructive`; **New** `id`) and **New** `PaymentMenuGroup(title, items)`; **New** `trigger` (a `PaymentButton` or `PaymentIconButton`; default `more_vert` icon button); **New** `onAction: ValueChanged<String>?` (Stripe `onAction(key)`) | closed, open (instant) | Floating surface (§3.5); entries `label` 48 dp min, 160 min width; group title `caption`, hairline between groups; panel 16 dp from the window edges, icon column reserved when any item has an icon. Below 600 dp: a bottom action sheet with full-width 48 dp rows, destructive items last after a divider and a full-width quiet Cancel; selection dispatches after the sheet closes (D55) | Trigger becomes `PaymentIconButton`. Disabled item = `onSelected: null` (Stripe `disabled`) |
| **New** `PaymentAccordion` + `PaymentAccordionItem` (was `ExpandableSection`, `:365`) | Item: `title`, `subtitle`, `initiallyExpanded` (Stripe `defaultOpen`), `onExpandedChanged` (Stripe `onChange`), controlled `expanded`; **New** `media` (a `PaymentIcon` or 40×40 `PaymentImage`; replaces `leading`, which is deprecated); **New** `actions` (≤ 2 `PaymentLink` or `small` `PaymentButton`; more go in a `PaymentMenu`). `PaymentAccordion(children)` = hairlines between items | collapsed, expanded (chevron 150 ms, size 220/150 ms) | `heading` title, ruled bottom | Never holds fees (PRD §8). Disabled items keep their content readable and disable only `actions` (Stripe guidance) |
| `PaymentStepIndicator` (`payment_extras.dart:260`) | none | per step: reached or upcoming; spoken "step n of m" | — | Own docs page |
| `AdaptiveNavShell` / `NavSidebar` (`navigation.dart:244, 49`) | Wide (sidebar) or narrow (drawer) by width | selected, disabled + reason | — | Menu button becomes `PaymentIconButton` with `focusNode`; hosts `PaymentFullPageView` (§6.13) |

### 6.7 Content and layout

| Component | Variants | Rules |
| --- | --- | --- |
| `PaymentDivider` (`primitives.dart:487`) | Stripe Divider has no props. Kit `height`: **1** (between rows), **16** (inside a section), **24** (between sections). Thickness 1, color `outline`, full bleed. Nothing else | Decorative, so screen readers skip it |
| `PaymentSection` (`:650`) | `title?`, `trailing?` (an "Edit" `PaymentLink`) | Flat only; title `heading` with header semantics. Boxed surfaces are `PaymentBox` (§6.10) |
| `PaymentTooltip` (`controls.dart:450`) | **New** `placement: PaymentTooltipPlacement` (`side`: top, bottom, start, end × `align`: center, start, end), the 12 Stripe placements; flips when it does not fit. **New** `type: PaymentTooltipType.label / .description`: `label` names the trigger (it becomes the trigger's semantic label), `description` adds detail (a semantic hint). **New** `delay: Duration` (Stripe `delay`, default 500 ms) | Built on `OverlayPortal` from the SDK, because Flutter's `Tooltip` places only above or below (D40). Ink fill `textPrimary`, `caption` in `surface`, radius `control`. No interactive content inside (Stripe rule). Never the only place for a fee or error. Opens on tap as well as hover, long press and focus; **New** `trigger: (toggle, focusNode)` builder for interactive triggers such as an info `PaymentIconButton`; `child` becomes nullable (D49, UI review P2) |
| `PrivacyMask` (`primitives.dart:825`) | `obscured` on/off | `surface` cover, `lock_outline` at the largest kit icon size (up to `xlarge`) that keeps 16 dp from the cover's edges (#61-6), spoken "content hidden" |
| `PaymentActionBar` (`payment_extras.dart:18`) | With or without `total`; `updating` | Ruled top, total `amountLarge` clamped 1.6×; hosts pass a `hug` button; the bar keeps its 112–240 wrapper; stacks at large text |
| `PaymentVideoPlayer` (`video.dart:97`) | none | Scrim exceptions documented (§3.0); controls become `PaymentIconButton`/`PaymentLink`; loading uses `PaymentSpinner(size: PaymentSize.large, color: Colors.white)` on the black picture area (`video.dart:365`) |

### 6.8 Overlays

| Component | Variants (closed) | States | Tokens | Gap |
| --- | --- | --- | --- | --- |
| Sheet: `showPaymentSheet`, `showPaymentSideSheet`, `PaymentSheet`, `PaymentSheetHeader` | **Placement:** bottom (content height or requested height, drag handle) or side (end edge, ≤ 420 or 88% width). **Body:** wrapped content or a caller-owned scrollable (D141). **Header:** with or without close. **Footer:** optional, ruled | open, closing, not dismissible | `surface`, top radius 12, elevation 0, 280/200 ms `drawer`, title `title` centred on the 48 dp close button's line at every text scale (#61-7) | Close becomes `PaymentIconButton`. The base of `PaymentFocusView` (§6.13), which adds Stripe's size and close confirmation |
| Dialog: `showPaymentConfirmDialog` (`interaction.dart:259`) | `destructive: bool` | open, resolved true/false | `surface`, radius `sheet`, title `title`, message `bodyFor` in `textSecondary`; below 600 dp a bottom confirm sheet with full-width stacked actions, at ≥ 600 dp a dialog ≤ 400 dp wide with one equal-width row; 16 dp inset (D45) | D23: actions become two `hug` `PaymentButton`s (2B), then a `PaymentButtonGroup` (4C), then full-width stacked or equal-width (D45, UI review P2). Also serves `PaymentFocusView.confirmClose` |

### 6.9 Charts (PR #4)

`PaymentLineChart`, `PaymentBarChart` and `PaymentSparkline` expose optional `ValueChanged<int?>? onSelectionChanged` (D73, #104). The index addresses `points` or the named series' shared periods. Tap, drag (line/bar) or hover notifies once per changed selection; returning to rest reports null. New periods or a build-time index clamp reset silently. Repeated events within a period do not rebuild. Hosts can play a selection haptic from this callback; the kit plays none (B11). `PaymentMeterChart.onSegmentPressed` is unchanged. On touch, lifting or cancelling a drag returns line and bar charts to rest (D79).

**Stripe → kit** (D39). These are unreleased, so they change without deprecation.

| Stripe prop | Kit |
| --- | --- |
| `data`, `x`, `y` | `points: List<ChartPoint>` (host-owned label and `Money`; the kit computes no totals) |
| `axis`: x / y / both / none | **New** `axis: PaymentChartAxis` (default `both`) |
| `grid`: x / y / both / none | **New** `grid: PaymentChartAxis` (default `y`) |
| `legend` | **New** `showLegend` (line and bar, when there is more than one series); Meter `legendEnabled` → `showLegend` (exists) |
| `tooltip` | `inspectable` (exists on line and bar; **New** on sparkline) |
| `color`, `z` (series) | **New** `series: List<PaymentChartSeries>`, at most 3 (2 on sparkline). Series differ by the accent→surface ramp **and** a dash pattern, never by status tone (decisions.md, charts). The first use is "this month vs last month" in the spending overview |
| `format`, `tickFormat`; Meter `unitFormat` | **New** `unit: PaymentChartUnit` (`money`, `percent`, `number`). `money` (default) reads `ChartPoint.value`; `percent` and `number` read **New** `ChartPoint.measure` (a host-computed `num`). Money axes use `MoneyFormat.compact`; inspection uses `MoneyFormat.format` |
| Meter `onSegmentClick` | **New** `onSegmentPressed`, exposed through the legend rows (48 dp list items), because a meter segment can be thinner than 48 dp |

| Component | Variants / parameters (closed) | States | Encoding |
| --- | --- | --- | --- |
| `PaymentLineChart` (`charts.dart:18`) | `zeroBased`, `inspectable`, **New** `axis`, `grid`, `showLegend`, `series`, `unit` | per point: settled, pending, unknown, missing | Settled solid; pending dashed or outlined; unknown hatched or dotted; missing is a gap; never pending-looking unknown (decisions.md) |
| `PaymentBarChart` (`:44`) | `inspectable`, same **New** set; series are grouped bars | same | same |
| `PaymentSparkline` (`:68`) | `width`/`height` (default 80×24); **New** `inspectable` (off by default; when on, the layout box grows to 48 dp tall under D29), `series` ≤ 2 | same | 1.5 px stroke |
| `PaymentMeterChart` (`:255`) | `showLegend`; ≤ 5 segments; **New** `onSegmentPressed`, `unit` | per segment status | Accent→surface ramp at ≥ 3:1 (`chart_geometry.dart:99-114`); tones never categories |
| `ChartModule` (`:349`) | Height `compactHeight` 180 / `featuredHeight` 320 (`:367-368`); `showHeadline`; `delta` + `deltaTone`; `trailing` | `ChartState`: loading, ready, empty, error (constant plot height) | Headline `amountLarge` (host `Money`), caption + delta in `caption` |

**Which chart:**

| Chart | Use when |
| --- | --- |
| Bar | Amounts per period (spending per month); grouped series to compare two periods |
| Line | One trend over time, or up to three compared trends |
| Sparkline | A trend beside a number, no reading of values |
| Meter | Parts of one total |

**Gaps (B1, B2).**

- No public chart class or parameter has dartdoc.
- The meter legend uses literal 16/8/4 spacing and a 10 px swatch (`charts.dart:301-313`). The headline box uses `scale(72)` (`:427`).
- `MeterSegment.color` (`chart_models.dart:28, 33`) is removed (Q9). Stripe's Meter has no per-segment color either.

### Parity conventions (§6.10–6.14)

Every component, sub-component and type named in §6.10–6.14 and in the Dart sketches is **New**. Each component is admitted by clause (c) and held to B1–B13. Stripe props are translated in the same way throughout (D28):

| Stripe | Kit |
| --- | --- |
| `children` | `child` or `children`, or typed slots (`List<PaymentButton>`) where Stripe expects a specific component |
| `onPress`, `onAction`, `onChange` | `onPressed`, `onAction`, `onChanged` |
| `href`, `target`, `rel`, `RouteDescriptor`, breadcrumb `route` | Host callback. The kit never navigates or launches |
| `type` (look) | `variant` enum (§9 rule 4), or `StatusTone` for status |
| `size`: small / medium / large | `size: PaymentSize` under D29 |
| `width` | `width: PaymentWidth.fill / .hug` |
| `pending` | `pending: bool`, which shows a `LoadingSkeleton` of the right shape |
| `error` / `invalid` / `required` / `hiddenElements` / `description` (fields) | `errorText` / derived / `required` / `hiddenElements` / `description` |
| `defaultValue`, `defaultChecked`, `defaultOpen`, `defaultSelected` | `initialValue` where the widget can keep its own state (text, accordion, search); selection controls stay controlled |
| `css`, `id`, `aria-*`, `tabIndex`, `name`, `form`, `autoComplete` and other DOM attributes | Not mirrored. Semantics come from B7; autofill comes from `type` |

### 6.10 Layout primitives (Phase 4A)

**`PaymentBox`** (Stripe Box; D33)

- **Anatomy:** a container with optional background, keyline and radius, padding, and children laid out in a stack.
- **Variants (Stripe → kit):**
  - `stack` x / y / z → `stack: PaymentStack.horizontal / .vertical / .layered`.
  - `padding`, `paddingX`, `paddingY` → `PaymentSpace`.
  - `gap` → `PaymentSpace`.
  - `distribute` packed / space-between → **New** `PaymentDistribute`.
  - `alignX`, `alignY` → **New** `PaymentAlign` (`start`, `center`, `end`, `stretch`; `baseline` on y only).
  - `wrap` → `bool`.
  - `backgroundColor` surface / container → `background: PaymentBoxBackground.none / .surface / .muted`.
  - `borderRadius` → `PaymentRadius`.
  - `keyline` / `borderColor` neutral / critical → `keyline: PaymentKeyline.none / .neutral (outline) / .critical (danger.foreground)`.
  - `width` → `PaymentWidth`.
  - **Refused (D28):** numeric sizes, `margin`/`bleed`, `boxShadow`/`topShadow` (§3.5: the kit is flat), `zIndex`, `overflow`, and every text prop (use `PaymentInline`).
- **States:** static, not focusable.
- **When:** grouping content with a token gap; a boxed surface (`muted` + `control` radius) for a highlighted block such as the VA block; a `critical` keyline around an error summary. Not for sections (use `PaymentSection`) or for anything interactive.
- **Payment use:** the VA instructions block, the sign-in brand row, the overview's metric tiles.
- **A11y:** no semantics of its own. It never merges its children.

**`PaymentInline`** (Stripe Inline; D33, D35)

- **Anatomy:** text, or a run of `PaymentSpan`s, in one role.
- **Variants:**
  - `font` → `role: PaymentTextRole`, mapped as in §3.2.
  - `fontWeight` regular / semibold / bold → `weight: PaymentFontWeight`.
  - `color` primary / secondary / disabled / brand / info / success / attention / critical → `color: PaymentTextColor` (`primary`, `secondary`, `disabled`, `accent`, `info`, `success`, `warning`, `danger`); the tone colors resolve to `tone.foreground`.
  - Kit modifiers: `tabular`, `reference`.
- **States:** static.
- **When:** any text the kit or the example draws with a token. Not for `Money` (`AmountText`), IDs that elide (`MiddleEllipsisText`) or countdowns.
- **Payment use:** helper copy, meta lines, an emphasized amount label in running text ("Pay **before 14:05**").
- **A11y:** status colors always come with words; a colored span is never the only signal.

**`PaymentIcon`** (Stripe Icon; D33)

- **Variants:**
  - `name` → `IconData` from the SDK's `Icons`, plus **New** `PaymentIcons` constants (§3.6).
  - `size` → `PaymentIconSize` (`xsmall`, `small`, `medium`, `large`, `xlarge`).
  - `css.fill` → `color: PaymentTextColor?` (default: inherit the surrounding text color, as Stripe does).
  - `PaymentIcon.tone(StatusTone)` draws the §3.6 tone icon in `tone.foreground`.
- **A11y:** decorative by default (Stripe `aria-hidden`). `semanticLabel` makes it a labeled image, which is only for the rare icon without words. `medium` scales with text and centers on the first line (`PaymentType.firstLineHeight`).

**`PaymentImage`** (Stripe Img; D42)

- **Variants:**
  - `src` / `srcSet` → `image: ImageProvider`, supplied by the host. The kit never constructs a `NetworkImage`, so `lib` stays network-free (B11).
  - `alt` → required `alt`; `''` marks the image decorative.
  - `width` / `height` → `width`, `height`.
  - Stripe's styling examples (borders, rounded corners) → `radius: PaymentRadius`, `bordered: bool` (1 px `outline`), `fit: BoxFit`.
- **States:** loading (a `surfaceMuted` block, or the host `placeholder`); loaded (a fade over `quick`, none under reduced motion); error (the `errorFallback`, or a muted block with `broken_image_outlined` and the alt text, spoken).
- **Payment use:** the `KycCaptureGuide` photo (closes D9's `errorBuilder` gap), `PromoContent.media`, a bank logo in a `large` `PaymentListItem`, the sign-in brand.

**`PaymentCode`** (Stripe Code)

- **Variants:**
  - `type` code / pre / samp / kbd → `kind: PaymentCodeKind`. `code` is inline monospace on a `surfaceMuted` tag. `pre` is a block that preserves whitespace. `samp` is output in `textSecondary` with no fill. `kbd` is a key cap: a 1 px `border` edge and radius `tag`.
  - `multiline` → `multiline`.
  - `noWrap` → `noWrap` (scrolls horizontally inside the block, never the page).
  - `size` → `PaymentSize`: `caption`, `label` or `amountLarge`, all with `.reference`.
  - Kit: `onCopy: Future<bool> Function(String)?` adds a trailing `PaymentCopyButton` (block kinds only; the host owns the clipboard).
- **States:** static; with copy: idle, pending, copied, failed (from `PaymentCopyButton`).
- **When:** `code` + `large` + `onCopy` for a VA number; `code` + `medium` for a transaction reference; `kbd` for a keyboard hint in the wide-layout docs; `pre` + `samp` for host-supplied technical output (a webhook error ID).
- **A11y:** a long run of digits is spoken in groups of four (the semantics label inserts spaces), so a VA number is not read as one large number. Selectable by default.

```dart
PaymentBox({Key? key, required List<Widget> children,
  PaymentStack stack = PaymentStack.vertical, PaymentSpace padding = PaymentSpace.none,
  PaymentSpace? paddingX, PaymentSpace? paddingY, PaymentSpace gap = PaymentSpace.none,
  PaymentDistribute distribute = PaymentDistribute.packed,
  PaymentAlign alignX = PaymentAlign.stretch, PaymentAlign alignY = PaymentAlign.start,
  bool wrap = false, PaymentBoxBackground background = PaymentBoxBackground.none,
  PaymentRadius radius = PaymentRadius.none, PaymentKeyline keyline = PaymentKeyline.none,
  PaymentWidth width = PaymentWidth.fill})

PaymentInline(String text, {Key? key, PaymentTextRole role = PaymentTextRole.body,
  PaymentFontWeight? weight, PaymentTextColor? color, bool tabular = false,
  bool reference = false, int? maxLines, TextAlign? textAlign})
PaymentInline.rich(List<PaymentSpan> spans, {Key? key, PaymentTextRole role = PaymentTextRole.body})
PaymentSpan(String text, {PaymentFontWeight? weight, PaymentTextColor? color, bool reference = false})

PaymentIcon(IconData icon, {Key? key, PaymentIconSize size = PaymentIconSize.medium,
  PaymentTextColor? color, String? semanticLabel})
PaymentIcon.tone(StatusTone tone, {Key? key, PaymentIconSize size = PaymentIconSize.medium})

PaymentImage({Key? key, required ImageProvider image, required String alt, double? width,
  double? height, BoxFit fit = BoxFit.cover, PaymentRadius radius = PaymentRadius.none,
  bool bordered = false, Widget? placeholder, Widget? errorFallback})

PaymentCode(String text, {Key? key, PaymentCodeKind kind = PaymentCodeKind.code,
  bool multiline = false, bool noWrap = false, PaymentSize size = PaymentSize.medium,
  Future<bool> Function(String value)? onCopy, String? semanticLabel})
```

`PaymentDivider` needs nothing for parity, because Stripe's Divider has no props. It is listed in 4A for its docs page.

### 6.11 Forms (Phase 4B)

**`PaymentTextArea`** (Stripe TextArea)

- **Anatomy:** `PaymentTextField` with several lines.
- **Variants:** the field set (`size`, `label`, `hint`, `description`, `errorText`, `required`, `hiddenElements`, `width`, `readOnly`, `enabled`); `rows` → `minLines` (default 3) and `maxLines`; Stripe "Resizeable" → `maxLines: null` grows with content up to the viewport; `maxLength` adds a counter in `caption` that is announced near the limit.
- **Payment use:** "Describe the problem" in a report-a-problem `PaymentFocusView` opened from transaction detail. Free text goes to the host, never to logs; the kit keeps no copy.
- **A11y:** Enter inserts a newline. The sheet's primary button submits.

**`PaymentSelect<T>`** (Stripe Select; supersedes D4 and Q1)

- **Anatomy:** a field-shaped trigger (label, value or hint, `expand_more` 20) that opens a sheet of options.
- **Variants:**
  - `children` (`<option>`) → `options: List<PaymentSelectOption<T>>` (`value`, `label`, `disabledReason`).
  - `multiple` → named constructor `PaymentSelect.multiple`, with `Set<T>` values. The sheet then uses `PaymentCheckbox` rows and an "Apply" button.
  - Plus the field set.
- **Behavior:** single select opens `showPaymentSheet` with `PaymentRadio` rows, and selecting one closes the sheet. With 7 or more options, the sheet adds a `PaymentTextField.search` filter.
- **Payment use:** occupation in `IdentityForm` via **New** `IdentityFieldSpec.kind` (`text`, `date`, `choice`; D36); the currency switch in `PaymentCurrencyField`.
- **A11y:** the trigger is a button with the value spoken ("Occupation, Employee"). Focus returns to the trigger on close.

**`PaymentDateField`** (Stripe DateField; D36)

- **Anatomy:** typed entry in `dateInputPattern` (`DD/MM/YYYY`) plus a trailing `PaymentIconButton` (`calendar_today_outlined`) that opens a kit date sheet with a full-width "Choose date" footer (D52). The sheet is picked by the span (D52a, Q2 default): more than five years (`DateTime(first.year + 5, first.month, first.day)` before `lastDate`) opens a day / month / year wheel at the value or `lastDate`; otherwise a full-height month calendar. No picker parameter. *Supersedes `showDatePicker` (UI review P4).*
- **Variants:** `value` → `DateTime?` (date only); the field set. Kit: `firstDate`, `lastDate` and `validator`, all host-owned rules (for example, "17 or older for KTP").
- **States:** empty, partial (still typing; no error), invalid date (kit error "Enter a valid date"), out of range or host rule (host `errorText`), filled.
- **Payment use:** date of birth in `IdentityForm`.

**`PaymentDateRangePicker`** (Stripe DateRangePicker; D36)

- **Anatomy:** a field showing "1–31 Okt 2026" that opens a presets sheet (radio rows, "Custom range" on the same text column) or, for a custom range, a full-height kit range calendar: scrolling months, two-tap selection with the accent band, "Type dates" in the header, and a pinned footer with the summary, a full-width "Apply" and a quiet "Clear" (D51). *Supersedes `showDateRangePicker` (UI review P4).*
- **Variants:**
  - `value` (range or preset) → `PaymentDateRange` (`start`, `end`, or a `PaymentDatePreset`).
  - `onChange` → `onChanged`.
  - `disableDatesBefore` / `After` ("today" or a date) → `firstDate` / `lastDate`.
  - `showDateGranularityToggle` + `granularity` day / week / month / year → `granularity: PaymentDateGranularity?` with a `PaymentTabs(size: small, fitted: true)` toggle.
  - Presets → `presets: List<PaymentDatePreset>` (label + range), supplied by the host.
  - `timeZone` is not a parameter: the host passes calendar dates already in its zone, and the kit does no zone math.
- **Payment use:** the history date filter. The applied range shows as a closeable `PaymentChip` beside the status tabs. The host filters, or the example filters locally. Granularity drives the spending overview's bucketing, which the host computes.

**`PaymentFormFieldGroup`** (Stripe FormFieldGroup)

- **Variants:** `legend`, `description`, `disabled` (disables every child), `layout: Axis` (Stripe horizontal / vertical). Horizontal falls back to vertical when a field would get less than 140 dp (two fields need 296 dp, so Month / Year fit a 329 dp phone card) or at large text (B4; #65, UI review P4). Hosts put `section` (24) between groups and `group` (16) between fields.
- **Payment use:** place and date of birth in `IdentityForm`; an expiry month and year pair in a specimen.
- **A11y:** the legend is a header and is read before the first field. A group error is a `PaymentBanner` above the fields, or each field's own error.

**`PaymentSearchField<T>`** (Stripe SearchField; D37)

- **Anatomy (D50, UI review P4):** below 600 dp a field trigger that opens a full-height search sheet (label and close, a focused `PaymentTextField(type: search)`, 48 dp result rows above the keyboard; `.multiple` adds the draft chips and a full-width Done in the footer). At ≥ 600 dp a `PaymentTextField(type: search)` with the listbox floating under it in an overlay (surface fill, `border` edge, elevation), so the page doesn't move. *Supersedes the inline listbox.*
- **Variants:**
  - `data` → `options: List<PaymentSearchOption<T>>` (`value`, `label`). The kit filters them locally by case- and diacritic-insensitive substring. For remote search, the host passes `onQueryChanged` and replaces `options` (with `loading` while it fetches).
  - `selectionMode` single / multiple → `PaymentSearchField` / `PaymentSearchField.multiple`.
  - `onSelectionChange` → `onSelected` / `onSelectionChanged`; clearing the text clears the selection, as in Stripe.
  - `listboxSize` small / medium / large → `listboxSize: PaymentSize`, showing at most 4, 6 or 8 visible rows.
  - Plus the field set.
- **States:** idle, typing, results, no results (`search_off` line), loading (host), selected (single: the label fills the field; multiple: chips below the field).
- **Payment use:** the province picker in KYC (38 options); the bank picker for transfer instructions.
- **A11y:** results count is announced ("5 results"); arrow keys move through the list and Enter selects; each option is ≥ 48 dp.

**`PaymentChip`** + **`PaymentChipList`** (Stripe Chip, ChipList)

- **Anatomy:** a 32 dp pill (radius `circle`, 1 px `border`) inside a ≥ 48 dp box (D29), with label `caption` + value `caption` in `textPrimary`.
- **Variants** (by callback, as in Stripe; a closed set):
  - `onClose` → closeable, with a trailing `close` target 48×48.
  - `onDropdown` → dropdown, with a trailing `expand_more`; the whole chip opens it.
  - `onAddSuggestion` → suggested, with a dashed `border` edge and a leading `add`.
  - none → static.
  - `value` string or list → `value: String?` or `values: List<String>`, joined "A, B +2".
  - `PaymentChipList` wraps chips with `related` (8) gaps.
- **States:** default, pressed (0.96), focused, disabled.
- **Payment use:** the applied promo code (extracts the private tag at `payment_extras.dart:477-516`); active history filters (date range, method) next to the status tabs. Status filtering stays on the tabs, as decisions.md requires.
- **A11y:** one node per target: "Date: 1–31 Oct, button" and "Remove Date filter, button".

```dart
PaymentTextArea({Key? key, required String label, TextEditingController? controller,
  String? hint, String? description, String? errorText, bool required = false,
  Set<PaymentFieldPart> hiddenElements = const {}, int minLines = 3, int? maxLines = 8,
  int? maxLength, PaymentSize size = PaymentSize.medium, PaymentWidth width = PaymentWidth.fill,
  ValueChanged<String>? onChanged, bool enabled = true, bool readOnly = false})

PaymentSelect<T>({Key? key, required String label, required List<PaymentSelectOption<T>> options,
  required T? value, required ValueChanged<T>? onChanged, String? hint, String? description,
  String? errorText, bool required = false, PaymentSize size = PaymentSize.medium,
  PaymentWidth width = PaymentWidth.fill})
PaymentSelect<T>.multiple({..., required Set<T> values, required ValueChanged<Set<T>>? onChanged})

PaymentDateField({Key? key, required String label, required DateTime? value,
  required ValueChanged<DateTime?> onChanged, required DateTime firstDate,
  required DateTime lastDate, FormFieldValidator<DateTime>? validator, String? description,
  String? errorText, bool required = false, PaymentSize size = PaymentSize.medium})

PaymentDateRangePicker({Key? key, required String label, required PaymentDateRange? value,
  required ValueChanged<PaymentDateRange?> onChanged, required DateTime firstDate,
  required DateTime lastDate, List<PaymentDatePreset> presets = const [],
  PaymentDateGranularity? granularity, ValueChanged<PaymentDateGranularity>? onGranularityChanged})

PaymentFormFieldGroup({Key? key, required String legend, required List<Widget> children,
  String? description, bool disabled = false, Axis layout = Axis.vertical})

PaymentSearchField<T>({Key? key, required String label, required List<PaymentSearchOption<T>> options,
  required T? selected, required ValueChanged<T?> onSelected, ValueChanged<String>? onQueryChanged,
  bool loading = false, PaymentSize listboxSize = PaymentSize.medium, String? hint,
  String? description, String? errorText})
PaymentSearchField<T>.multiple({..., required Set<T> selected, required ValueChanged<Set<T>> onSelectionChanged})

PaymentChip({Key? key, required String label, String? value, List<String>? values,
  VoidCallback? onClose, VoidCallback? onDropdown, VoidCallback? onAddSuggestion})
PaymentChipList({Key? key, required List<PaymentChip> children})
```

### 6.12 Content (Phase 4C)

**`PaymentPropertyList`** + **`PaymentPropertyListItem`** (Stripe PropertyList; D5 superseded)

- **Variants:** `orientation: Axis`. `vertical` (default, Stripe's default) stacks `InfoRow`s with the label at the start and the value at the end. `horizontal` lays the items side by side, each with the label above the value. It wraps to more lines when the items do not fit, and becomes vertical below 360 dp or at large text.
- Items: `label` + `value` (a `String`, or a widget such as `AmountText`, `PaymentCode` or `PaymentBadge`), plus the kit's `emphasis`, `caption` and `trailing` from `InfoRow`.
- **Payment use:** payment details on status and receipt (`horizontal` for a three-fact summary: amount, method, date, on wide layouts).
- **A11y:** each item is merged ("Method, BCA virtual account").

**`PaymentTable`** (Stripe Table, TableHead, TableBody, TableFooter, TableRow, TableHeaderCell, TableCell; D30)

- **Anatomy:** a header row of `PaymentTableHeaderCell`s, body rows and an optional footer row. Cells take `numeric: true` for end alignment with tabular figures.
- **Narrow width** (< 600 dp available, or `PaymentType.isLarge`): each row becomes a list row. The header cell marked `rowHeader` (default: the first) is the row title, and the other cells are `caption` "Label: value" lines. A numeric cell is end-aligned on the title line. The footer becomes a Total row (`InfoRow(emphasis: true)`).
- **Payment use:** the fee schedule by method (method, fee, arrival time); a statement summary with a total footer.
- **A11y:** the wide layout uses table semantics (row and column headers spoken with each cell). The narrow layout uses one merged node per row.

**`PaymentDataTable<T>`** (Stripe DataTable; D30, D43)

- **Anatomy:** an optional batch header (select all + "n selected" + host actions), a column header, rows, a row-action menu per row, and a pagination bar.
- **Variants (Stripe → kit):**
  - `columns` → `List<PaymentDataColumn<T>>` (`key`, `label`, `cell`, `hideHeaderLabel`, `pinned`).
  - Cell types text / link / date / id / status / currency → **New** `PaymentCellType`. `status` maps a value to a `StatusTone` through the host's `statusMap` and renders a `PaymentBadge`. `currency` renders `AmountText` from the host's `Money`. `date` uses `formatDate`. `id` uses `MiddleEllipsisText` with `.reference`. `link` renders a `PaymentLink` that calls the host.
  - `onRowClick` → `onRowPressed`.
  - `rowActions` (actions or links, `default` / `destructive`, groups) → `rowActions: List<PaymentRowAction<T>>` and `PaymentRowActionGroup<T>`, rendered in a `PaymentMenu`.
  - `batchable.onBatchChange` → `selection: Set<String>` + `onSelectionChanged`. The header checkbox shows `indeterminate` for a partial selection.
  - `pagination` → **New** `PaymentPagination`. `.local(pageSize)` slices the host rows (Stripe's uncontrolled offset). `.offset(page, pageSize, totalItems, onPageChanged)` and `.cursor(page, pageSize, hasMore, onPageChanged)` are host-controlled, server-side paging; the host supplies the page's rows.
  - `loading` → `pending` (the `table` skeleton).
  - `emptyMessage` (text, or text + action) → **New** `PaymentEmptyMessage(message, actionLabel, onAction)`, rendered as a `StateMessage`.
  - `enableColumnReorder`, `enableColumnResize`, `onColumnOrderChange` → the same names. They act on the wide layout only. The pointer drags the header, and the keyboard uses a "Columns" `PaymentMenu` on each header (move left or right, wider or narrower).
  - **D43 amendment (owner approved, 1 Nov 2026):** local sorting and a host predicate filter operate only on host-supplied rows. Offset/cursor pages use host callbacks and prohibit local filtering.
- **Narrow width:** collapses like `PaymentTable`. The pinned column is the title, a `status` cell becomes a badge on the meta line, a `currency` cell sits end-aligned, and row actions become a trailing `PaymentIconButton` (`more_vert`). Batch selection becomes a leading `PaymentCheckbox` on each row.
- **States:** pending, empty, ready, selected (n), page n of m, error (the host passes `errorText` → `StateMessage(danger)` with retry).
- **Payment use:** a settlement statement (date, reference, description, status, amount) with local paging of 25 and "Download selected" (host).
- **Performance:** only the current page is built; `.local` paging of 1,000 host rows builds 25 rows; scrolling is lazy (`ListView.builder`) in the narrow layout.

**`PaymentTaskList`** + **`PaymentTaskListItem`** (Stripe TaskList)

- **Variants:** `status` not-started / in-progress / blocked / complete → `PaymentTaskStatus.notStarted / .inProgress / .blocked / .complete`; `onPress` → `onPressed`; `subTasks` → `subTasks: List<PaymentTaskListItem>` (one level). A connector line joins the status marks, as in Stripe's sequential example.
- **Marks** (status is always spoken, never color alone): not started, a 2 px `border` ring; in progress, a half-filled `accent` ring; blocked, `lock_outline` in `textSecondary`; complete, `check_circle` in `accent` with the title in `textSecondary`. Sub-tasks are hidden when the parent is complete (Stripe rule).
- **Payment use:** the KYC checklist: Identity, Documents (KTP, selfie), Review. The host decides every status; the kit never infers completion.
- **A11y:** each item is a button when `onPressed` is set: "Documents, in progress, 1 of 2 sub-tasks complete". Rows are ≥ 48 dp.

**`PaymentButtonGroup`** (Stripe ButtonGroup; D6 superseded)

- **Variants:** `direction: Axis` (Stripe row / column); `collapse: PaymentButtonGroupCollapse.auto / .none`. With `auto`, buttons that do not fit move into a `PaymentMenu`, from the end; the first button never collapses. With `none`, a row that does not fit stacks vertically at full width, the emphasized action on top (#65, UI review P2). `menuTrigger` → `menuTrigger: Widget Function(VoidCallback, FocusNode)?`.
- **Rules (asserted in debug):** one `primary`; no `destructive` beside a `primary`; domain order with primary first.
- **Payment use:** receipt actions (Share, Download, Report a problem); the status screen stack (`payment_status.dart:400`, column); dialog actions (D23); `PaymentDetailPage` actions.

```dart
PaymentPropertyList({Key? key, required List<PaymentPropertyListItem> items,
  Axis orientation = Axis.vertical, String? title})
PaymentPropertyListItem({required String label, String? valueText, Widget? value,
  bool emphasis = false, String? caption, Widget? trailing})

PaymentTable({Key? key, required List<PaymentTableHeaderCell> head,
  required List<PaymentTableRow> rows, PaymentTableRow? footer, String? caption})
PaymentTableRow(List<PaymentTableCell> cells)
PaymentTableHeaderCell(String label, {bool numeric = false, bool rowHeader = false})
PaymentTableCell(Widget child, {bool numeric = false})

PaymentDataTable<T>({Key? key, required List<PaymentDataColumn<T>> columns,
  required List<T> rows, required String Function(T row) rowKey,
  PaymentPagination? pagination = const PaymentPagination.local(pageSize: 25),
  ValueChanged<T>? onRowPressed, List<PaymentRowActionEntry<T>> rowActions = const [],
  Set<String>? selection, ValueChanged<Set<String>>? onSelectionChanged,
  bool pending = false, PaymentEmptyMessage? emptyMessage, String? errorText, VoidCallback? onRetry,
  bool enableColumnReorder = false, bool enableColumnResize = false,
  ValueChanged<List<String>>? onColumnOrderChanged, List<PaymentButton> batchActions = const [],
  PaymentDataSort? initialSort, ValueChanged<PaymentDataSort?>? onSortChanged,
  bool Function(T row, String query)? filter, String? filterQuery, String? caption})
PaymentDataColumn<T>({required String key, required String label, PaymentCellType cell = PaymentCellType.text,
  required Object? Function(T row) value, Map<String, StatusTone>? statusMap,
  bool hideHeaderLabel = false, bool pinned = false, void Function(T row)? onPressed,
  bool sortable = false, int Function(T a, T b)? compare})

PaymentTaskList({Key? key, required List<PaymentTaskListItem> items})
PaymentTaskListItem({required String title, PaymentTaskStatus status = PaymentTaskStatus.notStarted,
  VoidCallback? onPressed, List<PaymentTaskListItem> subTasks = const []})

PaymentButtonGroup({Key? key, required List<PaymentButton> children,
  Axis direction = Axis.horizontal,
  PaymentButtonGroupCollapse collapse = PaymentButtonGroupCollapse.auto,
  Widget Function(VoidCallback toggle, FocusNode focusNode)? menuTrigger})
```

### 6.13 Views (Phase 4D)

**The rule (D31).** A view or page is a **Scaffold-free body**. It returns a column with a header region (title with header semantics, optional description and brand), a scrollable content region, and an optional ruled footer of actions, like `PaymentSheet`. The host puts it in its own `Scaffold`, route, tab or sheet. The kit adds no router, no `Navigator.push` and no app bar. The one exception is FocusView, which is presented with `showPaymentFocusView`. That function pushes a modal route through the existing sheet functions, as `showPaymentSheet` already does. Back navigation, deep links and URLs stay with the host.

| Stripe view | Kit | Mapped to existing pieces | Payment use |
| --- | --- | --- | --- |
| ContextView | `PaymentContextView` | Shown in `showPaymentSideSheet` beside host content on wide windows, or as a screen body on phones | Order context beside checkout: merchant, items, totals |
| FullPageView | `PaymentFullPageView` | The content area of `AdaptiveNavShell` (`navigation.dart:244`); Stripe recommends tabs, so it composes `PaymentTabs` + `PaymentTabPanels` | History as a full page with tabs |
| FocusView | `PaymentFocusView` + `showPaymentFocusView` | `showPaymentSheet` on phones; `showPaymentSideSheet` on wide | Report a problem; request a refund |
| SettingsView | `PaymentSettingsView` | A body with a Save footer | Payment and notification settings |
| SignInView | `PaymentSignInView` | A body; no fields | Example sign-in screen |
| OnboardingView | `PaymentOnboardingView` | Composes `PaymentTaskList`; the example puts `VerificationIntro` and the KYC steps in its content slot | KYC onboarding |

**`PaymentContextView`** (Stripe ContextView)

- **Variants (Stripe → kit):**
  - `title`, `description` → same.
  - `brandColor` + `brandIcon` (an SVG string) → `brand: Widget?`. The host passes a 40×40 logo (`PaymentImage` or `PaymentIcon`), because the SDK cannot render SVG and the kit takes no image package.
  - `actions` (≤ 3 buttons under the header) → `actions: List<PaymentButton>` in a `PaymentButtonGroup(collapse: auto)`.
  - `banner` → `banner: PaymentBanner?`.
  - `externalLink` (href + label) → `externalLink: PaymentLink?`, asserted `external: true`.
  - `primaryAction` / `secondaryAction` → `PaymentButton?` in the footer.
  - `footerContent` → `footer: Widget?`, beside the actions.
- **States:** default; footer `busy` through the buttons.

**`PaymentFullPageView`** (Stripe FullPageView)

- **Variants:** `title` (Stripe takes it from the manifest; the kit needs it for header semantics); `pageAction` (label + onPress) → `pageLink: PaymentLink?` for navigation on the title row ("Label ›", D59a) and `primaryAction` / `secondaryAction: PaymentButton?` for the screen's priority action in a pinned footer (D62); `child`. `pageAction: PaymentButton?` is deprecated (UI review P5, removed in 0.3.0 per D123).
- **Narrow:** the header holds navigation only: the link stays on the title row and nothing stacks under the title. The footer stacks full-width actions, primary on top (D59).
- **Wide:** content sits in a centred 640 dp column; a `PaymentOverviewPage` child with a secondary column keeps two columns up to 1040 dp from 840 dp (D53, Q1).

**`PaymentFocusView`** + **`showPaymentFocusView`** (Stripe FocusView)

- **Variants:**
  - `title`, `child`.
  - `primaryAction` / `secondaryAction` → `PaymentButton?` in the sheet footer.
  - `footerContent` → `footer`.
  - `size` small / large → `size: PaymentFocusViewSize.small / .large`. On phones, small is a bottom sheet at content height and large is a bottom sheet at full height. On wide windows, small is a 420 dp side sheet and large is 720 dp.
  - `shown` / `setShown` → the imperative `showPaymentFocusView` returns a `Future<T?>`, and `Navigator.pop` closes it. That is the Flutter idiom for the same control.
  - `confirmCloseMessages` (title, description, exitAction, cancelAction) → `confirmClose: PaymentConfirmClose?`. Close, scrim tap and system back go through `PopScope` and `showPaymentConfirmDialog` (`destructive: true`, cancel focused first).
- **Payment use (D137):** report a problem from transaction detail. The copyable example sheet binds the selected transaction, collects a reason and optional `PaymentTextArea` note, confirms before discarding a draft, and shows a case ID only when the host confirms it.

**`PaymentSettingsView`** (Stripe SettingsView)

- **Variants:**
  - `children` → `child`.
  - `onSave(values)` → `onSave: Future<void> Function()?`, which adds a primary "Save" button that is busy while the future runs. The host holds the field state, so there is no values map.
  - `statusMessage` → `statusMessage: String?` + `statusTone: StatusTone`. It shows in the header ("Saved", "Couldn't save") and is a live region.
- **Payment use:** refund and promo notifications (`PaymentSwitch`, which resolves Q2); default payment method (`PaymentRadio`); statement language (`PaymentSelect`). These are host settings; the kit stores nothing.

**`PaymentSignInView`** (Stripe SignInView; D32)

Stripe's SignInView is a sign-in *screen*: brand, description and actions that send the user to sign in elsewhere. It has no credential props, and the kit's version has none either.

- **Variants:**
  - `brandColor` / `brandIcon` → `brand: Widget?`.
  - `description` → `description`.
  - `descriptionActionLabel` / `Title` / `Contents` → `canDo` / `cannotDo: List<String>`, shown in plain view with ✓ / ✕ under "This app can" / "It can never" (D61). `learnMore: PaymentSignInLearnMore?` (opens a `PaymentFocusView`) is deprecated (UI review P5, removed in 0.3.0 per D123).
  - Kit addition (D61): `requesterBrand: Widget?`, the connecting app's tile before `brand`'s.
  - `primaryAction` / `secondaryAction` (label + href or onPress) → `primaryAction: PaymentButton` (required, `size: large` on wide) and `secondaryAction: PaymentButton?`. Both call the host, which signs the user in through its own screen, the system browser or a bank app.
  - `footerContent` → `legalNotice: String?` (one sentence; `{0}`, `{1}` become inline links to `legalLinks`) and `legalLinks: List<PaymentLink>`, pinned above the actions with the primary and a quiet secondary (D61). Without `legalNotice` the links show as a row. `footnote: String?` is deprecated (UI review P5). **There is no free widget slot.** A host cannot inject a credential field through the kit's view.
  - Kit additions: `title` (required for header semantics; default copy "Sign in to continue" / "Masuk untuk melanjutkan"); `errorText` (a host error → `PaymentBanner(danger)` above the actions).
- **States:** default; busy (primary action `Future`); error (banner, announced, focus moves to the banner).
- **Security:** the view contains no `EditableText`. A widget test asserts `find.byType(EditableText)` finds nothing (B11).

**`PaymentOnboardingView`** (Stripe OnboardingView; D44)

- **Variants:**
  - `title`, `description`, `child` (the current step's content).
  - `tasks` (TaskListItem props) → `tasks: List<PaymentTaskListItem>`.
  - `pending` → `pending` (spinner + "Loading…").
  - `error` → `error: PaymentBanner?`.
  - `completed` → `completed: bool` + `onCompleted: VoidCallback?`. Stripe auto-closes after a delay; the kit shows the completion state and calls `onCompleted` once, and the host navigates. There is no kit timer.
- **Layout:** at ≥ 840 dp wide, the task list is a 280 dp start column next to the content. On narrower windows, a header "Step 2 of 4 · Documents" sits above the content, with the full `PaymentTaskList` inside a collapsed `PaymentAccordionItem`.
- **Payment use:** KYC onboarding: tasks Identity, Documents (KTP, selfie), Review; the content slot shows `VerificationIntro`, `IdentityForm` and the others. Verification stays optional (PRD §4).

```dart
PaymentContextView({Key? key, required String title, required Widget child,
  String? description, Widget? brand, List<PaymentButton> actions = const [],
  PaymentBanner? banner, PaymentLink? externalLink, PaymentButton? primaryAction,
  PaymentButton? secondaryAction, Widget? footer})

PaymentFullPageView({Key? key, required String title, required Widget child,
  @Deprecated PaymentButton? pageAction, PaymentLink? pageLink,
  PaymentButton? primaryAction, PaymentButton? secondaryAction})

Future<T?> showPaymentFocusView<T>(BuildContext context, {required WidgetBuilder builder,
  PaymentFocusViewSize size = PaymentFocusViewSize.small})
PaymentFocusView({Key? key, required String title, required Widget child,
  PaymentButton? primaryAction, PaymentButton? secondaryAction, Widget? footer,
  PaymentConfirmClose? confirmClose})

PaymentSettingsView({Key? key, required String title, required Widget child,
  Future<void> Function()? onSave, String? saveLabel, String? statusMessage, StatusTone statusTone = StatusTone.neutral})

PaymentSignInView({Key? key, required PaymentButton primaryAction, String? title,
  String? description, Widget? brand, Widget? requesterBrand,
  List<String> canDo = const [], List<String> cannotDo = const [], String? legalNotice,
  @Deprecated PaymentSignInLearnMore? learnMore,
  PaymentButton? secondaryAction, List<PaymentLink> legalLinks = const [],
  @Deprecated String? footnote, String? errorText}) // no child, no field, no free footer slot (D32)

PaymentOnboardingView({Key? key, required String title, required List<PaymentTaskListItem> tasks,
  required Widget child, String? description, bool pending = false, PaymentBanner? error,
  bool completed = false, VoidCallback? onCompleted})
```

### 6.14 Pages (Phase 4D)

Pages follow D31. OverviewPage is non-scrolling and goes inside FullPageView or a host scroll region. DetailPage owns its scroll and must not be nested in FullPageView.

**`PaymentPageModule`** (Stripe PageModule, the shared sub-component)

- **Variants:** `title`, `subtitle`, `extraActions` (label, onPress, disabled, type primary / secondary / destructive) → `extraActions: List<PaymentButton>`, drawn `small` and `hug` in the module header, with more than two collapsing into a `PaymentMenu`; `child`.
- **Surface:** flat `PaymentSection` look with a ruled top; no box (§3.5).

**`PaymentDetailPage`** (Stripe DetailPage)

- **Variants:**
  - `title`, `description`.
  - `breadcrumbs` (label + route) → `breadcrumbs: List<PaymentBreadcrumb>` (label + `onPressed`, host navigates).
  - `actions` (label, onPress, disabled, type) → `actions: List<PaymentButton>` in a `PaymentButtonGroup(collapse: auto)`.
  - `pending` → module skeletons.
  - `primaryColumn` / `secondaryColumn` → `primary: List<PaymentPageModule>` / `secondary: List<PaymentPageModule>?`.
- **Layout:** two columns (2:1) at ≥ 840 dp; below that, one column with the secondary modules after the primary ones. On narrow widths, breadcrumbs collapse to the parent only ("‹ Transactions", a `PaymentLink`).
- **Payment use:** transaction detail as a page: the amount and status header, a "Payment details" `PaymentDetailPagePropertyList` and an "Attempts" `PaymentDetailPageTable`. `TransactionDetail` stays the Tier 2 content and is not replaced.

**`PaymentOverviewPage`** (Stripe OverviewPage)

- **Variants:** `primaryColumn` / `secondaryColumn` → `primary` / `secondary` module lists; `pending`. Stripe's OverviewPage has no title, because its host view gives one; the kit's does the same.
- **Payment use:** the spending overview: `ChartModule` with a bar chart (this month vs last month), a line chart, and a recent-transactions `PaymentList`; the secondary column holds the balance and limits.

**`PaymentDetailPagePropertyList`** (Stripe DetailPagePropertyList)

- **Variants:**
  - `items` (label, values[] each with text or action, description) → `items: List<PaymentDetailProperty>`, where each value is a `PaymentDetailValue` containing text or a `PaymentLink`, plus optional `subText`.
  - `orientation` → `orientation: Axis`.
  - `pending` (required in Stripe) → required `pending`.
  - `createAction` → `onCreate` (a `small` secondary button in the header).
  - `emptyMessage` (text, or text + action) → **New** `PaymentEmptyMessage`.
  - `error` (message + errorAction) → `errorText` + `onRetry` (`StateMessage(warning)`: a module is secondary, D25).
  - `extraActions` (link or action) → `extraActions: List<PaymentLink>`.
- **States:** pending, empty, error, ready.

**`PaymentDetailPageTable<T>`** (Stripe DetailPageTable)

- **Variants:** a `PaymentPageModule` around a `PaymentDataTable<T>`, with the same `columns`, `items` (→ `rows`), `onItemPress` (→ `onRowPressed`), `rowActions`, `pending`, `emptyMessage`, `error`, `createAction` and `extraActions` mapping as above. Stripe's DetailPageTable has no pagination or batch selection; neither does this one.
- **Payment use:** the attempts table on transaction detail (time, method, status, amount; `PaymentAttempt`).

```dart
PaymentPageModule({Key? key, required String title, required Widget child,
  String? subtitle, List<PaymentButton> extraActions = const []})

PaymentDetailPage({Key? key, required String title, required List<PaymentPageModule> primary,
  List<PaymentPageModule>? secondary, List<PaymentBreadcrumb> breadcrumbs = const [],
  String? description, List<PaymentButton> actions = const [], bool pending = false,
  PaymentButton? primaryAction, PaymentButton? secondaryAction})
// UI review P5: actions follow D59a (one → title-row link, more → ⋮ on phones);
// primaryAction / secondaryAction pin in the footer (D62).

PaymentOverviewPage({Key? key, required List<PaymentPageModule> primary,
  List<PaymentPageModule>? secondary, bool pending = false})

PaymentDetailPagePropertyList({Key? key, required String title, required bool pending,
  List<PaymentDetailProperty> items = const [], Axis orientation = Axis.vertical,
  VoidCallback? onCreate, PaymentEmptyMessage? emptyMessage, String? errorText,
  VoidCallback? onRetry, List<PaymentLink> extraActions = const []})

PaymentDetailPageTable<T>({Key? key, required String title, required bool pending,
  required List<PaymentDataColumn<T>> columns, required List<T> rows,
  required String Function(T row) rowKey, ValueChanged<T>? onRowPressed,
  List<PaymentRowActionEntry<T>> rowActions = const [], VoidCallback? onCreate,
  PaymentEmptyMessage? emptyMessage, String? errorText, VoidCallback? onRetry,
  List<PaymentLink> extraActions = const []})
```

## 7. Patterns (Tier 2, composed from Tier 1)

| Pattern | Widgets | Built from | Docs |
| --- | --- | --- | --- |
| Checkout | `PaymentSummary`, `PaymentMethodPicker`, `PaymentConfirmation`, `AuthorizationPrompt`, `MerchantHeader`, `BalanceCard`, `PromoCodeInput` | `PaymentSection`, `PaymentPropertyList`, `AmountText`, `PaymentRadio` mark, `PaymentCheckbox`, `PaymentCurrencyField`, `PaymentTextField`, `PaymentChip` (applied promo), `PaymentButton`, `PaymentActionBar` | `patterns/checkout` |
| Status and receipt | `PaymentInstructions`, `PaymentStatusView`, `RefundSection`, `PaymentReceipt` | `StatusHeader`, `PaymentPropertyList`, `PaymentCode` (VA number), `PaymentCopyButton`, `CountdownText`, `PaymentButtonGroup`, `PaymentBanner` | `patterns/status-receipt` |
| Transaction history | `TransactionHistory`, `TransactionListItem`, `TransactionDetail` | `PaymentTextField.search`, `PaymentTabs`, `PaymentChip` (active filters), row shell, `PaymentBadge`, `StateMessage`, `LoadingSkeleton`; the example adds `PaymentDateRangePicker` and `ChartModule` | `patterns/history` |
| Verification (KYC) | `VerificationIntro`, `IdentityForm`, `DocumentUploadTile`, `VerificationReview`, `VerificationStatusView` | `PaymentCheckbox`, `PaymentTextField`, `PaymentSelect`, `PaymentDateField`, `PaymentFormFieldGroup`, `PaymentSearchField`, `PaymentLink`, `InfoRow`, `PaymentSection`; the example hosts them in `PaymentOnboardingView` | `patterns/verification` |
| KYC capture | `showCaptureSourceSheet`, `KycCaptureGuide`, `CaptureFrameOverlay` | `showPaymentSheet`, `PaymentListItem`, `PaymentButton`, `PaymentImage` | `patterns/kyc-capture` |
| Promotions | `PromoCard` (`PromoLayout.card` / `.banner`), `PromoSlot` | `PaymentLink`, `PaymentIconButton`, `PaymentImage`, `StateMessage`, `LoadingSkeleton` | `patterns/promotions` |

Cross-cutting pattern pages:

**D98 host composition example:** `example/lib/compositions/host_payment_recovery.dart` renders a restored attempt using `PaymentStatusView` and, only for an accepted succeeded attempt with a matching transaction reference, `PaymentReceipt` inside `PaymentFullPageView`. It takes host state and callbacks; persistence, status checks/reconciliation, receipt validation and effects remain host-owned. This applies the existing status/receipt contracts to copyable example source and adds no package API or block-distribution layer. See `example/test/host_payment_recovery_test.dart` for the recovery stories.

- **Loading:** skeleton vs spinner vs busy button vs `pending` pages.
- **Empty and error:** the `StateMessage` table, `ChartState`, `PromoSlotState`, module errors.
- **Forms:** labels, error timing, focus to the first error, no secret fields, `PaymentFormFieldGroup`.
- **Chart layout:** this page already exists.
- **New: Views and pages:** hosting a view in a `Scaffold`, a tab or a sheet without a router (D31).
- **New: Tables on phones:** the D30 collapse, with the statement example.
- **Payment path, pinned action (D62, UI review P6):** `PaymentConfirmation`, `AuthorizationPrompt`, `PaymentStatusView`, `VerificationIntro` and `VerificationStatusView` pin their priority action in a footer when their height is bounded, with at most one quiet action under it; inside a scroll view they lay out inline as before. Each takes a `header` (host content in the same scroll region); `PaymentStatusView` also takes a quiet `secondaryAction`. `PaymentOnboardingView` pins the KYC form steps' submit the same way through `primaryAction` / `secondaryAction`: `IdentityForm` takes an `IdentityFormController` whose `submit()` runs the form's validation, and `VerificationReview` takes `inlineSubmit: false` with `VerificationReview.submitButton` (UI review P7a).

## 8. Decisions

Revision 1 (line references updated; superseded rows marked):

| ID | Decision | Reason |
| --- | --- | --- |
| D1 | Extract **`PaymentTextField`**, built on `TextFormField` so it works with or without a `Form`. Migrate all four copies. Focus is the 2 px `accent` border only; the history search drops its extra `PaymentFocusRing`. Parity adds `size`, `type`, `description`, `required` and `hiddenElements` (§6.5). | Four copies of one decoration that already drift. `IdentityForm` needs `validator` and `forceErrorText`. |
| D1a | `PaymentTextField` has **no `obscureText`** and no password, PIN or OTP mode. **Kept under parity:** Stripe's `type: "password"` is the one refused prop value (D28). | The kit never receives secrets (PRD §7, §11). |
| D2 | **Search is a named constructor, `PaymentTextField.search`.** Controlled (`query` + `onChanged`), no debounce. Kept as the list filter; Stripe's SearchField is the separate `PaymentSearchField` (D37). | One call site; a variant costs no extra API surface. Debounce is host policy. |
| D3 | **`PaymentCopyButton`** is the compact control (`value`, `onCopy: Future<bool> Function(String)`), with inline feedback. It is built on `PaymentIconButton` (D18). The receipt banner then reports only the share outcome. | Two call sites lay out differently; feedback next to the value; the host owns the clipboard. |
| D4 | ~~No DateField, no Select~~ **Superseded by D36 (parity).** | — |
| D5 | ~~PropertyList is documented, not built~~ **Superseded (parity):** `PaymentPropertyList` wraps `PaymentSection` + `InfoRow`. | — |
| D6 | ~~No ButtonGroup class~~ **Superseded (parity):** `PaymentButtonGroup` enforces the §6.1 group rules. | — |
| D7 | ~~No TaskList~~ **Superseded (parity):** `PaymentTaskList`, first used by the KYC checklist. | — |
| D8 | ~~No Chip~~ **Superseded (parity):** `PaymentChip` extracts the applied-promo tag and shows active filters. Status filters stay text tabs. | — |
| D9 | ~~No Img component~~ **Superseded by D42 (parity).** The `KycCaptureGuide` `errorBuilder` fix (`capture_widgets.dart:260`) stays and uses `PaymentImage`. | — |
| D10 | **Charts** are admitted at the owner's request. Phase 5 adds a spending summary above history (order amended by D63: below the list). `BalanceCard` keeps its limit bar (`payment_extras.dart:386`). | History is the customer-facing summary; the limit bar is one ratio with a warning tone. |
| D11 | **`PaymentLink`** is a new compact component; `PaymentButton` keeps its no-scale press. Its variants follow Stripe's `type` (`primary`, `secondary`). | One class, one press rule. |
| D12 | **Adopt before extract.** The method picker uses `PaymentRadio`'s mark; a disabled method shows the disabled circle plus its reason. | One radio look; the reason, not an icon, is the non-color signal. |
| D13 | ~~No FormFieldGroup, TextArea or DateRangePicker~~ **Superseded (parity), §6.11.** | — |
| D14 | **`showCaptureSourceSheet` and `CaptureFrameOverlay` are Tier 2 (KYC capture).** | They take verification types and keep the no-camera boundary. |

Revision 2 (approved 31 Oct 2026; superseded rows marked):

| ID | Decision | Reason |
| --- | --- | --- |
| D15 | **Export `PaymentType`** (`show PaymentType`, not the extension) with `PaymentType.of(context)`. Add **New** `firstLineHeight(context)`, `tabular(style)` and `reference(style)`. Deprecate `amountStyle(large:)`. | A design system needs consumable type roles. It mirrors the public `PaymentMotion.of`. Exporting the extension risks name clashes. |
| D16 | ~~No `PaymentText` widget~~ **Superseded by D33 (parity):** `PaymentInline`. | — |
| D17 | ~~One height (48 dp)~~ **Superseded by D29 (parity):** `size: PaymentSize` with a 48 dp layout box. Kept: **New** `width` (now the shared `PaymentWidth.fill / .hug`), no press scale at any width, and the action bar's wrapper. | — |
| D18 | **Extract `PaymentIconButton`** (`neutral`, `accent`), with a required tooltip, the ring, the 0.96 press, 48 dp, and an optional `focusNode`. Migrate all 10 sites. | Admission rule (a) with 10 sites; three lack the focus ring (B8). |
| D19 | **List family = one row anatomy, separate classes by semantics**; no mode enum; full-bleed dividers only; `components/list`; internal `_RowShell`. ~~No `value` slot, no avatar leading, no density enum~~ **superseded by D41 (parity).** | The classes' semantics differ. The shared metrics should stay identical by construction. |
| D20 | **`PaymentBadge.icon` (was `StatusBadge.icon`) becomes optional**, defaulting to the §3.6 tone icon. Its icon scales to 1.6×. | Removes a required parameter for the common case. |
| D21 | **`PaymentBanner.actions`** accepts `PaymentLink` or `hug` quiet/secondary `PaymentButton` only (asserted in debug). ~~No dismiss~~ **superseded by D38 (parity).** | A full-width button in a `Wrap` breaks the layout. |
| D22 | **Toast uses kit tokens:** ink fill `textPrimary`, text and icon `surface`, radius `control`. Tone stays an icon. | B2. The tooltip already uses this inversion. |
| D23 | **The dialog adopts `PaymentButton`** (`hug`): quiet cancel + primary or destructive confirm (Phase 2B); Phase 4C wraps them in a `PaymentButtonGroup`. Needs **New** `PaymentButton.autofocus`. | Closes a B8 gap; one button implementation. |
| D24 | **`AmountText` gains New `variant: AmountTextVariant`** (`caption`, `row`, `total`, `large`, `display`). `emphasis` is deprecated. | Five looks already in use through ad-hoc styles. |
| D25 | **`StateMessage` tone rule:** `danger` only when the screen's primary content failed; `warning` for a secondary module (including page modules). | Codifies the history vs chart and promo split. |
| D26 | ~~No new spacing API~~ **Superseded by D33 (parity):** `PaymentSpace`. The multiples table and the review grep stay. | — |
| D27 | **Specimen captures replace the `controls_*` captures**; `screens.mjs` and the mdx references are updated in the same PR. | One name scheme (§10). |

New in revision 3 (parity; for review):

| ID | Decision | Reason |
| --- | --- | --- |
| D28 | **Parity rule.** All 48 Stripe entries and their sub-components ship (admission clause (c)). Their props are variants, translated by the §6 conventions table. **Not mirrored**, each with its reason: `TextField type: "password"` (D1a); CurrencyField `fractionDigitOffset` (`Money` is integer minor units); Box and Inline numeric sizes, `margin`/`bleed`, shadows, `zIndex`, `overflow` (B2, §3.5); DOM attributes; the SVG-string `brandIcon` (→ a host widget); DateRangePicker `timeZone` (host-owned dates); OnboardingView's auto-close delay (D44); DataTable `enableColumnReorder`/`enableColumnResize` (D30 collapse; host-configured columns). Every `href` or route is a host callback. | The owner's decision, held inside the constraints that still apply: SDK only, no network, no secrets, host-owned decisions. |
| D29 | **Sizes keep a 48 dp hit area.** `PaymentSize` (`small`, `medium`, `large`) changes the drawn container and padding only. The layout box, which bounds Flutter hit-testing, stays ≥ 48×48 dp, with the visual centered, as Material's padded tap target does. `medium` is today's look and the default everywhere. | Stripe's sizes are visual. Flutter hit-tests within the layout box, so the only way to keep B5 with a 36 dp button is a 48 dp box. The cost is row height, which is accepted. |
| D30 | **Tables on phones collapse rows into list rows.** Below 600 dp of available width, or at `PaymentType.isLarge`, `PaymentTable` and `PaymentDataTable` render each row as a list row: the pinned or row-header cell is the title, numbers sit end-aligned, other cells become caption lines, and actions become a trailing menu. The wide layout keeps columns and scrolls horizontally, with pinned columns fixed. | Horizontal scrolling with a sticky column fails at 320 dp and 200% text (B4): two-axis scrolling, clipped headers, and cells read without their header. The collapse reuses the list anatomy and its semantics. |
| D31 | **Views and pages are Scaffold-free bodies** with header, scroll content and footer regions. The host supplies the `Scaffold`, route, tab or sheet. Only FocusView presents itself (`showPaymentFocusView`, through the existing sheet functions). No router, no app bar, no `Navigator.push` otherwise. | PRD §2 keeps routing with the host. One rule for all eleven layouts. It matches `PaymentSheet`, which already lays out header, content and footer. |
| D32 | **`PaymentSignInView` has no credential input and no free widget slot.** Actions call the host; the footer takes `PaymentLink`s and a footnote only; a test asserts no `EditableText`. | Stripe's SignInView is itself a redirect-to-sign-in screen. The kit never receives secrets (PRD §7, §11). |
| D33 | **Token primitives.** `PaymentBox`, `PaymentInline` and `PaymentIcon` accept only **New** token enums: `PaymentSpace`, `PaymentRadius`, `PaymentTextRole`, `PaymentTextColor`, `PaymentFontWeight`, `PaymentIconSize`, `PaymentKeyline`. Supersedes D16 and D26. `PaymentType` itself gains no roles. | Parity, without opening a raw-value escape hatch that would break B2. |
| D34 | **Naming.** Stripe entries are `Payment<StripeName>` (Img → `PaymentImage`). Renamed classes on `main` (`ExpandableSection`, `StatusBadge`, `NoticeBanner`, `ActionMenu`/`ActionMenuEntry`, `AmountInput`, `ActionTile`/`ActionTileGroup`, `showPaymentSnackBar`) stay for one minor release (removal moved to 0.3.0 by D123): as a `@Deprecated` typedef when the constructor is unchanged, otherwise as a deprecated wrapper. Names only on #1/#4 change freely. Kit-specific names (`InfoRow`, `PaymentSheet` …) stay. Docs slugs follow the Stripe name, with redirects. | One naming scheme that a reader can map to Stripe's sidebar; §9 rule 6 for anything on `main`. |
| D35 | **Inline roles map onto the nine `PaymentType` roles** (§3.2 table); no new roles. | D15 froze nine roles; `lead` and `kicker` would add looks with no second use. Q11 confirms. |
| D36 | **Dates.** `PaymentDateField` and `PaymentDateRangePicker` delegate the calendar to Flutter's `showDatePicker` / `showDateRangePicker` and offer typed entry. The kit formats (`formatDate`, en and id) and validates the date's form; the host supplies ranges, presets and rules. No time-zone math. `IdentityFieldSpec` gains **New** `kind` (`text`, `date`, `choice`). Supersedes D4 and Q1. **Amended by D51/D52/D52a: kit sheets, not Flutter pickers** (UI review P4). | SDK-only, host-owned business rules; the date of birth gets a real date control. |
| D37 | **`PaymentSearchField<T>` is Stripe's combobox**: it filters host options locally, or the host searches remotely through `onQueryChanged`. Single and `.multiple` selection. `PaymentTextField.search` stays the list filter. | Stripe's SearchField picks values from a list; the history search filters a visible list. Two jobs, two names. |
| D38 | **Feedback parity.** Badge `urgent` → `PaymentBadge.urgent` (solid danger), with no new `StatusTone`. Banner types map to tones and gain `onDismiss` (host removes it). Toast gains `pending` and a controller with `update` and `dismiss`; the 30-character limit is guidance. | `StatusTone` stays five values, so every exhaustive switch is untouched. A named constructor makes "urgent but not danger" unrepresentable. |
| D39 | **Charts parity:** `axis`, `grid`, `showLegend`, `inspectable`, `series` (≤ 3; ramp + dash, never tones), `unit` (+ `ChartPoint.measure`), meter `onSegmentPressed` through the legend rows. | Stripe's chart props; the charts decisions (no tone categories, paint-only) still hold. |
| D40 | **Overlay parity.** `PaymentTooltip` gains 12 placements on `OverlayPortal`, plus `type` (label vs description semantics) and `delay`. `PaymentMenu` gains groups, a custom trigger and `onAction`. `PaymentFocusView` gains `size` and `confirmClose`. | Flutter's `Tooltip` only places above or below; `OverlayPortal` is in the SDK. |
| D41 | **`PaymentListItem` replaces `ActionTile`** and gains `value`, `image`, `size` (`standard` 48 / `large` 64) and `id`; **`PaymentList` replaces `ActionTileGroup`** and gains `onAction`. Still no compact density, and still separate classes for switch, checkbox and radio rows. Supersedes part of D19 and Q8. | One public action-row class, not two. Stripe's sizes are both ≥ 48 dp. |
| D42 | **`PaymentImage` takes a host `ImageProvider`.** The kit never constructs a network image. `alt` is required (`''` = decorative). Loading and error states are built in. | B11: no network in `lib`; the D9 error-state gap becomes impossible. |
| D43 | **`PaymentDataTable` works on host rows.** Local paging, selection, sorting and filtering over host-supplied rows (D43 amended 1 Nov 2026, owner approved). Offset and cursor paging use host callbacks. Column reorder/resize not mirrored (D28). | Host owns data and queries; nothing the kit computes changes a total. |
| D44 | **`PaymentOnboardingView.completed`** shows a completion state and calls `onCompleted` once. There is no kit timer. Phone layout: a step header plus a collapsible task list. | B11 (no kit timers that act on their own); the host owns navigation. |
| D45 | **Confirm on phones is a bottom sheet.** Below 600 dp `showPaymentConfirmDialog` presents a bottom confirm sheet: title, message, then actions stacked top-down at full width with centered labels, destructive or primary on top and Cancel below. 16 dp on every edge at every text scale, plus the bottom safe area. Scrim, swipe down, Back and Escape resolve `false`; Cancel gets first focus when the action is destructive. At ≥ 600 dp: a centered dialog with one row of equal-width buttons, confirm trailing. API unchanged (`Future<bool>`). Owner decision, UI review 1 Nov 2026 (issue #45). *The 600 dp test is the window's shortest side, so a phone in landscape keeps the sheet (D92).* | The label-fit rule gave one question two layouts (side by side in English, stacked in Indonesian and at 200%). One layout everywhere, thumb reach, the iOS action-sheet convention for confirming an action the person started, and the same stacking as ViewFooter, sign-in, status and authorize. |
| D46 | **Spacing scale stays 4 / 8 / 12 / 16 / 24 / 32 on the 8 base** (8 pt grid with 4 pt half-steps). `block` (12) is valid. Every spacing value goes through `PaymentTheme.space`; one role uses one value; values that are not multiples of 4 (7, 22, 62) are fixed. Component sizes on the 4 grid (36, 52, 60) are allowed. Owner decision, UI review 1 Nov 2026 (issue #50). | Removing 12 would touch about 100 sites and change the look for no user benefit; Stripe "small" maps to 12. What the eye catches is one role using two values, not 12 itself. |
| D47 | **No warning button.** `PaymentButtonVariant` stays primary / secondary / quiet / destructive (Stripe's set). A warning is a state shown by `PaymentBanner`, `PaymentBadge` or a toast next to the action; the button's label says what happens. Owner decision, UI review 1 Nov 2026. | A coloured button would mix state into action and needs two real uses that differ in meaning (§9); none exist. |
| D48 | **Banner layout and the payment-amount rule.** Actions align to the text column; the close target overlaps padding and never grows the title row. A banner about a changed payment amount states old → new and has no `onDismiss` while the payment is open. Owner decision, UI review 1 Nov 2026 (issue #52). | The 48 dp close target and the link's box left a ~35 pt gap, and the action sat under the icon. Hiding the only "total changed" cue before paying is unsafe. |
| D49 | **Tooltips open on tap and hold one line.** `PaymentTooltip` opens on tap as well as hover, long press and focus; it holds one-line, non-interactive hints. An info icon never has a no-op `onPressed`. Explanations longer than one line ("Why this?") open a bottom sheet. Owner decision, UI review 1 Nov 2026 (issue #53). | On a phone a long press is undiscoverable; the fees ⓘ did nothing on tap. Sheets match D45. |
| D50 | **Search on phones is a full-height sheet.** Below 600 dp `PaymentSearchField` opens a full-height search sheet (field on top, 48 dp result rows, keyboard below; multiple selection has a full-width Done). At ≥ 600 dp an anchored, elevated list that doesn't push the layout. Owner decision, UI review 1 Nov 2026 (issue #54). *The 600 dp test is the window's shortest side, so a phone in landscape keeps the sheet (D92).* | The inline list was barely visible (hairline, same fill, no elevation), pushed content and could sit under the keyboard; `PaymentSelect` already uses a sheet. |
| D51 | **Custom date range is a kit calendar sheet.** "Custom range" opens a kit range calendar in a full-height `PaymentSheet` with a pinned footer (range summary, full-width Apply, Clear) and typed entry from the header; presets align to the text column; hosts pass `lastDate: today` for history. Amends D36 for the range calendar. Owner decision, UI review 1 Nov 2026 (issue #55). | Flutter's stock picker put the only action in a small grey corner "Save", ignored kit colours, left the safe area unpainted and hid typed entry. |
| D52 | **Single date field uses a kit date sheet.** `PaymentDateField` replaces Flutter's `showDatePicker` with a kit sheet and a full-width "Choose date" action; date of birth opens with typed entry first (DD/MM/YYYY, Q12); the picker respects large text. Owner decision, UI review 1 Nov 2026 (issue #56). Amends D36. | The stock dialog was grey Material with corner "Cancel / OK", opened date of birth on today, hid typed entry and truncated the month at 200%. |
| D53 | **Wide screens use a centered content column.** At ≥ 600 dp app pages sit in a column about 600–640 dp wide; phones are unchanged. Owner decision, UI review 1 Nov 2026 (issue #57). | On iPad the phone layout stretched to 712 pt: labels and amounts ~700 pt apart, half the screen empty. |
| D54 | **One primary per surface.** A screen, sheet or dialog has at most one primary button: its completion action. A button that only opens another surface is secondary. Equal-weight secondaries only for peer alternatives with no default (Share / Download). Owner decision, UI review 1 Nov 2026 (issue #61). | The sheet specimen's "Done" and the page's "Open sheet" shared one weight, so nothing read as the main action. |
| D55 | **Menus on phones are a bottom action sheet.** Below 600 dp `PaymentMenu` opens a bottom action sheet: full-width 48 dp rows, the destructive item last and separated, Cancel at the bottom. At ≥ 600 dp the anchored menu stays. Owner decision, UI review 1 Nov 2026 (issue #61). *The 600 dp test is the window's shortest side, so a phone in landscape keeps the action sheet (D92).* | The anchored menu ran to the screen edge and misaligned items without icons; matches D45 and D50. |
| D48a | **Banner anatomy** (amends D48). Icon 20 dp, centred on the title's first line; title, message and actions share one text column (title → message 4, message → actions 8); close centred on the first line, its 48 dp target overlapping padding; at most one small secondary button plus one link (link to navigate, button to operate); padding 12. Owner decision, UI review 1 Nov 2026 (issue #52). | One answer to "where do icon, text and action go" for every tone. |
| D52a | **Date picker by purpose** (amends D52). Far dates (date of birth, card expiry) open with typed entry and an iOS-style scrolling wheel (day / month / year, or month / year); near dates use the calendar grid; ranges use D51's scrolling month calendar. Owner decision, UI review 1 Nov 2026 (issue #56). | A wheel reaches a distant year in one flick; a grid shows weekdays for near dates; a wheel cannot show a range. |
| D56 | **Row alignment.** In a single-line row, title, value and trailing control share one vertical centre; in a multi-line row the leading icon and the trailing control centre on the title's first line. Owner decision, UI review 1 Nov 2026 (issue #62). | `PaymentListItem` aligned to the top, so a 48 dp "Change" button sat ≈14 pt below its title; same rule as D48a. |
| D57 | **References and IDs in rows** (transaction ID, VA number, order reference) are monospace text without a fill, end-aligned with the other values, with a copy action. The large VA number keeps its emphasis and copy action. The filled code block is for multi-line technical text only. Owner decision, UI review 1 Nov 2026 (issue #62). | The grey chip read as a disabled field and started mid-row in the property list. |
| D58 | **Exact values on mobile charts.** The latest point or bar is selected at rest: a guide line runs from it to one label in a band above the plot with the exact amount ("29 Okt · Rp420.000", tabular). Tap or drag selects another point or bar. Series of ≤ 12 points draw a small marker on every point. No permanent label on every point. Applies to line and bar charts. Owner decision, UI review 1 Nov 2026 (issues #62, #63). On touch, a drag returns to rest when the finger lifts, and a second tap clears a tapped period (D79). | People must read the exact amount, not estimate it from a dot; one label survives 200% text and Indonesian where per-point labels collide. |
| D59 | **Button width.** On phones, full width only for actions that finish or advance the task in a footer, sheet or dialog (D45, D54). Page-header actions and actions inside rows, cards, banners, state messages and tables hug their label. Owner decision, UI review 1 Nov 2026 (issue #63). | A full-width header action ("Download statement") would read as the screen's main step and push content down. |
| D60 | **Table rows on phones** render like a property list: label left, value on the one value edge, money in tabular figures; the row title and its ⋮ share the first line (D56). Owner decision, UI review 1 Nov 2026 (issue #63). | Rows mixed inline "Status: Pending" with an amount floating in its own column short of the value edge. |
| D61 | **Sign-in is an account-linking screen:** both app tiles, one specific headline ("Masuk dengan Ruang Bayar"), a visible can / cannot list, one legal sentence with inline links, and a pinned footer with a short primary ("Lanjutkan") and a quiet "Batal". Owner decision, UI review 1 Nov 2026 (issue #63). | The old screen was generic, hid what the app can see, competed with two bold legal links and lost its action below the fold on small phones at 200%. |
| D59a | **The header holds navigation, not the priority action** (refines D59). On phones a page header keeps only navigation and optional actions: one action sits on the title row as a link with › ("Laporan ›") because it opens another screen; more than one go behind ⋮ (D55 action sheet). Owner decision, UI review 1 Nov 2026 (issue #64). Large-text page-link overflow is refined by D83. | A lone outlined button under the title read as neither navigation nor the main step; two hug buttons left a ragged end. |
| D62 | **The priority action sits at the bottom.** On phones, any screen with a primary or priority action pins it in a bottom footer: full width (D59), at most one quiet secondary under it, bottom safe area included. Payment-path screens (checkout, authorize, status, KYC, receipt) and detail screens (transaction detail: "Lihat struk" primary, "Laporkan masalah" quiet) follow it. Inside the payment flow the app's tab bar is hidden. D84 extends this to pushed detail screens. Owner decision, UI review 1 Nov 2026 (issue #64). | Thumb reach: the confirm button sat ~40% from the top over an empty half screen, and the main action jumped between bottom and middle within one payment. Hiding the tab bar returns the space small phones lose (#58). |
| D63 | **History leads with the list.** On the history screen the transaction list comes first at every text size and locale: header, then filters (date range, chips), then the list, then the spending chart and the month's figures. No large-text mode and no chart toggle. Owner decision (delegated), UI review 1 Nov 2026 (issue #58). | The screen's job is finding a payment. Folding the chart behind a "Show chart" toggle at large text adds a mode that hides content; a first row that only peeks still leaves no transaction on the first screen at 200% on an iPhone SE; moving search and date range below the list puts the filters below what they filter. Cost: at normal text the chart is no longer the first thing seen; the full report stays one tap away via "Laporan ›". |
| D63a | **History filters on one line** (refines D63). At every text size and locale the date range is a calendar `PaymentIconButton` at the end of the search line (`PaymentDateRangePicker.button` in `TransactionHistory.searchActions`), not a labelled field above the search. Its tooltip and spoken name is the date-range label ("Rentang tanggal" / "Date range"); it fills with the accent and reads as selected while a range is set, and opens the kit's presets and range sheet (D51, D52a). The range shows as the active-filter chip ("Tanggal: …" with ×). With the button beside it, the search shows its label as the placeholder at every size, not above the box; the label stays its spoken name. No large-text mode. Orchestrator decision, UI review 1 Nov 2026 (issue #58). | D63 alone left no whole row on the first screen of an iPhone SE at 200% (row from 532 pt en, 476 pt id, tab bar at 603); the button alone still cut the English row's badge at 603, so the label became the placeholder (the one further step the decision allowed). Filters stay above the list in one row; the field's value repeated the chip; search with a filter button beside it is a common payment-app history pattern; it saves about 140 pt at 200% (less at 100%). Cost: an icon is less discoverable than a labelled field (tooltip, semantics and the chip mitigate it); a placeholder is gone once the customer types (the magnifier, the query and the search chip remain); it needs an additive kit slot. |
| D64 | **Platform scope.** Phase 1 platform targets: iOS on iPhone and iPad, Android phones and Android tablets. Web is documentation only (the docs site and its Flutter gallery preview at `/play/`); it is not a product target, so it gets no web-specific design or fixes. Desktop (macOS, Windows, Linux) is out of scope. Tablets use the wide-screen rules already here: the centred 640 dp column (D53), the ≥ 600 dp dialog (D45), the anchored menu (D55) and the hug footer (D59, D62). The UI review so far (D45–D63a) was verified on iOS (iPhone 16 Pro, iPhone SE, iPad mini). Phase 1 platform verification is complete only after Android phones and an Android tablet receive the same capture, review and fix pass. That pass is planned next. Owner decision, 1 Nov 2026. | The PRD never stated target platforms. The kit is pure Flutter, so it can run anywhere, which made "can run on" easy to mistake for "we design and verify for". |
| D65 | **Reduced motion reads both platform flags.** `PaymentMotion.reduced` is true when `MediaQuery.disableAnimations` is true or `PlatformDispatcher.accessibilityFeatures.reduceMotion` is true. Video autoplay also requires `accessibilityFeatures.autoPlayVideos`. No new API. Orchestrator decision (M1), motion review 2 Nov 2026 (F1; issue #94). | iOS delivers Reduce Motion only as `reduceMotion`, never as `disableAnimations`, so B9 did nothing on iPhone and iPad. Reading `dart:ui` state fixes it for every host with no host code and isn't a platform-channel call (B11). A host can still force reduced motion on but can't opt out of the OS setting, the safe direction. |
| D66 | **Reduced means zero.** Under either flag every kit duration is 0 and every scale is 1; there is no cross-fade variant. Orchestrator decision (M2), motion review 2 Nov 2026 (F1, F2; issues #94, #97, #100). | B9 stays literal and testable with one helper (`expectStill`). A payment UI loses nothing by being instant; Apple's cross-fade variant would need two reduced modes and twice the tests. |
| D67 | **SDK motion: gate where the API allows, name the rest.** Every kit call site where the SDK offers an API follows the tokens and reduced motion: dialog `animationStyle`, toast, sheets. The rest are named SDK exceptions in §3.7: the Checkbox and Switch stroke and thumb, the ink ripple and sparkle, the pressed-highlight fade, the InputDecorator label float, the Slider thumb and the phone Drawer panel. Toasts follow D77 (the newest wins) and D78 (a motion change clears the snack bar queue). Reduced motion shows the newest toast immediately. Replaced legacy controllers close with `hide`. Orchestrator decision (M3), motion review 2 Nov 2026 (F2, F8; issues #99, #100). | Honest and small. Rewriting Material controls the kit deliberately reuses would be a large rewrite. Cost: B9 isn't absolute for those widgets, and on iOS nothing compresses them. |
| D68 | **The drawer rule covers items, not the panel.** "No motion for drawers" means drawer items and selection. The phone drawer panel keeps the platform slide and its edge-swipe gesture, as a D67 SDK exception. Orchestrator decision (M4), motion review 2 Nov 2026 (F2; Motion page in issue #100). | Matches a native Android drawer and keeps a gesture that is already tested. One PRD sentence changes; decisions.md already said "drawer items". |
| D69 | **Full-width content swaps fade only.** Full-width status content swaps with a fade at `enter` / `exit`, with the height eased by `AnimatedSize` (`enter`, `easeInOut`); zero under reduced motion. `fadeScale` is for compact elements only, and §3.7 says so. Orchestrator decision (M5), motion review 2 Nov 2026 (F4; issues #95, #96). | Scaling the full-width status band moved its edges about 8.5 dp and slid the title sideways, the "don't scale wide slabs" reason full-width buttons don't scale on press. The tone and the live region already carry the change; the eased height stops the jump when the title's line count changes. |
| D70 | **`fadeRise` rises a fixed 8 dp and has a back mode.** The rise is 8 dp on every screen, as §3.7 already said; the back mode fades only, with no rise. Orchestrator decision (M6), motion review 2 Nov 2026 (F5; issue #95). | The builder slid 2 % of the child's height: about 13 dp on an iPhone SE and 25 dp on an iPad Pro for a full-screen step. It is unreleased, so the change needs only a changelog line. |
| D71 | **Example flow steps show direction.** The example flow's switcher is direction-aware: forward fades and rises 8 dp, back fades only. The outgoing step fades in place in either direction. Home and parent returns also fade when a scenario skips their earlier steps. A return removes the departed step from the path. Status to intro, identity or documents starts a new KYC pass and goes forward, whether or not the destination was visited. The departed status is removed even when the new pass starts at an unvisited step. `PopScope` stays. Moving the hierarchical steps (account pages, history → detail, KYC steps) to `Navigator` routes for iOS edge-swipe and Android predictive back is deferred (issue #107). Orchestrator decision (M7, option a now), motion review 2 Nov 2026 (F5, F14; issue #105). | Small, and keeps `flow_test` stable now. Native back is real value but a large coordinator change, so it is tracked rather than lost. |
| D72 | **Press feedback belongs to the host's theme.** The host's `ThemeData.splashFactory` owns the press splash, and the kit inherits it. The example sets `NoSplash` on iOS and keeps `InkSparkle` on Android; the Focus page documents it. Orchestrator decision (M8, option b), motion review 2 Nov 2026 (F9; issue #106). | Material 3 ripples on iPhone and iPad, where native controls highlight without a ripple. The theme stays host-owned, and the kit changes in one place only. Cost: hosts that don't read the docs keep ripples on iOS. |
| D73 | **No kit haptic API.** Existing callbacks map to native haptics: press → Pay/Confirm `onPressed`; copy success → `onCopy`; selection → `onChanged`; success or error results come from the host. Charts expose an optional `onSelectionChanged` for scrub ticks. SDK `Feedback.forTap` and `Feedback.forLongPress` stay, noted under B11 as SDK-owned. Orchestrator decision (M9), motion review 2 Nov 2026 (F11, F15; issue #104). | B11-clean with a minimal API. A feedback-event vocabulary can come later if hosts ask for it. |
| D74 | **Numbers don't animate.** Amounts, balances, countdowns and totals change in place with tabular digits; they never count or roll. The only allowed motion is the existing `quick` cross-fade of the action-bar total after a re-quote, using `easeOut` for both fades (#102). Orchestrator decision (M10), motion review 2 Nov 2026 (records current behaviour; Motion page in issue #95). | A payment amount must never show an intermediate wrong value. |
| D75 | **No spring token.** Sheets keep the curve tokens. The SDK bottom sheet already carries the release velocity into its fling and can be interrupted. Orchestrator decision (M11), motion review 2 Nov 2026 (records current behaviour; Motion page in issue #95). | No gain to justify re-implementing a tested SDK sheet. Cost: no rubber-band past the top, which is SDK behaviour. |
| D76 | **Unknown upload progress under reduced motion shows the busy glyph.** When progress is unknown and motion is reduced, both upload widgets show the static busy glyph beside "Uploading…" and no bar value; known progress stays a determinate bar. In both widgets the badge carries the upload label and the known percentage; the bar adds no semantics node (review fix, #97). Unknown progress has no semantics value. Orchestrator decision (F7 rule, option 1), motion review 2 Nov 2026 (F7, F2; issue #97). | The document slot showed unknown progress as a 50 % bar, a false claim in a KYC upload, and the capture field's indeterminate bar ignored reduced motion. An empty track would still read as "0 %"; the glyph is already the kit's reduced busy treatment. |
| D77 | **The newest kit toast wins.** Showing a kit toast replaces every kit toast that is showing or waiting, with normal or reduced motion. Toasts never wait behind another toast's reading time. The toast on screen leaves at `exit` and the new one enters after it; with reduced motion the swap is instant. A replaced toast that is still waiting never appears: when it reaches the front, the kit removes it before its first visible frame. A replaced controller ignores `update` and `dismiss`; its `closed` completes when it leaves, and legacy controllers close with `hide`. Owner decision, 2 Nov 2026 (issue #114). | A toast that waits 4–10 s behind an older one reports stale state. Flutter animates one snack bar at a time, so the old toast exits before the new one enters, as Android's snackbar manager does. Removing it at once would make every replacement a hard cut. |
| D78 | **A motion change clears the snack bar queue.** When the snack bar animation style changes (reduced motion turns on or off, or the first kit toast on a messenger replaces the SDK's default timing), the kit empties the queue before it shows the new toast. It removes the bars it can reach with `hide`, then calls `clearSnackBars()` and removes the current bar. Host snack bars are included: a waiting host bar is dropped and its `closed` never completes. Kit toasts dropped this way still complete `PaymentToastController.closed`. A dropped waiting legacy `showPaymentSnackBar` controller uses the SDK future, which never completes. Owner decision, 2 Nov 2026 (issue #117). | The SDK disposes its one snack bar animation when the style changes. A bar still waiting keeps the disposed animation and never closes, and every later bar waits behind it (#117). Flutter can't remove one waiting bar, so clearing is the only way to empty the queue. Cost: a host that mixes its own snack bars with kit toasts loses its waiting bars when reduced motion changes. |
| D79 | **Touch scrubs return to rest on lift.** On touch, a drag follows the finger, and the chart returns to rest when the finger lifts or the pointer is cancelled; `onSelectionChanged` reports `null`. A tap without a drag selects its period and keeps the label; a second tap on the same period clears it. A mouse is unchanged: hover selects, a click selects without clearing, and leaving returns to rest. Applies to line and bar charts; the sparkline keeps its tap toggle. Orchestrator decision delegated by the owner, 2 Nov 2026 (issue #122). | Native charts (iOS Stocks and Health, Swift Charts `chartXSelection`) show a selection only while the finger scrubs. A phone has no hover, so a tap keeps its label until the next tap. D58's "leaving returns to rest" now covers the end of a touch scrub. |
| D80 | **Keep host-themed toast close icons inside the ink pill.** Suppress the SDK outer close button and render its themed equivalent after the content and action, preserving baseline geometry, localized tooltip, 48 dp target and legacy `dismiss` close reason. A toast mounted live stays painted through exit rebuilds; only a toast superseded before mounting is blank. The outer clip is square so it cannot cut rounded pill corners. Orchestrator decision, third review of #125 (issue #127). | Moving the pill into content left the SDK close button outside its surface. Capturing superseded-on-mount separates an unseen waiting toast from a visible toast that is leaving. |
| D81 | **Docs captures are Android-only.** Capture on the Android phone (360×640 dp, dpr 2) and landscape tablet (1280×800 dp), using `android_` names. This supersedes D27's `ios_` capture prefix and the iPhone simulator wording in §10, without changing D64 platform scope. Owner decision, 2 Nov 2026 (#130). | Docs production runs on the owner's Windows host; Android layer capture avoids the stalled surface-conversion handshake. |
| D82 | **Catalog specimen crop.** Render phone specimens on a tall virtual 720 px-wide physical view at dpr 2, with height calculated from measured app-bar and gallery bottom insets to leave 1200 dp visible. Crop to the `ValueKey('specimen:<caption>')` wrapper, below the app bar, with a 1200 dp height cap. Overlay and state captures use the real phone size; flow captures omit the status band measured from the view's top padding. Tablet flow captures use native 1280×800 dp landscape; tablet specimens use the same tall virtual view at native tablet width and device pixel ratio, retaining the 1200 dp crop cap. Approved docs-visuals plan, 2 Nov 2026 (#130, #131). | Keyed specimens avoid ancestor ambiguity and oversized blank crops, while real-size overlays preserve their layout. |
| D83 | **At large text, a page link that does not fit goes behind ⋮.** At large text, when a non-external page link cannot fit beside the title, it becomes the first item in the header’s ⋮ menu (the D55 action sheet on phones), merged with any other actions. At normal text a non-fitting link keeps its own line. External links always keep their own line so the external-navigation cue stays. Refines D59a and D63a. Orchestrator decision C2(b), Android UI pass, 2 Nov 2026 (#141). | At 360 dp and 200%, “Transactions” plus “Statement ›” took two header lines and the tab bar cut off the first row’s badge. D63 and D63a were verified on a 375 pt iPhone SE. Moving the link saves about 56 dp; the statement is one tap deeper. No large-text mode (D63). |
| D84 | **Detail screens hide the tab bar.** On phones, hide the app tab bar on screens pushed from a list or the account menu: transaction detail, statement, fees and account settings, matching the payment flow (D62). Lists and tab roots (overview, history) keep it; Back returns to a screen that shows it. The side rail at ≥ 840 dp is unchanged. Align with #107. Orchestrator decision (C3, option a), Android pass, 2 Nov 2026 (#142). | At 360×640 with 3-button navigation, a pinned footer plus tabs left about 312 dp for detail content; at 200% only the title showed. Hiding tabs gives back about 80 dp. |
| D85 | **The host styles the Android system bars.** The kit sets no SystemUiOverlayStyle. The example wraps the app in `AnnotatedRegion<SystemUiOverlayStyle>`: transparent navigation bar and divider, systemNavigationBarContrastEnforced: false, and navigation icon brightness from the resolved app theme. The app bar keeps control of the status bar. Concepts/Theming documents the host pattern. Applies B11. Orchestrator decision C4(a), issue #140. | On Android 15+ edge-to-edge, the contrast scrim follows the window theme rather than the in-app ThemeMode, leaving a light strip under dark screens in three-button navigation. System chrome is host-owned (B11). |
| D86 | **Docs decision guides are tables; screenshots show at real phone size.** A "which token or variant when" guide is a two-column Markdown table (condition, then token or variant), with "Use the first row that matches" where order matters. It is never a fenced text block. Diagrams and verbatim text may stay fenced. A phone capture in `<Screens>` displays at up to 22.5 rem, its 360 dp width at 1:1. It shares a row when there is room and wraps instead of shrinking on narrow columns. Tablet captures use the full column. Chart component pages lead with their cropped `_variants` specimen, not the full-screen gallery capture. Applies D82. Docs readability fix, 2 Nov 2026 (#182, #183). | Guides in code fences showed a copy button and scrolled sideways (Color: a 90-character line). Captures were fixed at 240 px, about 0.67 of real size, so labels became unreadable. The Sparkline page opened with fixture chips, an unrelated ChartModule and the nav bar. |
| D88 | **A toast's action wraps under its message when it doesn't fit.** At large text (above 1.5×, `PaymentType.isLarge`), the action moves to its own line under the message when the message would need more than one line beside it. At any text size it does so before a word would break. The wrapped action sits on the end edge of the message column, and keeps its 48 dp target. The themed close button (D80) stays in the first-line band, centred on the first line, also when the action does not wrap. Nothing else about the pill changes: same rounded corners, ink and close colour. Applies B4, refines D56 for the toast. Orchestrator-authorized implementation choice, B3 batch, 2 Nov 2026 (#128). | At 320 dp and 200% with an action and a themed close icon, the message column beside the icon, action and close was about 40 dp wide. "Payment of 120 sent to Alex" grew the pill to 904 dp on a 640 dp screen, clipped by the snack bar slot. `InfoRow` already wraps its value the same way at large text. Not chosen: capping lines with a scrolling bar, which hides part of the message. |
| D89 | **The toast's snack bar animation runs 1 µs under reduced motion.** Under reduced motion the kit passes a 1 µs `snackBarAnimationStyle` each way, not `AnimationStyle.noAnimation`. A toast or host snack bar shows and leaves within two device frames; a swap shows the old bar, one blank frame, then the new bar. No frame paints an in-between value. Refines D66 ("reduced means zero") and the reduced-motion swap in D77 and D78 for the toast only. B9 for the toast's show and leave is checked by `expectToastStill`: still after two frames, each bar fully shown or hidden on every frame. Other kit motion keeps zero. Orchestrator decision, B3 batch, 2 Nov 2026 (#126). | At zero, `ScaffoldMessengerState.hideCurrentSnackBar` (Flutter 3.44.6) dismisses synchronously and starts the waiting bar. That bar completes before the SDK clears the old reading timer, so debug builds fail `_snackBarTimer == null` (`scaffold.dart:409`). It fired when a kit toast closed with a host bar waiting, and when a host bar timed out with another waiting on the zero-duration animation a kit toast left behind. The screen-reader hide jumps to zero, so both directions need the delay. Tested: zero entrance with a 1 µs exit still fails the screen-reader case. Cost: one extra frame per change, and toast B9 is checked over two frames, not one. |

| D90 | **Long catalog specimens continue in ordered parts.** A keyed specimen taller than D82's 1200 dp cap is not cut off. The first image keeps its name and its D82 crop; continuation images `<name>_part2`, `<name>_part3` and so on follow in reading order. Each part is at most 1200 dp tall and repeats the last 64 dp of the part before, and the last part ends at the specimen's 16 dp bottom margin. The capture harness measures the overflow and scrolls the gallery for each part; the driver deletes a name's older parts when it writes that name's first image. `pnpm screens` lists the parts under their first image's `screens.json` entry (`parts`, each with width and height) and deletes part WebPs no entry lists. `<Screen>` shows every part after the first image, light and dark sets separately, with "Part n of N" alt text and a caption note. `pnpm check:pages` fails on a missing or unlisted part and on a phone catalog image over the cap. The 1200 dp cap and the real-size overlay and state captures are unchanged. Extends D82. Orchestrator scope B4, 2 Nov 2026 (#172). | Eleven 200% and long specimens stopped at the cap and hid examples. Raising the cap would make one image up to 5,382 dp (about 10,760 px) tall, too long to read on a page and heavy to load. Overlapping parts keep every image bounded and repeat any row cut at a seam. |
| D91 | **On phones at large text, history's status filter is a button on the search line.** Below 600 dp and above 1.5× text (`PaymentType.isLarge`), `TransactionHistory` drops the status tab row and puts a 48 dp filter `PaymentIconButton` at the end of the search line, after the host's `searchActions` (D63a). Its tooltip and spoken name is "Filter by status" / "Saring menurut status"; its spoken value is the current filter. It opens a `PaymentMenu` (the D55 action sheet on phones) listing every filter, the current one with a check. While a filter other than All is set, the glyph fills and takes the accent and the button reads as selected, like the date-range button. The search line keeps the placeholder label (D63a). Normal text and wide screens keep the tabs. At large text every page header's gap to the body (`ViewHeader` bottom padding) is `related` (8 dp) instead of `group` (16 dp), at every width: the title's tall line already leaves room under the glyphs. Every filter stays one tap away and the active filter still shows as a host chip; it is the same list in the same place, not a separate large-text mode (D63). No public API change; one new kit string. Refines D63a and D83. Owner decision to fix, not accept 360 dp, 3 Nov 2026 (#161). | After D83, at 320 dp and 200% (Android's smallest "largest display size"), the first row's badge was still 25.8 dp (gesture) and 47.1 dp (3-button) under the app's tab bar. The tab row and its gap take 56 dp; the header gap gives 8 dp more, so a whole row clears with three-button navigation. A smaller title role saves nothing, because the ⋮ target already sets the title row's 48 dp. Not chosen: accepting 360 dp as the target; hiding the search box behind a button (search is the main way to find a payment). Cost: the status filter is one tap deeper on phones at large text, and the search box is 56 dp narrower there, so its placeholder ellipsizes sooner; large-text page headers sit 8 dp closer to their body. |
| D92 | **Overlays choose the phone or wide pattern by the window's shortest side.** The confirm (D45), search (D50), menu (D55) and focus view use the phone pattern when the window's shortest side is under 600 dp, and the wide pattern otherwise. A phone in landscape (640 × 360 dp) keeps the bottom confirm sheet, the full-height search sheet, the menu action sheet and the bottom focus view. Tablets (shortest side ≥ 600 dp) keep the wide patterns in both orientations, as D64 states. One shared rule (`isCompact`); content layouts that fit the available width (footers D59/D62, tables, the D53 column) still compare width. Amends the "below 600 dp / at ≥ 600 dp" wording of D45, D50 and D55. Orchestrator decision with the owner's lean, option (a), 3 Nov 2026 (#147). | Phone-landscape captures on the Android API 37 phone (640 × 360 dp), width rule: the anchored search list ran under the tab bar and the gesture bar with two results visible, and a software keyboard would cover it; a four-item menu filled the full height and covered its own ⋮ trigger; at 200% the 400 dp dialog cut the sign-out message after two lines with no scroll cue; the 420 dp side sheet left a 220 dp strip of scrim. A 360 dp-tall screen is a phone held sideways, not a tablet: reach, keyboard and content height follow the phone. |
| D93 | **The example flow's hierarchical steps are `Navigator` routes.** Supersedes D71's deferral of M7b (issue #107). `FlowScreen` hosts a nested pages-based `Navigator`; `DemoCoordinator.routeStack` derives its pages from the current step, each entry's parent being the step its back action returns to. The account pages, history → detail, the KYC steps, KYC status and checkout are each a route with the platform page transition: the Cupertino edge swipe on iOS and predictive back on Android (`android:enableOnBackInvokedCallback="true"`). A route the person pops tells the coordinator, which takes the same back action as before. The payment steps from confirm through the receipt share one route and keep D71's in-place switcher, with `PopScope(canPop: false)`: no swipe, back ignored while authorizing, and a confirmation before leaving an unresolved payment. Reduced motion makes push and pop instant and finishes a running transition next frame; a swipe still follows the finger. Back and back gestures leave the flow alone while another tab shows. The demo-tools sheet, the fixture sheet and the camera screen stay on the root navigator. The tab bar still follows the coordinator's step (D84), so after a swipe back to a tab root it appears on commit. D71's direction rules now apply only inside the payment route. A route that is leaving stays mounted for its exit transition and may rebuild after the coordinator has moved on (Done clears the receipt; an account switch clears the quote), so each step screen renders from a copy of the quote, method, attempt and receipt it last showed; the coordinator still clears its own data at once. Orchestrator decision, 3 Nov 2026. | Native back is what people expect on every hierarchical screen; the coordinator stays the single owner of flow state, and the payment guard is unchanged. |
| D94 | **Content handoffs move with the existing motion recipes.** Extends the §3.7 uses (issues #196–#199). Onboarding's loading → task → done swaps use `fadeRise` (`enter` in, `exit` out, `topLayout`), and the done mark settles in with `fadeScale`. Skeleton → content at the loading → ready step uses `fullWidthSwap` in `TransactionHistory`, `PaymentOverviewPage`, `PaymentDetailPagePropertyList` and `PromoSlot`; the swap stays only for that handoff, so ready-state data changes (search, filter, new data) stay instant, height included, and going back to loading is instant. `PromoSlot` state changes, including the `collapseWhenEmpty` collapse, and the `PaymentOnboardingView.error` slot use `fullWidthSwap`. `PaymentTaskList` status marks use `fadeScale` over `quick`, as the copy glyph does. No entrance on first build; instant under reduced motion, including a swap already running when it turns on; leaving content takes no taps or focus. A skeleton handoff to shorter content keeps the swap until both fades and the height ease finish. `ChartModule` keeps an instant plot swap: its plot slot has a fixed height, and the swap's loose stack would change how a chart sizes in its tight slot. A banner the host adds or removes is the host's to animate with `fullWidthSwap`. No new tokens or public API. Orchestrator decision, 3 Nov 2026. | Content arriving or leaving no longer jumps the layout below it, and a finished step or task reads as progress; frequent ready-state changes stay instant because they carry data, not a moment. |
| D95 | **A kit toast floats above the pinned kit footer on screen.** Every `PinnedFooter` band (view and page footers, `ActionFrame`, the action bar, the KYC capture footer) registers while mounted. When a toast shows, its bottom margin is `group` plus how far the tallest footer on the current route reaches below the snack bar's resting edge, so the pill sits `group` above the footer's hairline and never covers its actions. The resting edge is measured on the scaffold that shows the snack bar (the root of nested scaffolds under the same messenger), as that scaffold places it: above its bottom navigation bar, floating action button, safe area and keyboard. A footer that is already clear, such as an action bar in `Scaffold.bottomNavigationBar`, adds nothing (#204 R1). A footer counts when it is on the current route, under an enabled `TickerMode` and inside a `Scaffold` of the same `ScaffoldMessenger`; footers in modal sheets have no scaffold and don't count. The margin is read when the toast shows; a footer that appears or leaves while a toast is up does not move it. Side margins, shape and D77–D89 behaviour are unchanged. No public API change; no platform call (B11). Orchestrator-assigned fix, 3 Nov 2026 (#202). | The kit's footers pin at the bottom of the body, not in a `Scaffold.bottomNavigationBar`, so the floating snack bar landed on them: it covered the quiet secondary action ("Report a problem", untappable while shown) and butted against the inverse primary button, reading as one block. Not chosen: a `ScaffoldMessenger` per footer frame, which would split D77's one-toast queue and the reduced-motion style per screen region. |
| D96 | **Primary `PaymentLink`s are underlined.** The primary variant keeps heading weight and `accent`, and adds the underline the secondary variant already had, so a link never depends on colour to read as one. Weight stays constant across states; the 48 dp target and the text-action edge (#65) are unchanged. The toast action (ink surface) and the header's `HeaderLink` (with its › glyph) are separate widgets and stay as they are. Orchestrator-assigned fix, 3 Nov 2026 (#201). | With a monochrome accent, as in the example theme, "Change" in a `PaymentSection` header was identical to the section title. B2's link-text role keeps `accent`; the underline is the non-colour cue (WCAG 1.4.1). |
| D97 | **On the data table's toolbar, batch actions keep one line beside the count or drop under it.** The selection count and the batch `PaymentButtonGroup` share one 48 dp band, like Select all and Sort. The actions keep their one-line natural width on the end edge when that fits beside the count's one-line width; otherwise they drop under the count, `related` below its band, with the full width to lay out in (and the group's own overflow menu if even that is too narrow). A label never wraps inside a button beside the count. The count stays a live region with tabular figures. The button group's max intrinsic width no longer counts its hidden ⋮ trigger unless a destructive action always needs it, matching its layout. Applies B4. Orchestrator-assigned fix, 3 Nov 2026 (#203). | The count was `Expanded` and the group `Flexible`, so the two split the row and "Download selected (10)" wrapped onto two lines at 360 dp, reading as stacked rows. The demo label drops "(n)", since the count already shows it. |
| D98 | **Package foundation with layered customization and composition.** Shared semantic defaults, scoped family themes where needed, variant/size choices, typed instance styles, and slots/builders follow the §2 customization contract. Host overrides are a documented boundary; B2 governs kit-owned defaults. Accessibility, interaction protection, payment invariants and B11 remain enforced. Review all visual families, migrate in batches starting with Button, preserve compatibility/default rendering, and prove two host checkout compositions. Approved direction; family review and host adoption implemented (D100–D103; [family disposition](decisions.md#d98-family-disposition)); combined tests, Android light/dark captures and independent review passed locally on 3 Nov 2026 (not published or deployed). Owner decision, 3 Nov 2026. | Theme alone cannot change every local appearance or internal structure. Unrestricted style forwarding can break states and accessibility; adding style/builders to every API adds unnecessary complexity. |
| D99 | **Documentation hierarchy.** PRDs define scope, stories and acceptance; the daily design-system guide derives active rules and navigation. The §8 register keeps traceable decisions, including amendments and supersession; component docs describe shipped APIs. Historical plans stay labelled in place with stable links. Owner-agreed documentation organization, not a new runtime requirement. | Separate requirements, shipped behavior and history so maintainers can find the current rule without reading the full record. |
| D100 | **Button customization pilot.** `PaymentButtonStyle` supplies enabled fill/foreground, secondary outline, radius and heading typography. `PaymentButtonTheme` is a ThemeExtension: token defaults for selected variant/size → shared style → variant style → instance fields. Null preserves preceding values. Interpolation normalizes typography and switches one-sided overrides at the midpoint. The kit retains disabled colors, geometry/padding, focus color, state layers, busy protection and motion; text paint/color/decorations are ignored. The focus ring follows custom radius; disabled+busy spinner now uses disabled foreground. No unrestricted ButtonStyle or content builder. Additive API; other defaults unchanged. See the Button docs and decision rationale for supported properties, host contrast responsibility and the §2 D98 adoption order (theme first, named host presets for repeated subsets, inline one-offs last). Owner-approved D98 pilot, 3 Nov 2026. | Family radius was shared with inputs and no instance appearance override existed. A bounded style type preserves B4–B11 while permitting independent button appearance. |
| D101 | **Theme radius roles.** `PaymentTheme` gains optional `tagRadius`, `controlRadius` and `sheetRadius`. `radius` stays the box role and the base; an unset role keeps its multiple (0.5 / 0.75 / 1.5), so default rendering and ordinary call sites stay compatible; downstream subclasses overriding `copyWith` must accept its new named parameters. The existing getters and `PaymentRadius` resolve the roles, so every consumer follows them without per-widget style fields. Values are finite and ≥ 0 (asserted); zero is square. `copyWith` keeps a set role (null retains; no reset to derived). `lerp` interpolates the radii each side draws when either side sets a role and keeps null when neither does. D98 batch 2, 3 Nov 2026. | One base with fixed multiples could not give square boxes with pill tags or rounder sheets. Role fields reuse the existing getters and keep animation correct because the theme can resolve its own defaults. |
| D102 | **Field-family theme.** `PaymentFieldTheme` is a theme-only `ThemeExtension` with nullable `fillColor`, `borderColor` (enabled resting outline), `borderRadius` and `textStyle` (typography over `PaymentType.input`). It applies to text/search, text area, select (single and multiple), date, date-range field, search and currency boxes and the forms composed from them; buttons, cards, sheets, chips, selection controls, option lists/panels and `PaymentDateRangePicker.button` are unaffected. No per-field style. Null keeps the default; no or empty theme renders as before; unset radius keeps D101 `controlBorderRadius`. The kit retains the 2 dp accent focus outline, danger error outline, disabled colors (a custom fill becomes `surfaceMuted` when disabled), read-only behaviour, label/helper/error roles, content padding, sizes and Material's 48 dp minimum, prefix/suffix/clear controls and focus semantics. Text color, paint, background, shadows, decoration and `inherit` are ignored; positive font size/height is host responsibility. Currency keeps the amount role and follows the themed input line with the default input line as its minimum to prevent clipped digits. `copyWith` null retains; `lerp` normalizes typography, interpolates concrete pairs and switches one-sided values at the midpoint. Additive API. Teaching order follows D98: product theme, feature theme, named host preset, scoped theme for a one-off. D98 batch 3, 3 Nov 2026. | Inputs shared the control radius and had no fill or type surface of their own. A flat theme covers the demonstrated stories without an instance API, so forms stay consistent and states stay kit-owned. |
| D103 | **Toast follows the caller's scoped themes.** `showPaymentToast` captures the inherited themes between its `context` and the `ScaffoldMessenger` once, when the toast shows (`InheritedTheme.capture`), like the sheets and confirm dialog. A toast raised inside a feature-scoped `Theme` paints that scope's `PaymentTheme` ink fill, control radius, text, tone icon and action colors, although the root messenger renders it outside the scope. Scoped themes are a snapshot: a scope change while the toast shows does not restyle it. App themes above the messenger remain live only where a captured theme does not shadow them; a captured Material Theme freezes its entire ThemeData, including copied app values. With no scope between caller and messenger, rendering is unchanged. Under Material 2 the close icon keeps the SDK default per D80, the uninverted `onSurface`, now read from the caller's scope when one supplies a `Theme`. A captured `Theme` replaces SnackBar's M2 inverted theme inside the pill, so that one fallback is resolved explicitly. The D77 replacement queue, D95 footer lift, pending/update/dismiss, timers, reduced motion, focus and semantics are unchanged. No toast style API. Amends the source context of D22 ink tokens and D80; supersedes nothing. D98 batch 4, 3 Nov 2026. | The messenger sits above any feature scope, so a scoped toast showed the app's look while every other overlay followed the caller. Capture at show time matches the sheets with one ancestor walk and no recurring work. |
| D104 | **Connected host checkout example.** `HostCheckoutJourney` in the example composes the invoice and recovery/receipt views under the current product theme, with a pinned priority action. It retains one host-provided attempt identity through uncertainty and checks; financial snapshots reconcile through the existing model. Quote/method readiness is checked again at submit; the submitted order fixes the post-submit amount. `order.reference` identifies the mounted host session and generation checks reject callbacks from an old session. Receipt loading can retry without resubmitting. The host owns persistence before send, authoritative revalidation/authorization, response parsing, receipt validation and all effects. No new package export, dependency, styling surface or block runtime. Owner's connected-flow request, 4 Nov 2026. | Separate D98 specimens did not demonstrate a connected host flow without `DemoCoordinator`. A copyable host composition proves the existing foundation without expanding the kit's responsibilities. |
| D105 | **Docs separate Blocks, Patterns and Guides.** Components document public widget APIs; domain Patterns explain composition, state contracts and host responsibilities; Blocks publish copyable mobile host screens with runnable synthetic demos, source and Android proof. General layout/state recipes appear under Guides while their existing URLs and anchors remain stable. Blocks use D98/D104 composition, not a new package runtime or style system. Initial published blocks: Merchant Overview and Checkout + Recovery; History and KYC are explicitly tracked follow-ups. Owner request, 4 Nov 2026 (#211, #212). | Readers can choose a complete host screen without losing the explanation of its financial behavior. Keeping routes stable avoids breaking links and avoids duplicating domain rules across block pages. |
| D106 | **Soft is a third named host preset in the example, by tokens only.** `DemoBrand.soft` sets a tinted page, white or lifted panels, an indigo accent, D101 radius roles 8/12/16/20, a white field fill (D102) and a w500 amount; Hairline stays the default. The inset panel is host styling in `example/`, not a kit widget. No package API, variant, brand API or chart palette API (charts keep D39). Contrast on the tinted page stays at or above 5.6:1 for text and status tones and 3.5:1 for control edges. Implements the useful part of the PR #152 plan (design research §9). Issue #151, 4 Nov 2026. | Shows that the same widgets carry a softer product look without forking the kit or adding a theming surface. The panel is layout the host owns, so it stays copyable source. |
| D107 | **Public docs explain usage without mandatory boilerplate.** Component pages describe supported variants and include generated Props tables; they no longer require the exact sentence "Nothing else exists." `check:pages` requires a nonempty Variants section and an API Props embed. Public prose explains behavior, host responsibilities and alternatives; internal workflow and historical evidence stay in contributor records. Preserve routes, anchors, technical limits and historical records. Amends the wording requirement in §9/§10, not the closed API sets, exhaustive switches or component contracts. Owner wording request, 5 Nov 2026 (#245). | The old lint enforced a repeated sentence without proving API completeness. Checking structure and source-backed API tables keeps the useful guard while allowing readable, component-specific guidance. |

| D108 | **First pub.dev release is 0.1.0.** Enable hosted publication with Android/iOS metadata, hosted installation instructions and consolidated initial release notes. Exclude website, contributor/research records, build outputs and capture tooling from the archive; retain library source, tests, license and example source/assets. SDK constraints and runtime/API behavior are unchanged. Repository checks, archive inspection, clean dry run, independent review and a host installation smoke check gate delivery. Owner release request, 5 Nov 2026 (#246). | A focused archive avoids distributing website media and internal research as Flutter dependencies. Platform metadata follows D64 rather than inferred desktop/web support; historical verification limits remain explicit. |

| D109 | **Rakit UI is the public brand; rakit_ui is the package identity.** Continue the same components under canonical import package:rakit_ui/rakit_ui.dart, preserving public widget/model names and runtime behavior. A compatibility barrel within the new package forwards old-filename imports. Existing flutter_ui_payment versions remain installable; after hosted-install verification, mark the old package discontinued with rakit_ui as the replacement. Keep repository and docs addresses stable. User-approved name, 5 Nov 2026 (#248). | A distinct brand supports a composable design system without renaming every Payment-prefixed API. Separate pub identities require explicit dependency/import migration and must not be mixed in one host. |

| D110 | **Landing frame: site header links, homepage footer, contact block, install copy button.** Every docs page header keeps Starlight’s title, search, GitHub link and theme select and adds Docs, Components, Blocks and Changelog links plus one ink “Get started” action; the current section is marked by an ink underline and `aria-current`. Below 72rem the links move into a no-JS `<details>` menu; on docs pages under 50rem they sit at the top of Starlight’s phone menu. The homepage alone gets a ruled four-column footer (Product, Resources, Community, Legal) and a contact block (email and GitHub Issues, no form) after the closing call to action; other pages keep Starlight’s footer. The hero install command gets a copy button that falls back to selecting the text and is hidden without JS. Homepage headings drop their `#` anchor icons. Hairline rules apply: 1 px rules, ink accent, 44 px targets, input-only motion under 200 ms, works at 320 px, dark mode, keyboard and without JS. Owner request, 6 Nov 2026 (#254). | Visitors arriving on the landing page had no way to move between sections, find resources or reach the maintainer. Reusing Starlight’s components keeps search, theme and the phone menu behaving as before; no backend or form keeps the site static. |
| D111 | **Landing content: state switcher, showcase, brand comparison.** The homepage hero leads with one real Android capture and a no-JS state switcher: four radio options (Success, Pending, Unknown, Changed total; Unknown selected) show light/dark capture pairs with a caption each, 150 ms crossfade, instant under reduced motion. The body adds a ruled grid of six catalog specimens linking to their pages, with component and block counts computed from the docs collection; the Merchant Overview block in Hairline and Soft (D106); a two-column "Rakit UI does / Your backend does" table; a compact row of checkable facts (no fetched star counts); and native `<details>` FAQ entries. Adds the `android_requote_dark` capture. No package or API change. Orchestrator brief, 6 Nov 2026 (#255). | A visitor should see the hard states and the range of components in one interaction, without a fake playground. Real captures and build-time counts cannot drift from the kit; radios and `<details>` keep everything usable with JavaScript off. |
| D112 | **Existing branded apps are a supported adoption path.** Document hosted-package selective adoption, zero-setup fallbacks and a public-API theme bridge. The Payment prefix remains a package namespace under D34; no renames, and typedef aliases are deferred until a demonstrated need. Minimal component examples are self-contained and analyzer-checked. (#260, #264-#270; tracking #271 remains open.) | Hosts can keep their theme, router, state and localization while adopting individual controls without payment models. Explicit bridge rules avoid promising inheritance from unrelated Material component themes. |
| D113 | **Search errors inside the open sheet.** A host `errorText` on `PaymentSearchField` reaches the open phone search sheet through the same source notifier as options/loading. It shows an announced danger-tone message above results, never replacing them. Options remain selectable by tap and keyboard regardless of `errorText`; when an error is set and there are no visible options, suppress the no-matches state. When `onQueryChanged` is supplied, the localized Retry action re-sends the current sheet query through that callback; no new host API or string is needed. Host clears the error for a new lookup. Owner adoption-fix plan, 6 Nov 2026 (#262). | The source snapshot omitted errors, so an offline lookup appeared as no matches. Keeping error state in the existing snapshot preserves host ownership and updates the already-open route. |
| D114 | **Settings disabled Save with a reason.** `PaymentSettingsView.saveDisabledReason` keeps Save visible and disabled when `onSave` is null, with a readable explanation in the footer and semantics tree. The reason is ignored when `onSave` is provided, consistent with disabled controls. Both null preserves the hidden Save behavior. Adoption fix, 6 Nov 2026 (#263). | Hosts need to explain why saving is unavailable without rebuilding the view footer. Reuse `ViewFooter` and `PaymentButton` so responsive layout, semantic tokens and disabled interaction remain kit-owned; persistence stays host-owned. |
| D115 | **Host-overridable kit strings.** Every kit string, including the former `KitStrings` and `PaymentStatusLabel` extension members, is an overridable instance member of `PaymentLocalizations`. Hosts add a language through a subclass and their own `LocalizationsDelegate<PaymentLocalizations>`; `of(context)` returns the loaded subclass. `formatNumber(num value, {bool grouping = true})` makes chart number and percent formatting overridable, with at most one decimal digit and optional grouping. The exported extension names are removed; ordinary member calls keep working. English and Indonesian defaults are unchanged; other language codes fall back to English for un-overridden members. Adoption fix, 6 Nov 2026 (#261). | Extension dispatch prevented host translations from reaching kit widgets. Instance dispatch preserves existing call sites without ARB files, dependencies or host-owned I/O. |
| D116 | **Landing length on phones.** Below 50rem the homepage recovery demo becomes a native sideways strip: scroll snap, a peek of the next step, a focusable labelled region that arrow keys scroll, and no JavaScript. The Hairline and Soft brand looks stay side by side on phones and stack only when their columns get too narrow, such as at 200% text. "Who decides what" merges into "Built to fit your app, not replace it". Removed repeats: the flow intro, the localization point (the hero already says English or Indonesian), the showcase count line (the counts stay in the links) and the second recovery-demo sentence in Proof. The accessibility point becomes one run-in paragraph. Phones get a tighter rhythm for points, h2 headings and the closing call to action, and the "Rakit UI does / Your backend does" blocks use run-in labels without stray cell rules. Desktop keeps its layout; only the merged section and the shorter copy change it. Every fact and link stays. 390 px page height 12,961 → 9,083 px; 1280 px 7,577 → 7,131 px. Owner/orchestrator brief, 6 Nov 2026 (#278). | Three full-height captures and stacked brand comparisons made the phone page about 13,000 px, so visitors scrolled past repeated content before reaching proof and the call to action. A native strip and side-by-side looks keep the real captures, and removing repeats keeps every claim and link. |
| D117 | **Docs canonical domain is rakit-ui.netlify.app.** The docs site, sitemap, canonical links, Open Graph images, `llms.txt`, `robots.txt`, JSON-LD and every current repo link use https://rakit-ui.netlify.app, deployed to the Netlify site `rakit-ui`. The old `flutter-ui-payment` Netlify site serves only `website/redirect-old-site/_redirects`, a forced 301 from every path to the same path on rakit-ui. `pubspec.yaml` homepage and documentation point at rakit-ui; pub.dev shows them from the next release, and 0.1.0 links keep working through the redirect. Released changelog entries keep the old URL as history. Owner/orchestrator brief, 6 Nov 2026. | The package is now `rakit_ui`, so the docs address should match it. A path-preserving 301 keeps published links (pub.dev 0.1.0, posts, search results) working and moves them to the new canonical address. |
| D118 | **The kit owns every PaymentButton size property.** `PaymentButton` sets `fixedSize` and `maximumSize` to `Size.infinite` (no constraint) and pins padding for every size, including medium (the Material default for its variant: 24 dp horizontal for filled/outlined, 12 dp for quiet), alongside the existing minimum size, tap-target size and visual density. A host `filledButtonTheme`, `outlinedButtonTheme` or `textButtonTheme` can no longer change a kit button's height, width cap or padding; host colors, overlay, elevation and shape stay inheritable where the kit leaves them unset, and field fill inheritance is unchanged. Small stays 36 dp visual inside a 48 dp target; long labels at 200% text still grow. Docs no longer say a host `fixedSize` can make a small button 72 dp tall. Owner/orchestrator brief, 6 Nov 2026 (#277). | The size scale (D3, B5) is a kit promise; a host theme meant for the host's own buttons should not silently stretch or clip kit buttons. Colors stay the documented brand bridge. |
| D119 | **Disabled Save carries its reason as the button's hint.** When `PaymentSettingsView.onSave` is null and `saveDisabledReason` is set (D114), screen readers hear the reason as the Save button's hint on the same node. The visible caption stays and is excluded from semantics so the reason is not read twice. The hint reaches the button through a package-internal inherited widget, so there is no public API change. Owner/orchestrator brief, 6 Nov 2026 (#275). | A separate caption node was easy to miss when focus lands on the disabled button; the hint on the button itself answers why it is disabled at the moment it matters. |
| D120 | **The landing flow strip is focusable only while it scrolls (amends D116).** The markup keeps `tabindex="0"` on the recovery-demo region as the no-JavaScript fallback. A small script removes it while the steps fit side by side and restores it when the strip overflows, re-checking with a `ResizeObserver` on viewport, font-size and layout changes. No network, data or timers. Desktop Tab skips the strip; on phones the scrollable strip stays focusable and arrow keys scroll it. Owner/orchestrator brief, 6 Nov 2026 (#284). | A focus stop on a region with nothing to scroll is noise for keyboard users on wide screens, while phones still need it. Actual overflow, not a duplicated breakpoint, decides, so the script cannot drift from the CSS. |
| D121 | **Docs site motion: press feedback, entrances, enter/exit.** This amends the motion clauses of D110 ("input-only motion under 200 ms") and D111 (the FAQ opens instantly). Every clickable element gets a press. Buttons, tiles and controls scale to 0.94–0.98; inline text links drop to 0.6 opacity. The press runs 120 ms ease-out (`cubic-bezier(0.23,1,0.32,1)`). Entrances: the landing hero enters with a staggered 360 ms fade and an 8 px rise; landing sections fade and rise 12 px once when scrolled into view, staggered 50 ms and capped at 300 ms; docs page content fades in over 220 ms. Overlays get enter and exit animations: the header menu, Starlight search and the phone sidebar take 180 ms in and 140 ms out. The FAQ answer fades in without height animation. Only opacity and transform are animated. The motion is gated by a pre-paint attribute that is set only when JavaScript runs and reduced motion is off, with a 2.5 s failsafe. Without JavaScript, or under reduced motion, all content is visible and still; turning reduced motion on mid-page stops motion at once and shows everything. Library: `motion` 14.6.0 (`animate`, `inView`) for the scroll reveal and the menu exit; everything else is CSS. No view transitions. No change to the package or its API. Owner request, 6 Nov 2026 (#284). | The site felt static. Short ease-out feedback on input and one-time entrances add responsiveness without delaying reading. The pre-paint gate keeps content visible without JavaScript, under reduced motion, and if the script fails. |
| D122 | **Component pages drop mapping and ownership boilerplate.** Component docs pages have no `## Stripe → kit` section or other Stripe prop-mapping table, no `## Used in` section, no internal example-scenario codes (H01–H04, A01–A05, K01, P12) or `Example source:` paths, and no "The host owns" callout (the `HostOwns` component is removed). Useful behavior from those sections moves into a `## Behavior` section or the section it belongs to; example-app captures stay under `## In the example app`. Component-specific contracts stay as plain prose: amount text never rounds or converts, a countdown at zero is not proof of non-payment, the media controller is host-disposed, the privacy mask does not stop OS screen capture, and the status header never infers status. The button's repeated-tap lock and the backend's duplicate-payment duty are explained once, in the payment attempt guide. Pattern pages state their integration needs as plain sentences. `check-pages` no longer requires the removed sections and fails a component page whose prose brings them back. Public dartdoc in `lib/` names no Stripe equivalents either, so the generated API tables on those pages carry none. The §6 Stripe mapping in this PRD, the components overview's Stripe name column and "Not in the kit" stay. Amends the component page list in §10 and the B13 evidence. Owner request, 6 Nov 2026 (#293). | The tables mostly said "Semantic kit value" and the scenario codes and ownership callouts meant nothing to a developer reading one page; they hid the behavior and API people came for. One clear explanation of duplicate payments is easier to find and keep correct than a warning on every page. |
| D123 | **Deprecated names stay through 0.2.0; removal moves to 0.3.0 (amends D34, §9.6 and §12).** The names deprecated in 0.1.0 under D34 and the D28 amendment (`StatusBadge`, `NoticeBanner`, `ActionTile`/`ActionTileGroup`, `ActionMenu`/`ActionMenuEntry`, `AmountInput`, `ExpandableSection`, `showPaymentSnackBar`, `PaymentFullPageView.pageAction`, `PaymentSignInView.learnMore`/`footnote`, `AmountText.emphasis`, `PaymentAccordionItem.leading`, `amountStyle(large:)`, the DataTable reorder/resize flags and callback, and the five unused DataTable strings) remain deprecated and compiling in 0.2.0 and are removed in 0.3.0. Deprecation messages and docs say "Removed in 0.3.0". 0.2.0 still removes the exported `KitStrings` and `PaymentStatusLabel` extension names (D115), documented as breaking with a migration to instance calls. Owner decision, 6 Nov 2026 (#297). | 0.2.0 ships the merged `main` behavior without new runtime changes; removing the deprecated names in the same release would add a second migration that hosts did not ask for. One more minor release keeps the D34 window honest. |
| D124 | **Checkout showcase: one copyable checkout in two host-owned designs with replayable motion (#301).** `HostCheckoutJourney` gains `layout` (`CheckoutLayout.invoice` default, `CheckoutLayout.wallet`) and an optional `onChangeMethod`; `CheckoutOrder` gains host-owned `quoting`; `WalletReviewCheckout` gains `showActionBar` (default true) so a host that pins its own action renders no second one. Both layouts share one `CheckoutOrder`, `CheckoutActions`, quote, selected method, pay callback and the same-attempt recovery journey. The wallet look's "use another method" opens a kit `showPaymentSheet` with `PaymentMethodPicker` when no override is given. Pay stays disabled while `quoting`, and `_canPay`/`_submit` revalidate a current, unexpired quote whose `methodId` matches an available selected method. The runnable demo pairs invoice with Hairline and wallet with Soft, adds a bank-VA method with its own asynchronous quote, a demo menu for look/scenario/replay/reduced-motion, and a request-generation guard so only the newest quote answer applies. Example compositions only; no `lib/` API change, and the pinned `PaymentFullPageView` action stays the only pay control in both looks. Issue #301, 19 Nov 2026. | The issue asks for one copyable checkout proving two designs share model, callbacks and recovery. Keeping quote state and method choice host-owned (B11) and reusing the kit sheet and status motion demonstrates adoption without a new runtime layer; the request guard mirrors the method-quote demo's latest-wins rule for interrupted quotes. |
| D125 | **`AuthorizationPrompt` phase changes use the shared status swap.** The prompt's status slot — plain title and message for ready, in progress and approved, the tinted banner for canceled, failed and expired — swaps through the same full-width fade and eased height as the payment status views, keyed on the phase so a same-phase rebuild stays still and nothing plays on first build. The host header, amount and the action rules stay outside the swap and update at once, including the busy state and pinned placement. The entering phase is readable on the first frame; the leaving one is already out of semantics, focus and taps. Under reduced motion, under either flag, the swap ends at once, including mid-swap (D66, D94). The motion is the existing enter/exit fades and the `easeInOut` height ease; no new tokens, scale or spring (D69, D74, D75). (#303) | A host-driven phase change was an instant cut between a plain status and a banner on the one screen where the customer decides whether to approve. The handoff is occasional, so the shared fade is enough; the actions must stay immediate because they carry the customer's next step. |
| D126 | **Accordion reversal keeps the displayed velocity.** `PaymentAccordionItem` drives its reveal with one `AnimationController` whose value is the displayed height-and-fade progress; the `CurvedAnimation` layer is gone, so no second easing sits on top. From rest the motion is unchanged: `easeOut` at `enter` going in, the flipped `easeOut` at `exit` going out, now applied to the displayed value directly. Interrupting a running reveal reverses through a private, critically damped `SpringSimulation` (`SpringDescription.withDurationAndBounce` with `bounce: 0`, the matching `enter` or `exit` duration, `snapToEnd: true`) seeded from the controller's value and velocity in displayed units per second, run through `animateWith`/`animateBackWith`. The simulation uses the SDK fling tolerance — position within 0.01, velocity unconstrained — so the ticker stops when the residual is already invisible instead of trailing an asymptotic tail. No spring token, no public API, no dependency; D75 still governs shared tokens and sheets. Reduced motion under both flags, focus/semantics/pointer exclusion while closing, content retention until dismissed, latest-intent retargeting and first-render stillness are unchanged. Widget-sampled trajectory: before, a reopen frame jumped +0.29 displayed progress after a −0.41 frame; after, the first frame keeps a −0.018 step and the turn decays through zero over about three frames, settling inside the same sub-300 ms budget (simulation `isDone` ≈ 146–255 ms by direction and entry velocity). Issue #305, 19 Nov 2026. | Reversing a `CurvedAnimation` restarts the curve at the new target, so the visible speed flipped sign inside one frame and the reveal read as hitting a wall. Carrying the physical velocity through a bounded critical spring makes the turn one continuous movement; keeping it private preserves D75's shared-token rule. |
| D127 | **The shared radio mark eases its selected handoff.** The internal `RadioMark` behind `PaymentRadio` and `PaymentMethodPicker` animates only the selected transition: the ring's 1.5 → 6 dp stroke and interpolable colors ease over `quick` (150 ms) on `easeOut`, retargeting from the value on screen so rapid changes reverse inside the fixed 20 dp box. When the transition animates and either ring endpoint uses extended sRGB, the color switches immediately to the current selection's color while the stroke eases. Checked semantics, the quote selection and callbacks stay synchronous. A selection change lands on the final look at once when Flutter uses `FocusHighlightMode.traditional`. This mode can apply to keyboard input or to mouse or trackpad input on an Android tablet. Either reduced-motion flag also makes the change instant. Enabling reduced motion mid-transition ends it on the next frame. No first-mount animation, no layout shift, no new token or public API (#307). | The mark jumped between strokes, so selection felt abrupt; a short ease-out on the one shared mark gives every radio row and method tile the same responsive feedback while state, geometry and host ownership stay exactly as they were. |
| D128 | **Sign-in and document-upload error slots use the full-width swap.** `PaymentSignInView.errorText` and the `DocumentUploadTile` issue banner are always-mounted `MotionSwap`s keyed `none`/`error` (`none`/`issue`) on the shared fade plus eased-height handoff, with the gap above each banner inside the keyed child so the empty slot has zero height. The entering banner is readable on the first frame at zero opacity (`alwaysIncludeSemantics` on `MotionSwap.fade`, the #304 opt-in, these two callers only); the leaving one leaves semantics, focus and taps on the swap's first frame. Sign-in keeps one stable `Focus` gated by `canRequestFocus`; same-key issue changes update in place; retry, retake and settings actions stay outside the swap at 48 dp and 200% text on 320 dp. Reduced motion ends the swap at once under either flag, including mid-transition. No new tokens, scale, springs or public API change. Issue #310, 20 Nov 2026. | Mounting and clearing the banners in one frame jumped the content below; the slots are full-width handoffs, so they reuse the existing swap instead of new motion. First-frame reachability is a testable requirement, proven by widget tests, not inferred from the flag. |
| D129 | **Local checks gate merges; no GitHub Actions.** Run the [full local suite](../AGENTS.md#checks) on the head rebased onto current `origin/main`. If `main` moves after that run, rebase again and rerun the full suite only if the new commits touch the same packages or areas; otherwise rerun affected checks and retain the rest. Do not add GitHub Actions workflows or require their status checks. Netlify docs hosting (D117) is unchanged. | The owner wants local proof without a GitHub CI/CD bill, a self-hosted runner, or repeating checks that the new base did not affect. |
| D124 amendment | **Both checkout looks identify the payee (#324).** The wallet column starts with the same `MerchantHeader` as the invoice, using the host order's merchant name, reference and verification verdict. | Switching looks or methods must not hide who gets paid or imply a verdict the host did not supply. |
| D130 | **Selective docs captures have a read-only freshness report (#337).** The report takes registered base names and a capture start in Unix milliseconds. It distinguishes fresh PNGs, missing fresh captures and older assets available for reuse, including D90 continuations. A fresh base replaces the previous set; otherwise committed continuation names remain expected. Normal conversion and unrequested images are unchanged. | A total from the converter cannot distinguish new captures from files left by an earlier run. Retaining the committed tail until a fresh base exists catches missed recaptures without rejecting a genuine shorter specimen. |
| D131 | **Profile summaries report the [PRD frame-budget](../PRD.md#performa) verdict.** Compare checkout and status build and raster p95 separately and without rounding to the strict <16.7 ms target. A complete verdict requires a nominal 60 Hz profile run and 30 s of repeated warm-up and measured work for each workload. Missing or incomparable evidence is inconclusive; diagnostics do not vote. Issue #334. | A successful collection can still miss the budget. Preserve the measurements and report the verdict without turning a performance miss into a collection error. |
| D132 | **Proof scales to risk (#354).** Use a fail-before/pass-after regression and real-flow integration proof for high-risk changes, one user-visible test for normal changes, and existing checks only for low-risk changes. Capture before/after screenshots for every UI change. Follow [AGENTS.md](../AGENTS.md#proof-scaled-to-risk) for flakes, the 0.3.0 release focus and lane limit; keep review findings in the PR. | Spend verification effort on changed behavior and release blockers rather than imposing the same proof on all changes. |
| D133 | **0.3.0 retains the compatibility APIs and ships on GitHub (#327).** This amends D123's removal schedule: the APIs deprecated in 0.1.0 still compile, and no removal version is set. The docs show `v0.3.0` as a Git dependency; pub.dev still serves 0.2.0. | Ship the merged behavior without adding a breaking migration or publishing to pub.dev. |
| D134 | **Sign-in errors stay beside the pinned actions (amends D128, #311).** The full-width error swap sits above the footer controls; its gap disappears when the error clears. The body retains a scaled line for scrolling the D61 permissions. The actions keep their natural height. Long errors and legal notices scroll separately when there is room; in a shorter host they share a viewport that returns to the top when a new error appears. The legacy footnote stays in the body. Document upload is unchanged. | TalkBack did not announce an error clipped below the body viewport. Keep the live region visible when a new error appears and both actions reachable. |
| D135 | **QRIS checkout is a copyable host block (#359).** Compose one host-issued QR image, payee, exact amount and expiry into `PaymentStatusView`. QR expiry removes the scannable image without changing payment truth. Check status only checks the current attempt. The host owns issuance, optional same-phone handoff and payment reconciliation. No package API changes. | Reuse the attempt model and safe recovery without extending the virtual-account API or adding a payment SDK. |
| D136 | **Server-paged mobile history is a copyable host block (#364).** One lazy scroll view renders accumulated transaction rows and an explicit load-more action. A next-page failure keeps those rows and retries the same cursor. Search or filter changes restart paging, and only responses for the current query generation may update the list. The host owns filtering, transport and cursor state. No package API changes. | Reuse the data table's host-controlled next-page availability, but append rows rather than replacing a page so people can keep scrolling and inspecting past results. |
| D137 | **Transaction problem reporting is a copyable host block (#367).** Bind the report to the selected transaction ID and reference. Lock repeated sends while a request is pending, keep the open draft if no case is confirmed for that payload, and show the matching case ID until dismissed. The report sheet owns the keyboard inset; on short screens the form can scroll to keep the note and Send reachable. The host owns authorization, submission and deduplication across retries. No package API, dispute, refund or support backend. | People should not retype the reference or their report after a failure. A case for an earlier draft does not confirm a later edit. A persistent case confirmation gives people time to read it without implying a payment outcome. |
| D138 | **Same-phone wallet handoff is a copyable host block (#372).** Bind one authorization and its handoff phase to an approved attempt. Return, no app, cancellation and no return leave payment status to the existing recovery view; Check status looks up the original attempt. The host owns app launch, return correlation, persistence and payment status. No new package API, SDK or URL handling. | Let buyers use a wallet on the checkout phone without treating an app switch as proof of payment or risking a second submission. |
| D139 | **Collection is a copyable host block (#374).** One lazy scroll view renders host-built rows, initial loading, first-page empty, later-page empty, and next-page loading and retry alongside retained rows. Each visible failure has a fresh live region. The host owns the records, cursor, copy, actions and stale-response rejection. The sample card and pager use public Rakit components and tokens; no package API changes. | Documents, OCR history and notes can share list behavior without sharing record models or row layouts. |
| D140 | **Record cards and async confirmation are additive kit APIs (#375).** `PaymentRecordCard` gives the open body, trailing and footer controls separate hit targets and semantics, with public theme defaults. It stacks the trailing slot when the row cannot fit a 48 dp control. `showPaymentAsyncConfirmDialog` shares D45/D92 layout and focus with the unchanged bool prompt. It uses the root navigator and locks repeat activation and dismissal during a host action; the async sheet does not support swipe dismissal. Only host-confirmed success closes it automatically. Recovery, retry safety and record state remain with the host. | Document, scan and bookmark rows need the same independent actions. Destructive writes need visible pending and recovery states without equating consent with success. |
| D141 | **PaymentSheet supports a caller-owned scrollable and a requested height (#379).** `PaymentSheet.scrollable` gives its body the remaining viewport without adding a scroll view or body gutters. With the keyboard open in a short, wide viewport, its header and footer move beside the body. The editor and footer stay mounted so the editor keeps focus and any in-flight footer action stays locked. Either constructor can request a finite positive `height`, excluding the route handle and keyboard inset and subject to parent constraints. Existing calls keep their sizing, gutters and dismissal. | Find and Contents need lazy rows in one scroll view without giving up the themed surface, pinned slots or keyboard handling. Multi-snap presentation and modality changes are deferred. |
| D142 | **Find is a copyable search-results block (#380).** Use one bounded scroll view for the form, progress, status and lazy match rows. Each submission or retry subscribes to a fresh host stream. Editing the query, canceling or leaving the block detaches stale work; only a successful empty search shows no results. The host implements search, cancellation, progress and result activation. No package API changes. | A match opens a location rather than selecting a field value. Sharing the viewport keeps actions and excerpts reachable at large text. |
| D143 | **Record card branding and live async confirmation labels are opt-in (#385; extends D140).** `hugTrailing` returns unused inline width to the record body, with the existing one-third cap and stacking rules. `PaymentRecordCardStyle` overrides title and metadata typography, outer inset, footer divider placement and elevation. `showPaymentAsyncConfirmDialog` accepts host-owned `actionLabels` for the visible action and spoken busy status. Relabelling does not change the route, button variant, focus policy, dismissal locks or callback. | Annota's Documents pilot needs more title room and card styling without wrappers. When removal is not confirmed, the host must be able to offer a status read instead of repeating the write. |
| D144 | **Collection also has an importable viewport (#386).** `PaymentCollection` lays out host-built rows lazily, or a host placeholder when there are no rows. An optional footer scrolls after either, including on an empty later page. The host can configure insets, width, row spacing, controller and scroll physics for a refresh wrapper. A host key-to-row-index lookup preserves state in mounted keyed rows that move. The viewport owns no paging, request or error model. The host owns data, cursors or page numbers, branded states, refresh, retry and stale-response rejection. D139's copyable append block remains unchanged. | The Annota Documents pilot needs page replacement and Previous on an empty page. The shared viewport does not encode either app's paging policy. |
| D145 | **Login and Register are copyable Authentication host blocks (#391).** Each block is independently copyable and uses public kit layout, field, action and banner primitives. Local validation only decides whether a host callback may start; authentication, account creation, recovery, verification delivery/verdicts, consent records, navigation, rate limits and safe error copy stay host-owned. Password input remains host code inside each copied file rather than a kit secret mode (D1a). One synthetic Annota-themed example connects the generic blocks; it is not Annota production authentication and uses no network, durable account store or real secrets. No package API changes. | Rakit is a general mobile UI kit with a dedicated Payments category. Authentication blocks demonstrate general host composition while preserving the payment boundary that the kit never receives credentials. |
| D146 | **0.9.0 resumes pub.dev publication (#402; supersedes D133's GitHub-only distribution).** Ship the new Authentication minor release through the GitHub release/tag, docs deployment and pub.dev. The release PR prepares metadata, notes and publishing evidence only; the release operator performs the actual release, deploy and upload after merge. Until then pub.dev continues serving its previously published latest version. D133's API-compatibility decision is unchanged: deprecated 0.1.0 names still compile and have no removal version. | General Authentication blocks make 0.9.0 the first complete current product surface since pub.dev stopped at 0.2.0; keeping the hosted package stale would make the documented install path miss the current kit. |
| D147 | **Tablet sizing and styling hooks are opt-in (#408).** `PaymentTheme.typeScale` (default 1) multiplies every `PaymentType` role; the large-text layouts and the 1.6× amount cap still follow only the user's text scale, and spacing and targets do not change. `PaymentTheme.canvas` names the page behind kit surfaces (default `surface`, not painted by the kit). `PaymentSection`, `PaymentSummary` and `PaymentReceipt` take `titleStyle`; `PaymentActionBar` takes `totalStyle`; `AmountText.style` may set a size between roles. `PaymentSummary.showHeadline` and `PaymentReceipt.status`/`showStatus` let the host drop a repeated total or status. Defaults render unchanged. | The Coffeeshop PoS tablet needed arm's-length type, matching panel titles and one total and one status per screen. A density enum was rejected: density means spacing and targets here (D41), and the gap is type size only. |
| D148 | **Tablet layout options (#404, #405, #406, #407).** `AdaptiveNavShell.appBarPlacement` can put the app bar at the top of the content column, beside a full-height sidebar, or drop it while the sidebar shows; below the breakpoint the app bar always stays because it holds the menu button. `splitBreakpoint` sets when the body may show panes side by side, separately from the sidebar `breakpoint`; the body reads both from `AdaptiveNavShell.layoutOf`. `PaymentQuote.id` and `expiresAt` are optional and nullable; a quote without an expiry never expires. `PaymentStepIndicator` is const, with its upper range check moved to build. `StateMessage` takes `layout: StateMessageLayout.stacked` for a centred empty panel. Every default is unchanged. | The Coffeeshop PoS tablet redesign needed a full-height sidebar, a two-pane register on an upright 800 dp tablet that keeps the drawer, a cash cart with no server quote, const step lists and a centred empty order. Code that reads `quote.id` or `expiresAt` as non-null now needs `!`; a fake far-future expiry would have hidden the difference between a local cart and a timed quote. |
| D149 | **Point-of-sale pieces are additive kit APIs (#409, #410, #411).** `PaymentProductTile` shows a product's media or tinted icon, name, price and order count, with stacked and row layouts; the whole tile is one button. `PaymentAmountChoice` picks one option (equal by amount and label, so duplicate amounts stay distinct, and only one cell is ever checked) and keeps the given order at every width and text size with equal-width cells. `PaymentQuantityStepper` bounds a host-owned quantity and can turn minus into remove at the minimum. `PaymentSyncBadge` maps `PaymentSyncState` (saved on device, syncing, synced, needs attention) to fixed tones and icons and keeps the full state spoken under a short label. Motion becomes public: `PaymentPressScale` is exported with a `.surface` constructor at the new `surfacePressedScale` token (0.98), `PaymentEnterOnce` plays `fadeRise` once and never replays in lazy lists, and `PaymentPageTransitionsBuilder` fades and rises pages in over 220 ms and fades back over 150 ms. All are instant under reduced motion. Existing defaults, including the 0.96 compact press and `PaymentButtonGroup` overflow, are unchanged. The host owns the catalog, prices, order, tendered amount and sync state. | The Coffeeshop PoS tablet redesign rebuilt these locally on `PaymentMotion`. `PaymentButtonGroup` is for actions and moves the emphasized one first or into a menu when space runs out, which reorders values. Larger surfaces need a smaller press scale than compact controls to move their edges a similar distance. |
| D150 | **Catalog grid options for the product tile, a card edge token and category chips (#418, #420, #422, #424, #425).** `PaymentProductTile.mediaAspectRatio` turns the stacked tile's 48 dp media square into a picture area that fills the content width on a `tint` block, with the count badge in its top corner and the price line at the bottom of a taller cell. `onAdd` adds a filled accent "+" beside the price: a 36 dp circle in a 48 dp target, its own button for screen readers and the keyboard (default label "Add one" and the name), disabled with the tile. This amends D149's "one button" rule only when a host opts in: the tile stays one labeled button, the add button is its single child, and a press on it neither fires the tile's tap nor scales the tile. `PaymentTheme.cardBorder` is the resting edge of tappable cards (the product tile and unselected category chips); it defaults to `border`, so nothing changes until a host lightens it. `PaymentProductTile.gridExtent` returns the row height for a cell width, layout, aspect ratio, media and add options at the context's text and type scale, never shorter than a tile with those options. `PaymentCategoryChips` picks one `PaymentCategory` (label and optional count) by index: a mutually exclusive checked group with 48 dp chips that wrap in order, arrow-key focus, and the count spoken ("Kopi, 12 items"). Every default renders pixel-identical. | The Coffeeshop PoS espresso redesign (docs/rakit-gaps.md at dec69e5) drew product art on a 48 dp block, added by tapping the whole tile, kept a heavy 3:1 tile edge because lightening `border` would weaken inputs, recomputed tile heights from kit internals, and built its own category chip. An edge color per tile was rejected: a theme token keeps every card in a screen the same. A sliver grid that sizes rows to content was rejected for now: a fixed extent is one number the host already passes to `GridView`. |
| D151 | **Phone bottom bar, connection badge, type scale by window and amount cell keys (#417, #419, #421, #423).** `AdaptiveNavShell.compactNavigation: bar` shows destinations in a kit bottom bar below the breakpoint, or a rail from `railBreakpoint` (600 dp) and on windows under 480 dp tall; the drawer stays the default. `PaymentSyncBadge.connection` shows offline, online, a pending count or syncing, and `onPressed` on either constructor makes the badge a 48 dp button (`state` becomes nullable). `PaymentTheme.typeScaleByShortestSide` steps the type scale by the window's shortest side and is skipped while `PaymentType.isLarge` applies; `typeScaleOf(context)` reads the scale in use. `PaymentAmountChoice.cellKey` keys each cell. Every default renders unchanged. | The Coffeeshop PoS (rakit-gaps.md at dec69e5) still used Material `NavigationBar`/`NavigationRail`, a local `SyncStatusButton`, a `MaterialApp.builder` theme swap by width and large text, and text finders for quick amounts. Kit-drawn bar and rail keep selection and semantics consistent with the sidebar; the shortest side keeps landscape phones at phone size. |
| D152 | **Rakit UI 0.11.0 ships to GitHub, Netlify and pub.dev (#428).** Include D150 and D151, and call out nullable `PaymentSyncBadge.state` and outstanding native checks. | The opt-in PoS APIs and source break warrant a 0.x minor bump. The Git tag stays available while pub.dev publication is pending. |
| D153 | **`PaymentCategoryChips.chipKey` keys each chip (#431).** `chipKey: Key Function(int index, PaymentCategory category)?` keys each chip so tests tap a category with `find.byKey`, like `PaymentAmountChoice.cellKey`. Null leaves chips unkeyed; every default renders unchanged. | The Coffeeshop PoS on 0.11.0 found chips by their localized spoken count. The index is passed because selection is by index and labels may repeat; a `key` on `PaymentCategory` was rejected to keep widget concerns out of the data class. |
| D154 | **A record card can open from its whole surface (#433; amends D140 when set).** `PaymentRecordCard.openWholeCard` puts the open button, ink and focus ring around the whole card, so trailing and footer content and the gaps between slots open it, and that content joins the spoken name unless `openLabel` replaces it. Use it only when trailing and footer are passive. The default keeps separate body, trailing and footer targets. | Point-of-sale history shows the total and a sync badge outside the body, so taps there and the large-text band between slots did nothing. The kit cannot detect host controls in a slot, so the choice is the host's. |
| D155 | **The row product tile centres its content in a taller cell (#432).** In `PaymentProductTileLayout.row`, the name and price column sizes to its text, so when `gridExtent` reserves room for more name lines than a name uses, the media, text, count badge and "+" sit centred together in the cell instead of at its top. Tiles in an unbounded list, such as a `ListView`, render unchanged. Any cell taller than the content now centres it, including a full name whose price shrinks in a narrow cell; under a loose height bound, such as `Center`, the tile now hugs its content instead of filling the height. | Found by Coffeeshop POS on 0.11.0 at 200% text. Sizing `gridExtent` to the content was rejected: a grid's `mainAxisExtent` is one height for every cell, and the longest name still needs every line. Centring matches how list rows place short content and keeps the media, text and buttons on one line across a grid row. |
| D156 | **The sidebar needs a 480 dp tall window (#430).** `AdaptiveNavShell` shows the sidebar only when the window is at least `breakpoint` wide and 480 dp tall; a shorter window keeps the compact layout: the drawer, or the rail with `compactNavigation: bar`. `AdaptiveNavLayout.sidebar` follows. Tablets and desktops 480 dp tall or more render unchanged. | A 915×412 dp phone on its side passed the 840 dp width test and got the sidebar across a short screen (Coffeeshop PoS). The rail already used the 480 dp rule (D151); one height rule for both keeps a phone on its side at phone layout without a new parameter. |
| D157 | **Rakit UI 0.12.0 ships to GitHub and Netlify (#438).** Include D153–D156 and document the sidebar height change. | New opt-in APIs warrant a minor bump. Pub.dev stays at 0.11.0 until separately authorized. |
| D158 | **The receipt's transaction ID row is always a 48 dp target (#441).** The ID stays `SelectableText`; without `onCopyTransactionId`, the row reserves the same 48 dp first-line band the copy button gives it, so its long-press target meets B5. Receipts with a copy button render unchanged. | The ID row was 20–23 dp tall at 100% text and failed `androidTapTargetGuideline` (Coffeeshop POS). A host switch to turn selection off was rejected: the default must meet B5 anyway, and selection stays useful without a copy button. |
| D159 | **A selectable `PaymentCode` value is always a 48 dp target (#444).** Every kind except `kbd` keeps its value `SelectableText` inside a merged 48 dp band, beside the copy button when `onCopy` is set, so its long-press target meets B5. The code's fill keeps its size and centres in the band. A code shorter than 48 dp without a copy button grows to it (about 20–30 dp at 100% text, by size); taller blocks, codes with a copy button and keys render unchanged. With `noWrap`, the scroll actions join the value's node. | Found in the #441 review: the value was a 20 dp node and failed `androidTapTargetGuideline` even with a copy button, which made the row tall but left the value its own node. Same approach as D158; a switch to turn selection off was rejected for the same reason. |
| D160 | **Rakit UI 0.12.1 ships to GitHub and Netlify (#446).** Include the D158 and D159 tap-target fixes. | Accessibility fixes with no public API change warrant a patch. Pub.dev stays at 0.12.0 pending a separate decision. |
| D161 | **Separate quantities from actions (#450).** Product counts use tabular heading text on the surface. The filled add action keeps its 36 dp circle. Stepper actions have muted circles, with the danger tone for remove. Confirmations pair an outlined cancel with a filled confirm, show a grip only on draggable sheets and ease out on dismissal. This supersedes D23's quiet cancel and D45's handle treatment. Placement, focus, D150 targets and reduced motion stay intact. | At a register the filled count resembled a second add button, while the stepper and cancel actions looked like plain content. |
| D162 | **The shell body keeps its state across layouts (#452).** A `GlobalKey` held by the shell state moves the body between the bar, rail and sidebar parents (and across an `appBarPlacement` change), so body state and scroll offset survive a resize and clamp to the new extent. No public API change; every layout renders unchanged. | Coffeeshop POS rotation returned the menu and history to the top (pos#10): the body sat under a different parent in each mode and rebuilt. A fixed parent for all modes was rejected because the app bar, divider and insets differ by mode. |
| D163 | **Rakit UI 0.12.2 ships to GitHub and Netlify (#454).** Include the D161 register fixes and D162 shell state retention. | These fixes leave the public API unchanged. Pub.dev stays at 0.12.0 pending a separate publication decision. |

#### D83 acceptance measurements (2 Nov 2026)

A01 on the Android 17/API 37 phone at 200% app text, system Light. Native dpr 2 is 360×640 dp; PASS_DPR=2.25 is 320×568.9 dp. Positive clearance is above the tab bar; negative clearance is obscured by it. Row clearance includes its bottom padding; badge clearance measures the badge bottom.

| Width | Language | Navigation | Whole first row | Row clearance | Badge clearance |
| --- | --- | --- | --- | ---: | ---: |
| 360 dp | en | Gesture | Fits | +28.0 dp | +40.0 dp |
| 360 dp | id | Gesture | Fits | +28.0 dp | +40.0 dp |
| 360 dp | en | Three-button | Fits | +4.0 dp | +16.0 dp |
| 360 dp | id | Three-button | Fits | +4.0 dp | +16.0 dp |
| 320 dp | en | Gesture | Does not fit | −37.8 dp | −25.8 dp |
| 320 dp | id | Gesture | Does not fit | −37.8 dp | −25.8 dp |
| 320 dp | en | Three-button | Does not fit | −59.1 dp | −47.1 dp |
| 320 dp | id | Three-button | Does not fit | −59.1 dp | −47.1 dp |

Layer renders and system screenshots: `C:/DevTools/android-fixes/pr-df/{gesture|threebutton}_{360|320}_history_{en|id}_light_200_{layer|system}.png`. The complete first row fits at 360 dp in both languages and navigation modes. At 320 dp, the badge shortfall is 25.8 dp with gestures and 47.1 dp with three-button navigation, in both languages. The orchestrator approved a draft with these measured gaps and no further layout change in this PR; the owner will open a follow-up for the 320 dp remainder. No large-text mode was added (D63).

#### D91 acceptance measurements (3 Nov 2026)

A01 on the Android 17/API 37 phone (`FlutterPayment_API37_2`) at 200% app text, system Light, measured in-app from the laid-out rects. Native dpr 2 is 360×640 dp; PASS_DPR=2.25 is 320×568.9 dp. Positive clearance is above the app's tab bar. Row clearance includes the row's 12 dp bottom padding; badge clearance measures the badge bottom.

| Width | Language | Navigation | Whole first row | Row clearance | Badge clearance | Before (D83) row / badge |
| --- | --- | --- | --- | ---: | ---: | ---: |
| 320 dp | en | Three-button | Fits | +4.9 dp | +16.9 dp | −59.1 / −47.1 dp |
| 320 dp | id | Three-button | Fits | +4.9 dp | +16.9 dp | −59.1 / −47.1 dp |
| 320 dp | en | Gesture | Fits | +26.2 dp | +38.2 dp | −37.8 / −25.8 dp |
| 320 dp | id | Gesture | Fits | +26.2 dp | +38.2 dp | −37.8 / −25.8 dp |
| 360 dp | en | Three-button | Fits | +68.0 dp | +80.0 dp | +4.0 / +16.0 dp |
| 360 dp | id | Three-button | Fits | +68.0 dp | +80.0 dp | +4.0 / +16.0 dp |
| 360 dp | en | Gesture | Fits | +92.0 dp | +104.0 dp | +28.0 / +40.0 dp |
| 360 dp | id | Gesture | Fits | +92.0 dp | +104.0 dp | +28.0 / +40.0 dp |

The 320 dp gesture rows were measured with the tab fold alone (+18.2 / +30.2 dp in both languages); the header gap adds the same 8 dp it adds in every other row (the first row starts 8 dp higher: 229.3 dp against 237.3 dp), so the table shows +26.2 / +38.2 dp. The other rows were measured on the final code. System screenshots: `C:/DevTools/android-fixes/pr-161/{gesture|threebutton}_320_history_{en|id}_light_200_system.png`. No large-text mode was added (D63).

## 9. Variant governance

0. **Parity admission (new).** A prop on the Stripe component's page is admitted as a variant under the parity decision (clause (c)). The PR cites the Stripe page and the §6 mapping row. It still meets B1–B13, and a constraint conflict is recorded in D28 instead of being built.
1. **Admission for everything else.** A variant that is not a Stripe prop (enum value, boolean mode or named constructor) needs **two real uses that differ in meaning**, in `lib/` or in the example's Tier 2 screens. Looks alone do not count. Each use is cited in the PR.
2. **No per-screen variants.** A variant named after a screen or pattern (`checkoutPrimary`) is refused. The pattern composes existing variants.
3. **Brand differences are tokens, not variants.** Corner radius, fonts, weights and colors go through `PaymentTheme.copyWith`. A request like "a rounder primary for brand X" is a token change.
4. **Naming.**
   - One enum per component for emphasis or look: `<Component>Variant` (`PaymentButtonVariant`, **New** `PaymentIconButtonVariant`, **New** `PaymentLinkVariant`, **New** `AmountTextVariant`).
   - Shared axis enums when Stripe shares the scale: **New** `PaymentSize` (small / medium / large), **New** `PaymentWidth` (fill / hug). Otherwise `<Component><Axis>` (**New** `PaymentListItemSize`, **New** `PaymentFocusViewSize`).
   - Status color always uses the shared `StatusTone`, never a per-component tone enum.
   - A single binary meaning stays a `bool` named for the meaning (`destructive`, `hatched`, `external`, `reference`, `indeterminate`, `fitted`).
5. **Closed sets.** Every component page describes supported variants and includes a generated Props table (D107). No fixed closing sentence is required. `switch` statements over variant enums are exhaustive, with no `default:`.
6. **Deprecation in 0.x.**
   - A replaced parameter, value or class on `main` is marked `@Deprecated('Use … — removed in 0.<n+1>.0')` for one minor release, with a CHANGELOG entry and a migration snippet on the docs page (D34).
   - Removal happens in the next minor release. Exception (D133, amending D123): names deprecated in 0.1.0 still compile in 0.3.0; no removal version is set.
   - Names that were never on `main` (PR #1, PR #4 before merge) may change without deprecation.
7. **Removal.** A variant with no remaining use is deprecated by the same rule. A Stripe-parity variant is kept while Stripe lists the prop.

## 10. Docs and specimen requirements

**Foundation pages** (`website/src/content/docs/foundations/`):

| Page | Must contain |
| --- | --- |
| `color.mdx` | Full §3.1 table, both flowcharts from §3.0, the scrim exceptions, `PaymentTextColor` |
| `typography.mdx` | §3.2 role table, modifiers, 200% rules, `PaymentType` API, the Stripe role mapping |
| `spacing.mdx` | §3.3 and §3.4 tables, `PaymentSpace`, `PaymentRadius` |
| New `surfaces.mdx` | §3.5 table, `PaymentBox` recipes |
| New `iconography.mdx` | §3.6 sizes, `PaymentIconSize`, `PaymentIcons`, payment-status icons |
| `motion.mdx` | §3.7 table |
| `focus.mdx` | §3.8 table, the D29 hit-area rule |
| `money.mdx` | §3.9 table and dates |

**Component pages** add the following to B12:

- **Specimen screenshot** showing every variant × the key states, in light and dark, plus 200% where the component is text-heavy.
  - Name: `ios_catalog_<component>_variants`, `_variants_dark`, `_variants_200`. In `catalog_screenshots_test.dart`, `shot('<component>_variants$look')`, since `shot()` adds the `${platform}_catalog_` prefix.
- A **"Which variant when"** table, copied from §6. No Stripe prop-mapping table: the mapping stays in §6 (D122).
- **Do / don't pairs:** one correct and one incorrect snippet from real call sites.
- A **supported-variants section** and generated **API Props table** (D107). Describe the available choices without mandatory boilerplate.
- Example-app captures, where the component has them, under **In the example app**, without scenario codes or source paths (D122).

**Specimen captures.** There is one set per component. `<component>` is the snake-case slug:

| Group | Components (slug) | `_200` required |
| --- | --- | --- |
| Stripe parity (48) | `accordion`, `badge`, `banner`, `bar_chart`, `box`, `button`, `button_group`, `checkbox`, `chip`, `code`, `context_view`, `currency_field`, `data_table`, `date_field`, `date_range_picker`, `detail_page`, `detail_page_property_list`, `detail_page_table`, `divider`, `focus_view`, `form_field_group`, `full_page_view`, `icon`, `image`, `inline`, `line_chart`, `link`, `list`, `menu`, `meter_chart`, `onboarding_view`, `overview_page`, `property_list`, `radio`, `search_field`, `select`, `settings_view`, `sign_in_view`, `sparkline`, `spinner`, `switch`, `table`, `tabs`, `task_list`, `text_area`, `text_field`, `toast`, `tooltip` | All except `box`, `divider`, `icon`, `image`, `spinner`, `sparkline` |
| Kit-specific | `icon_button`, `copy_button`, `dialog`, `sheets`, `section`, `navigation`, `step_indicator`, `amount_text`, `info_row`, `countdown`, `privacy_mask`, `action_bar`, `media`, `status_header`, `loading_skeleton`, `state_message`, `chart_module` | `dialog`, `sheets`, `info_row`, `action_bar`, `state_message`, `chart_module` |

- **Phone vs wide.** Docs captures are Android-only (D81): phone AVD at 360×640 dp, dpr 2, and native landscape tablet at 1280×800 dp for wide layouts. Catalog specimens use the keyed, tall-view crop rule in D82, and a specimen taller than the 1200 dp cap continues in ordered `_partN` images (D90); overlay and state captures keep the real device size.
- **Example gallery.** `example/lib/screens/gallery_kit.dart` gets one **New** `_Specimen` per component. Each one is a grid of variants × states with synthetic data only: no real names, no unmasked NIK, no real bank account numbers. The capture test drives each entry in light, dark and, where required, `TextScaler.linear(2)`. Captures are registered in `website/scripts/screens.mjs`. The docs use only `example/build/screenshots_hairline`.

## 11. Phased plan

> **Historical rollout.** Planned work and completion notes retain their original context. Use the [daily guide](design-system.md), current shipped API and latest applicable §8 decision for current work.

Per the owner's standing rule, every PR stops before merge, and a merge needs the owner to name the destination. Each PR is small, and §12 gives its acceptance criteria. A Phase 4 group may be split further if a PR passes about 1,500 changed lines in `lib/`.

### Phase 0: land what exists

- PR #3 (revision 1) is merged to `main` (`f74b882`).
- **Merge PR #1, then PR #4, then PR #5 (this PRD) to `main`.** That is the owner's decision, after each PR's own verification.
- Phase 1 branches from `main` once they are merged. While they are open, Phase 1 stacks on `feat/charts-kyc-capture` and never edits files those PRs are still changing.

### Phase 1: foundations public API and token docs (two PRs)

**1A: type and token API.**

- Export `PaymentType` (D15); add `firstLineHeight` and replace its 8 copies; add `tabular(style)` and `reference(style)`; deprecate `amountStyle(large:)`.
- **New** token enums (D29, D33): `PaymentSize`, `PaymentWidth`, `PaymentSpace` + `PaymentTheme.space`, `PaymentRadius`, `PaymentTextRole`, `PaymentTextColor`, `PaymentFontWeight`, `PaymentIconSize`, `PaymentFieldPart`.
- **New** `PaymentIcons` and the internal tone→icon helper, replacing the two copies.
- **New** `PaymentLocalizations.formatDate` and `dateInputPattern` (D36).
- Align the `StateMessage` padding dartdoc; fix the Contrast brand radius comment; audit the icon family.
- Tests: role values at scale 1; `firstLineHeight` at 1× and 2×; each enum resolves to the §3 value; `formatDate` in en and id; the export surface.

**1B: foundation pages.** Token tables for all §3 pages; new `surfaces` and `iconography` pages; the Stripe role and size mappings.

### Phase 2: adopt and variant gaps (five PRs)

**2A: adopt.** No public API change beyond D12's visual change:

- `PaymentCheckbox` in `VerificationIntro` and `PaymentConfirmation`; the `PaymentRadio` mark in `PaymentMethodPicker`.
- `PaymentDivider` for the 11 raw dividers, `ActionTileGroup` included.
- `PaymentSpinner` in video loading (on the black picture area, `video.dart:365`).
- The `KycCaptureGuide` `errorBuilder` (D9; switches to `PaymentImage` in 4A).
- The internal `_RowShell` (D19).

**2B: Button and Text variants.**

- **New** `PaymentButton.size` (D29) with the 48 dp layout box; **New** `width: PaymentWidth`; **New** `autofocus`.
- The dialog adopts `PaymentButton` with `hug` and `autofocus` (D23).
- **New** `AmountTextVariant` (D24); the three literal-w600 Total rows migrate.
- The `CountdownText` default style.

**2C: feedback renames and variants** (D34, D38).

- `StatusBadge` → **New** `PaymentBadge` (+ `.urgent`, optional icon, 1.6× icon, D20); `NoticeBanner` → **New** `PaymentBanner` (actions assert, D21). `onDismiss` waits for 3B, because its control is a `PaymentIconButton`.
- `showPaymentSnackBar` → **New** `showPaymentToast` + `PaymentToastController` (`pending`, `update`, `dismiss`) on ink tokens (D22).
- `PaymentSpinner.size` → `PaymentSize`, + `delay`; `PaymentTooltip` + `placement`, `type`, `delay` (D40).
- Deprecated aliases or wrappers for every renamed class.

**2D: navigation, list and control parity** (D34, D40, D41).

- `ActionMenu` → **New** `PaymentMenu` with `PaymentMenuItem`, `PaymentMenuGroup` and `onAction`. The custom `trigger` comes in 3B.
- `ExpandableSection` → **New** `PaymentAccordionItem` (+ `actions`) and **New** `PaymentAccordion`. `media` comes in 4A.
- `ActionTile`/`ActionTileGroup` → **New** `PaymentListItem`/`PaymentList` (+ `value`, `size`, `id`, `onAction`). `image` comes in 4A.
- `PaymentTabs` + `tabs: List<PaymentTab>`, `size`, `fitted`; **New** `PaymentTabPanels`.
- `PaymentCheckbox` + `indeterminate`; Checkbox, Radio and Switch + `errorText`, `required`, `hiddenElements`.
- `AmountInput` → **New** `PaymentCurrencyField` (+ `size`, `description`, `padFractionDigits`). `currencies` comes in 4B, with `PaymentSelect`.

**2E: chart parity** (D39). `axis`, `grid`, `showLegend`, `series`, `unit` + `ChartPoint.measure`, sparkline `inspectable`, meter `onSegmentPressed`; chart dartdoc (B1) and token spacing (B2); remove `MeterSegment.color` (Q9). If PR #4 is still open, these can go into PR #4 if the owner prefers.

Screenshots to re-take and inspect in Phase 2: `controls_choices` (light and dark), KYC intro (light and `_200`), `requote`, video loading, the confirm dialog, the toast, history list, the action bar, every renamed component's specimen.

### Phase 3: extract (two PRs)

**3A: text fields.** **New** `PaymentTextField` with `.search` and the parity props; migrate `PaymentCurrencyField`, `PromoCodeInput`, `IdentityForm` and `TransactionHistory`.

```dart
PaymentTextField({
  Key? key,
  required String label,
  TextEditingController? controller,
  FocusNode? focusNode,
  String? hint,                               // Stripe placeholder
  String? description,                        // Stripe description (was helper)
  StatusTone descriptionTone = StatusTone.neutral, // IdentityForm "needs update" = warning
  String? errorText,                          // host/server error (forceErrorText)
  FormFieldValidator<String>? validator,      // runs inside a Form
  bool required = false,
  Set<PaymentFieldPart> hiddenElements = const {},
  PaymentTextFieldType type = PaymentTextFieldType.text, // no password (D1a)
  PaymentSize size = PaymentSize.medium,      // D29: 40/48/56 visual, ≥ 48 box
  PaymentWidth width = PaymentWidth.fill,
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onSubmitted,
  TextInputAction? textInputAction,
  List<TextInputFormatter> inputFormatters = const [],
  TextCapitalization textCapitalization = TextCapitalization.none,
  Iterable<String>? autofillHints,            // overrides the type default
  bool enabled = true,
  bool readOnly = false,
  bool reference = false,                     // referenceFontFamily (promo code)
  String? prefixText,
  Widget? prefixIcon,
  Widget? suffix,
}) // no obscureText (D1a)

PaymentTextField.search({
  Key? key,
  required String query,
  required ValueChanged<String> onChanged,
  String? label,            // default: new generic l10n.search
})
```

- **Tests** (`test/text_field_test.dart`): B3–B10 at each `PaymentSize`; a server error clears after an edit; focus moves to the first invalid field; the search clear button resets `query`; the ring and the border never show together; `hiddenElements` keeps the hidden label in semantics; no `type` value produces `obscureText`.

**3B: icon button, link and copy.** **New** `PaymentIconButton` (D18), `PaymentLink` (D11, `PaymentLinkVariant`) and `PaymentCopyButton` (D3). Migrate the 10 icon buttons, the 5 inline actions and the 2 copy sites. With `PaymentIconButton` available, add `PaymentBanner.onDismiss` and `PaymentMenu.trigger`.

```dart
PaymentLink({
  Key? key,
  required String label,
  required VoidCallback? onPressed,      // host opens URLs; the kit never launches
  bool external = false,                 // trailing open_in_new + "opens outside the app" hint
  PaymentLinkVariant variant = PaymentLinkVariant.primary, // .secondary = caption, underlined
  String? semanticLabel,
})

PaymentCopyButton({
  Key? key,
  required String value,
  required Future<bool> Function(String value) onCopy, // host owns the clipboard
  String? tooltip,                                     // default l10n.copy
})
```

- **New strings** (en and id): `opensExternally`, a generic `search`, `hideBanner`, `moreActions`, `selected(n)`, `pageOf(n, m)`, `mixed`, `optional`, `enterValidDate`, `noResults`, `resultsCount(n)`.
- **Tests** (`test/link_copy_test.dart`): as in revision 2 (48 dp, one node, tooltip spoken, external hint, copy outcome announced, single call while pending, B6 for `secondary` links, the three formerly ring-less sites show the ring).

### Phase 4: parity build-out (four groups, 2–4 PRs each)

Each component lands with its dartdoc, risk-scaled proof for its affected kit rules and decision, a `_Specimen`, captures, and a docs page (B12). The order follows dependencies: later groups compose earlier ones.

**4A: layout primitives.** `PaymentBox`, `PaymentInline` + `PaymentSpan`, `PaymentIcon`, `PaymentImage`, `PaymentCode`; `PaymentDivider` docs (no Stripe props). Migrations: `KycCaptureGuide` photo → `PaymentImage`; the VA number → `PaymentCode(size: large, onCopy:)`; raw `Icon` sites with literal sizes → `PaymentIcon`. Deferred props that need these: `PaymentListItem.image`, `PaymentAccordionItem.media`.

**4B: forms.** `PaymentTextArea`, `PaymentSelect` (+ `.multiple`), `PaymentDateField`, `PaymentDateRangePicker`, `PaymentFormFieldGroup`, `PaymentSearchField` (+ `.multiple`), `PaymentChip` + `PaymentChipList`. Migrations: the applied-promo tag → `PaymentChip(onClose:)`; **New** `IdentityFieldSpec.kind` (D36); `PaymentCurrencyField.currencies` on `PaymentSelect`.

**4C: content.** `PaymentPropertyList`, `PaymentTable`, `PaymentDataTable`, `PaymentTaskList`, `PaymentButtonGroup`; the `table` skeleton shape. Migrations: the status-screen action stack and dialog actions → `PaymentButtonGroup`; status and receipt detail sections → `PaymentPropertyList`.

**4D: views and pages.** `PaymentContextView`, `PaymentFullPageView`, `PaymentFocusView` + `showPaymentFocusView`, `PaymentSettingsView`, `PaymentSignInView`, `PaymentOnboardingView`; `PaymentPageModule`, `PaymentDetailPage`, `PaymentOverviewPage`, `PaymentDetailPagePropertyList`, `PaymentDetailPageTable`.

### Phase 5: pattern adoption (example screens)

Every parity component reaches its §1 payment use in the example, reachable from the scenario picker:

- KYC onboarding (`PaymentOnboardingView` + `PaymentTaskList`), with `IdentityForm` using `PaymentSelect`, `PaymentDateField`, `PaymentFormFieldGroup` and a `PaymentSearchField` province.
- History as a `PaymentFullPageView` with active-filter chips, then the search line with a `PaymentDateRangePicker.button` (D63a), tabs and the list, then the spending overview (`PaymentOverviewPage` + `ChartModule`, two-series bar chart) and the month's figures (D10, D63).
- Transaction detail as a `PaymentDetailPage` (property list module + attempts table), with "Report a problem" (`PaymentFocusView` + `PaymentTextArea`) and `TransactionDetail.onCopyReference` (Q5).
- Settlement statement (`PaymentDataTable`); fee schedule (`PaymentTable`).
- Settings (`PaymentSettingsView`); sign-in (`PaymentSignInView`); order context beside checkout on wide windows (`PaymentContextView`).

### Phase 6: docs information architecture

- **Sidebar.** `Start`, `Concepts`, `Foundations` (Color, Typography, Spacing and radius, Surfaces, Iconography, Motion, Focus and press, Money and dates, Localization). Then **`Components`, one alphabetical list like Stripe's sidebar**: the 48 Stripe names plus the kit-specific components, each under its kit display name (Accordion, Action bar, Amount text, Badge, Banner, Bar chart, Box, Button, Button group, Chart module, Checkbox, Chip, Code, Context view, Copy button, Countdown, Currency field, Data table, …). Then `Patterns`, then `Reference`.
- **Components overview page** keeps the grouping (Layout, Actions and navigation, Content, Forms, Charts, Feedback, Overlays, Views and pages), with a "Stripe Apps name → kit class" column and a status column.
- **Patterns.** "Payment flows" becomes Patterns; KYC capture absorbs `components/capture-source-sheet` (D14); new Views and pages, and Tables on phones.
- **Redirects** through the existing mechanism (`astro.config.mjs` `redirects`, `public/_redirects`, `netlify.toml`): `expandable-section` → `accordion`, `status-badge` → `badge`, `notice-banner` → `banner`, `action-menu` → `menu`, `amount-input` → `currency-field`, `action-tile` → `list`.
- **Specimens.** One `_Specimen` per component and `<component>_variants[_dark|_200]` captures (§10); the `controls_*` captures are renamed (D27).
- The "Not in the kit" page lists only the D28 non-mirrored props, with reasons.

## 12. Acceptance and verification

### Current acceptance

- **Proof and merge gate.** Follow [risk-scaled proof](../AGENTS.md#proof-scaled-to-risk) (D132) and the [local checks](../AGENTS.md#checks) (D129). Run the device flow for affected paths or high-risk proof, not for docs-only changes.
- **UI.** Inspect matching before/after screenshots for UI changes. Use the [device lock and Android capture workflow](../AGENTS.md#screenshots) for native docs captures (D81).
- **Identifier check.** Every backticked PascalCase identifier on a changed docs page exists in `lib/`, or is marked **New**.
- **Boundary grep (B11).** `grep -rn "Clipboard\|dart:io\|http\|launch\|NetworkImage(\|obscureText:" lib` stays empty (the dartdoc may name them; calls and arguments may not); `pubspec.yaml` dependencies stay `flutter` only.

### Original phase-specific acceptance

| Phase | Happy flow | Edge states | Security | Performance |
| --- | --- | --- | --- | --- |
| 0 | `main` builds and passes the above with #1, #4 and #5 merged | — | Unchanged | Unchanged |
| 1A | A host styles text with `PaymentType.of(context).caption` and spacing with `PaymentTheme.space(PaymentSpace.group)`; the kit renders unchanged | Roles at 1× and 2×; `firstLineHeight` matches the old formula; `formatDate` en/id; deprecated `amountStyle(large:)` compiles | Export surface grows only by the listed types; no new dependency | No new rebuilds |
| 1B | Every foundation page shows its full token table and Stripe mapping | 320 px pages do not scroll sideways | Synthetic values only | WebP only |
| 2A | KYC → checkout → pay → receipt unchanged in `flow_test` | Disabled method reason; re-quote checkbox aligned at 100% and 200%; video loading under reduced motion; KYC photo error shows the frame | No behavior change | Widget count equal or lower |
| 2B | Every size of `PaymentButton` presses from anywhere in its 48 dp box; dialog, action bar and Total rows render as before | `small` button: `getSize` ≥ 48×48 and a tap 4 dp outside the visual activates it; dialog at 200% stacks; destructive dialog focuses cancel; `hug` wraps, never truncates | No behavior change | No added layout passes; `size` adds no `LayoutBuilder` |
| 2C | Badges, banners and toasts keep their meaning with icon + words under the new names; old names compile with a deprecation warning | `urgent` badge contrast ≥ 4.5:1 light and dark; pending toast never times out, `update` replaces it, `dismiss` closes it; tooltip flips at screen edges; spinner `delay` shows nothing for a 100 ms wait | No user data in new strings | One `Timer` per delayed spinner, canceled on dispose |
| 2D | Menu groups, accordion items, list items with values, fitted tabs, indeterminate checkbox and currency field sizes work by touch and keyboard | Disabled tab skipped by arrow keys; `PaymentTabPanels` keeps offstage panels unfocusable; `large` list item at 200%; select-all checkbox toggles from mixed | Old names compile with a deprecation warning; no new data enters the kit | Tab panels keep state without rebuilding hidden panels |
| 2E | Two-series spending chart is readable with legend and inspection | Series distinguishable in grayscale (dash + ramp); `axis: none`; percent unit; meter segment pressed through the legend; sparkline `inspectable` box ≥ 48 dp | Values are host `Money` or `measure`; the kit computes no totals | Paint-only (no `AnimationController` in `lib/src/charts`) |
| 3A | Identity form submits; amount parses; promo applies; search filters | P01 (empty, zero, over limit, pasted formatted amount); K02 (non-ASCII name, server error clears on edit, focus to first error); every `size` at 200%; hidden label still spoken | NIK still masked in review; no `obscureText`, no `password` type; no new dependency | No extra rebuilds per keystroke |
| 3B | Copy VA number and receipt ID; open policy; edit from review; close sheets; dismiss promo; clear search | P15 (clipboard fails → "copy failed"); double tap while pending; external hint spoken; all 10 icon buttons show the ring on Tab; banner dismiss reports once and the host removes it; custom menu trigger opens the menu | Copy only receives host-passed values, never NIK; no `Clipboard`, `url_launcher` or `dart:io` in `lib` | Static press scale only (100 ms; 0 under reduced motion) |
| 4A | VA block renders as `PaymentCode` with copy; KYC photo, promo media and bank logo render through `PaymentImage`; a Box/Inline specimen matches §3 tokens | Image loading → error fallback with alt text; `kbd`/`samp`/`pre` at 200%; `noWrap` scrolls inside the block only; decorative icon not in semantics | No `NetworkImage` constructed in `lib`; VA digits spoken in groups, never logged | Image fade uses `quick` and is 0 under reduced motion; no image decoding in `build` |
| 4B | Date of birth by typing and by picker; occupation by select; province by search; history date range applied and shown as a chip | Partial date shows no error; invalid date; out-of-range host error; 38-option search at 200% with the keyboard up; no results; multi-select apply; chip close is its own 48 dp target | Date rules, ranges, presets and the currency list are host-supplied; search runs locally or through the host callback; no free text logged | Local filtering of 1,000 options stays under one frame (16 ms) in a profile-mode widget benchmark |
| 4C | Statement table pages, selects and runs a row action; fee table shows a total footer; KYC task list reflects host statuses; receipt actions group | Narrow collapse at 320 dp and 200%; select-all indeterminate; empty with create action; error with retry; cursor paging calls the host; blocked task spoken; button group collapses into a menu | Rows, totals and statuses come from the host; the kit sums nothing | `.local` paging of 1,000 rows builds only 25; narrow layout is a lazy list |
| 4D | Each view hosts in a plain `Scaffold` body, a tab and (FocusView) a sheet; sign-in calls the host; settings save shows busy then "Saved"; onboarding completes and calls `onCompleted` once | Phone vs 1024 dp layouts (widget tests); FocusView confirm-close on back, scrim and close; sign-in error banner gets focus; pending pages show skeletons; breadcrumbs collapse to the parent | `PaymentSignInView` subtree has no `EditableText`; no router or `Navigator.push` outside `showPaymentFocusView`; no kit timer in onboarding | One rebuild per host state change; two-column layout switches by constraints, not `MediaQuery` polling |
| 5 | Every §1 payment use is reachable from the scenario picker; `flow_test` covers sign-in → KYC onboarding → checkout → detail page → report a problem | Each new screen in light, dark and 200%; Indonesian strings at 200% | Synthetic data only (no real names, NIK, bank accounts) | The existing perf harness checkout workload is unchanged |
| 6 | Every component has a page that meets B12 with a specimen; the sidebar lists all components alphabetically | Redirects resolve; 320 px pages do not scroll sideways | Docs screenshots use synthetic data only | `dist/` size noted; WebP only |

**Done for this initiative:**

- Every foundation page has its full token table.
- All 48 Stripe entries and the kit-specific components are Have, with B1–B13 checked, a variant specimen and a docs page.
- No Tier 2 file contains a private copy of a Tier 1 control. Review grep: no `CheckboxListTile`, `_Radio`, `OutlineInputBorder`, raw `Divider(`, `IconButton(`, `TextButton(` or `CircularProgressIndicator` outside `lib/src/controls` and `lib/src/foundation`. Exception: the toast draws the SDK-identical themed close `IconButton` inside its pill (D80).
- The deprecated names from D34 still compile in 0.3.0 (D133).
- "Not in the kit" lists only the D28 non-mirrored props.

## 13. Non-goals, risks, open questions

### Non-goals

- Mirroring the props listed as not mirrored in D28: password inputs, sub-minor-unit amounts, raw CSS and numeric layout props, DOM attributes, SVG strings, kit-side time zones, kit timers that navigate.
- Components or variants that are not on Stripe's list, unless they pass the admission rule and §9 rule 1 (for example: a compact list density, table sorting, inset dividers).
- A router, deep links, URL launching, or an app bar owned by the kit (D31).
- PIN, OTP or password fields, or any secret input. A photo-grid gallery browser.
- New dependencies, network calls, camera or clipboard access inside `lib`.
- Bundled fonts, an icon package or an SVG renderer.
- Exporting `PaymentFocusRing` or `PaymentPressScale` without owner approval.
- Web as a product target (web-specific design or fixes) and desktop (macOS, Windows, Linux) (D64). The web build is a documentation preview.

### Risks

| Risk | Mitigation |
| --- | --- |
| **Catalog filler** (PRD.md §2): 25 Build components could become a screenshot gallery | Every parity component has a §1 payment use, is reachable in Phase 5, and meets B13 before its page says Have |
| Public API grows from about 40 to about 90 types in 0.x | Sketches are reviewed before code; constructors take only Stripe props and existing call-site needs; §9 rule 0 requires the Stripe citation |
| Renames break hosts that track `main` | D34 aliases or wrappers for one minor release; CHANGELOG migration snippets; redirects for docs slugs |
| D29 makes small controls take 48 dp of layout | Documented on the Button and Focus pages; specimens show small buttons in a module header, where 48 dp is already the row height |
| Tables on phones read worse than a real table for wide statements | The D30 collapse keeps every cell with its header label; the wide layout is unchanged; the statement example is inspected at 320 dp and 200% |
| Tooltip on `OverlayPortal` diverges from Flutter's `Tooltip` behavior (long-press, hover, dismiss) | Widget tests for hover, long-press, focus and Escape; reduced motion; keep `PaymentTooltip`'s current 500 ms default |
| Visible changes: receipt copy feedback; method picker disabled icon; dialog buttons; toast colors; history search focus; icon recolors (D18); renamed docs URLs | Listed in CHANGELOG per PR; before and after screenshots inspected |
| Variant creep after the system is public | §9 on the components overview page; reviewers check the Stripe citation or the two-use citation |
| `IdentityForm` regression from field kinds: server errors, focus order, autofill | Existing K02/K07 tests, plus per-kind tests in 4B |
| Branch churn: #1, #4 and #5 unmerged | Phase 1 waits for Phase 0 or stacks on #4; it never edits files those PRs are changing |
| Machine limits (8 GB, flaky full-suite loads) slow a 48-specimen capture run | Per-file test runs; captures per phase, not all at once; one simulator session |

### Owner decisions (resolved 31 Oct 2026)

The owner accepted every recommendation below on 31 Oct 2026. The parity decision later that day superseded some of them, as marked.

1. **Date of birth / field kinds.** ~~Decided: no (D4).~~ **Superseded by parity: yes.** `IdentityFieldSpec.kind` (`text`, `date`, `choice`) with `PaymentDateField` and `PaymentSelect` (D36).
2. **Switch and Tooltip have no Tier 2 consumer.** Decided: keep. **Resolved by parity:** the `PaymentSettingsView` example gives `PaymentSwitch` a real use; `PaymentTooltip` is used for the fee info icon in the fee table.
3. **Export `PaymentFocusRing` and `PaymentPressScale`?** **Decided: keep them internal.** Unchanged.
4. **Sidebar wording.** **Decided: "Patterns".** Unchanged. The Components list is now alphabetical (Phase 6).
5. **`TransactionDetail` reference copy.** **Decided: yes** (`onCopyReference`), in Phase 5.
6. **Export `PaymentType`** (D15). **Decided: yes.** Unchanged.
7. **Button sizes.** ~~Decided: `hug` only.~~ **Superseded by parity:** `PaymentSize` small / medium / large plus `PaymentWidth`, with the D29 rule that the layout box stays ≥ 48 dp.
8. **List density variant?** ~~Decided: no.~~ **Superseded in part:** Stripe's ListItem has `size: default | large`, so **New** `PaymentListItemSize.standard / .large` ships (both ≥ 48 dp). A compact density is still refused, because Stripe has none and it would break B5.
9. **`MeterSegment.color`.** **Decided: remove it.** Unchanged; Stripe's Meter has no per-segment color.
10. **Toast restyle** (D22). **Decided: yes.** Unchanged.

### Open questions (revision 3)

11. **Stripe text roles.** Stripe's Inline has nine `font` roles, and five of them (`subtitle`, `subheading`, `lead`, `bodyEmphasized`, `kicker`) have no matching `PaymentType` role. Map them onto the existing nine roles (§3.2 table), or add roles to `PaymentType`? **Resolved: map (D35).** D15 just froze nine roles as public API. `lead` and `kicker` would add looks with no second use, and a larger `lead` would compete with the one display amount per screen.
12. **Typed date order in English.** `MoneyFormat.en` follows US separators. Should `PaymentDateField` typed entry use `MM/DD/YYYY` in `en`, or `DD/MM/YYYY` in both locales? **Resolved: `DD/MM/YYYY` in both, overridable by the host, with the pattern always shown as the hint and the picker as the primary path.** The kit's users are in Indonesia even when the UI is in English. A per-locale order would make the same date of birth type differently after a language switch.

## 14. Issue checklist

> **Historical checklist.** Issues and implementation notes retain their original context, not today's backlog. Use the [daily guide](design-system.md), current shipped API and latest applicable §8 decision for current work.

```markdown
### Design system: full Stripe Apps parity (docs/prd-foundation-components.md, revision 3)

**Phase 0: land what exists**
- [x] PR #3 merged: foundation PRD on main (f74b882)
- [x] Owner answers Q1–Q10 (31 Oct 2026)
- [x] Owner decision: full Stripe Apps parity, 48 components (31 Oct 2026)
- [x] Owner reviews revision 3 (D28–D44) and answers Q11–Q12
- [x] Merge PR #1 (docs/component-catalog) to main (owner)
- [x] Merge PR #4 (feat/charts-kyc-capture, stacked on #1) to main (owner)
- [x] Merge PR #5 (docs/design-system-prd) to main (owner)
- [x] Record Q1–Q12 and D28–D44 in docs/decisions.md

**Phase 1A: type and token API**
- [x] Export PaymentType; firstLineHeight (replace 8 copies); tabular/reference; deprecate amountStyle(large:) (D15)
- [x] Token enums: PaymentSize, PaymentWidth, PaymentSpace + PaymentTheme.space, PaymentRadius, PaymentTextRole, PaymentTextColor, PaymentFontWeight, PaymentIconSize, PaymentFieldPart
- [x] PaymentIcons + internal tone→icon helper (replace 2 copies)
- [x] PaymentLocalizations.formatDate + dateInputPattern (D36)
- [x] StateMessage padding dartdoc; Contrast radius comment; icon family audit

**Phase 1B: foundation pages**
- [x] Token tables + Stripe mappings: color, typography, spacing and radius, motion, focus, money and dates
- [x] New pages: Surfaces, Iconography

**Phase 2A: adopt**
- [x] PaymentCheckbox in VerificationIntro + PaymentConfirmation; PaymentRadio mark in PaymentMethodPicker (D12)
- [x] 11 raw dividers (incl. ActionTileGroup) → PaymentDivider
- [x] Video loading → PaymentSpinner; KycCaptureGuide errorBuilder (D9)
- [x] Internal _RowShell (D19)

**Phase 2B: Button and Text variants**
- [x] PaymentButton size (small/medium/large, 48 dp box, D29), width (PaymentWidth), autofocus
- [x] showPaymentConfirmDialog uses PaymentButton (hug + autofocus) (D23)
- [x] AmountTextVariant; deprecate emphasis; migrate total rows (D24); CountdownText default style

**Phase 2C: feedback renames and variants**
- [x] StatusBadge → PaymentBadge (+ .urgent, optional icon, 1.6× icon) (D20, D38)
- [x] NoticeBanner → PaymentBanner (actions assert) (D21, D38)
- [x] showPaymentSnackBar → showPaymentToast + PaymentToastController (pending/update/dismiss), ink tokens (D22, D38)
- [x] PaymentSpinner PaymentSize + delay; PaymentTooltip placement/type/delay on OverlayPortal (D40)
- [x] Deprecated aliases/wrappers + CHANGELOG migration (D34)

**Phase 2D: navigation, list and control parity**
- [x] ActionMenu → PaymentMenu (+ PaymentMenuItem, PaymentMenuGroup, onAction)
- [x] ExpandableSection → PaymentAccordionItem (+ actions) + PaymentAccordion
- [x] ActionTile/ActionTileGroup → PaymentListItem/PaymentList (+ value, size, id, onAction) (D41)
- [x] PaymentTabs (tabs: PaymentTab, size, fitted) + PaymentTabPanels
- [x] Checkbox indeterminate; Checkbox/Radio/Switch errorText, required, hiddenElements
- [x] AmountInput → PaymentCurrencyField (+ size, description, padFractionDigits)

**Phase 2E: chart parity**
- [x] axis, grid, showLegend, series (≤3), unit + ChartPoint.measure; sparkline inspectable; meter onSegmentPressed (D39)
- [x] Chart dartdoc (B1), token spacing (B2), remove MeterSegment.color (Q9)

**Phase 3A: text fields**
- [x] PaymentTextField (size, type without password, description, required, hiddenElements) + .search; docs, tests, specimen
- [x] Migrate PaymentCurrencyField, PromoCodeInput, IdentityForm, TransactionHistory

**Phase 3B: icon button, link and copy**
- [x] PaymentIconButton; migrate 10 sites (D18)
- [x] PaymentLink (PaymentLinkVariant primary/secondary, external); migrate 5 inline actions
- [x] PaymentCopyButton; migrate 2 copy sites
- [x] PaymentBanner.onDismiss and PaymentMenu.trigger on PaymentIconButton

**Phase 4A: layout primitives**
- [x] PaymentBox (D33)
- [x] PaymentInline + PaymentSpan (D33, D35)
- [x] PaymentIcon (+ .tone); migrate literal-size Icon sites
- [x] PaymentImage (D42); KycCaptureGuide photo, promo media; PaymentListItem.image, PaymentAccordionItem.media
- [x] PaymentCode (+ copy); VA number block
- [x] Divider docs page (no Stripe props)

**Phase 4B: forms**
- [x] PaymentTextArea
- [x] PaymentSelect (+ .multiple); IdentityFieldSpec.kind (D36); PaymentCurrencyField.currencies
- [x] PaymentDateField (D36)
- [x] PaymentDateRangePicker (presets, granularity) (D36)
- [x] PaymentFormFieldGroup
- [x] PaymentSearchField (+ .multiple) (D37)
- [x] PaymentChip + PaymentChipList; migrate the applied-promo tag

**Phase 4C: content**
- [x] PaymentPropertyList + PaymentPropertyListItem
- [x] PaymentTable (+ row, header cell, cell; narrow collapse) (D30)
- [x] PaymentDataTable (columns, cell types, row actions, selection, pagination; reorder/resize not mirrored (D28)) (D30, D43)
- [x] PaymentTaskList + PaymentTaskListItem
- [x] PaymentButtonGroup; migrate status stack and dialog actions (D23)
- [x] LoadingSkeleton table shape

**Phase 4D: views and pages**
- [x] PaymentContextView, PaymentFullPageView (D31)
- [x] PaymentFocusView + showPaymentFocusView (size, confirmClose) (D31, D40)
- [x] PaymentSettingsView
- [x] PaymentSignInView (no credential inputs, no EditableText test) (D32)
- [x] PaymentOnboardingView (onCompleted, phone layout) (D44)
- [x] PaymentPageModule, PaymentDetailPage, PaymentOverviewPage
- [x] PaymentDetailPagePropertyList, PaymentDetailPageTable

**Phase 5: pattern adoption (example)**
- [x] KYC onboarding with task list and field kinds
- [x] History full page + date range filter + active-filter chips; spending overview (D10)
- [x] Transaction detail page (property list + attempts table); report a problem focus view; onCopyReference (Q5)
- [x] Settlement statement (DataTable); fee schedule (Table)
- [x] Settings view; sign-in view; order context view on wide checkout
- [x] flow_test: sign-in → KYC onboarding → checkout → detail page → report a problem

**Phase 6: docs IA**
- [x] Sidebar: Foundations; Components as one alphabetical list (48 Stripe + kit-specific); Patterns; Reference
- [x] Components overview: groups + Stripe name → kit class + status
- [x] Redirects: expandable-section, status-badge, notice-banner, action-menu, amount-input, action-tile
- [x] Every component page: Stripe → kit table, closed variant set, which-variant-when, do/don't, example screen (mapping table and scenario codes later removed, D122)
- [x] `_Specimen` per component; captures `<component>_variants[_dark|_200]`; rename controls_* (D27)
- [x] Patterns: loading, empty and error, forms, views and pages, tables on phones
- [x] "Not in the kit": D28 non-mirrored props only
- [x] PRD.md §16a row updated to full Stripe parity (revision 3)

**UI review P1: foundations and a bilingual demo** (D46, D56; #46, #47, #48, #50, #59, #60)
- [x] Every `lib/src` spacing value through `PaymentTheme.space`; role dartdoc lists its uses; StatusHeader gap 8 → 12; 7 → 8 (D46)
- [x] Internal `FirstLineRow` for list item, accordion, toast, state message, status header; task-list icon on the first line (D56)
- [x] Fields 48 / 56 / 64 with one 16 text edge; currency field height; search row inset
- [x] Chip centring and wrapped radius; tab edge fade and reveal; list value under the title at large text
- [x] Stable action bar, skeleton, copy failure, countdown and chart figures
- [x] Link text on the column edge (#65, part)
- [x] Gallery and flow screens bilingual; `_id` / `_id_200` captures

**UI review P2: feedback and overlays** (D45, D47, D48, D48a, D49, D54, D55; #45, #52, #53, #61, #65)
- [x] Confirm: phone bottom sheet with stacked full-width actions; wide centred dialog with one equal-width row (D45)
- [x] Menu: phone action sheet; wide panel 16 dp from the edges with a reserved icon column (D55, #61-1)
- [x] Tooltip opens on tap; `trigger` builder for interactive info buttons; fees ⓘ toggles its hint (D49)
- [x] Banner anatomy: first-line icon and close, one text column, at most one small button plus one link; changed amounts state old → new without dismiss (D48, D48a)
- [x] `PaymentButtonGroup(collapse: none)` stacks at full width, emphasized on top (#65, part)
- [x] Sheet header first-line alignment; hug state-message action; padded privacy-mask lock (#61)
- [x] One primary per surface in the example; promo "Why this?" sheet (D54, D49); D47 documented

**UI review P3: rows, content, tables and charts** (D57, D58, D60; #62, #63-4, #63-7, #58-3, #65 date range)
- [x] `reference` on `InfoRow`, `PaymentPropertyListItem`, `PaymentDetailValue` (+ `onCopy`); copy glyph on the value edge (D57)
- [x] Line and bar charts: latest value selected at rest, one exact label in a fixed band, guide line, emphasised point or outlined bar, tap / drag / hover; ≤ 12-point markers; scaled y gutter (D58)
- [x] `ChartModule`: caption line only when present; plot capped at `compactHeight` at large text (#58-3)
- [x] Narrow `PaymentTable` / `PaymentDataTable` rows as property rows with the ⋮ on the title line; Total divider; select-all inset; non-breaking ID hyphens (D60)
- [x] `PaymentSection` 36 dp header band; navigation selection weight + indicator, 48 dp pitch; task-list connector documented
- [x] Dates joined with U+00A0; range dash glued with U+2060 (#63-6, #65)

**UI review P4: search and date pickers** (D50, D51, D52, D52a; #54, #55, #56, #65)
- [x] Search: phone full-height sheet with a focused field, 48 dp rows and a multiple-selection Done; wide floating list in an overlay (D50)
- [x] Kit range calendar sheet: two-tap range, typed entry, pinned summary / Apply / Clear; "Custom range" on the presets' text column (D51)
- [x] Kit date sheet: wheel for spans over five years, calendar otherwise, full-width Choose date (D52, D52a, Q2 default)
- [x] `PaymentLocalizations.monthName`, `formatMonthYear`, `formatDateLong`, `weekdayShort`, `firstDayOfWeek`; no `showDatePicker` / `showDateRangePicker` in `lib`
- [x] Radio group error once; one-line select hint at 200%; field groups side by side at 329 dp, 24 between groups (#65)

**UI review P5: views and pages** (D53, D59, D59a, D61, D62 for detail pages, D57 in the context view; #57, #63, #49-4/5, #58-1, #64-1/2, #66)
- [x] Content column 640 dp from 600 dp; two columns up to 1040 dp from 840 dp; full-bleed hairlines (D53, Q1)
- [x] Phone header: `pageLink` or one action as "Label ›" on the title row; more behind ⋮; nothing under the title (D59a)
- [x] Footer `primaryAction` / `secondaryAction` on `PaymentFullPageView` and `PaymentDetailPage`; `pageAction` deprecated (D62, Q3)
- [x] Header scrolls with the body at large text (#49-4)
- [x] Account-linking sign-in: tiles, can / cannot, legal sentence and pinned Continue / Cancel; `learnMore` and `footnote` deprecated (D61)
- [x] Breadcrumb chevron hangs at the title edge; one breadcrumb → title gap; table outer cells on the content edge
- [x] Transaction detail: "Lihat struk" primary, quiet "Laporkan masalah", no phone breadcrumb; history "Laporan ›"
- [x] Settings legend → first control: one 16 dp gap for fields and selection rows (#66; 8 dp was tried first, see `docs/decisions.md`)
- [x] One pinned footer for views, the action bar and sheets (P4's `KitSheetFooter` merged into `PinnedFooter`)

**UI review P7b: readable field labels, quiet buttons on the edge** (#73, #65)
- [x] Above 1.5× text every field's label sits above the box and wraps; box heights unchanged; label stays the spoken name; hint on focus only (#73)
- [x] Quiet hug `PaymentButton` text on the column edge (end edge in trailing slots), box hanging ≤ 12 dp outward; button groups, accordion actions and full-width buttons stay centred (#65)

**UI review P6: payment path, priority action at the bottom** (D62; #49, #58, #64)
- [x] Internal `ActionFrame`: bounded height pins the primary and at most one quiet action through `ViewFrame` / `ViewFooter` / `PinnedFooter`; unbounded keeps the inline layout
- [x] Adopted by `PaymentConfirmation`, `AuthorizationPrompt`, `PaymentStatusView`, `VerificationIntro`, `VerificationStatusView`; additive `header`, `PaymentStatusView.secondaryAction` (quiet)
- [x] Example: KYC intro / status, confirm, authorize, status and receipt are view steps; tab bar hidden from KYC through the receipt; host tools in an app-bar "Demo tools" sheet
- [x] Receipt: "Selesai" primary, quiet "Lihat detail" (#49-1); checkout bar holds only the action (#64, #58-2); cancel / back / close quiet beside another action (#49-3)
- [x] KYC identity, documents and review steps pin their submit (P7a: `IdentityFormController`, `PaymentOnboardingView.primaryAction`, `VerificationReview.inlineSubmit`)

**UI review P7a: flow leftovers** (D62, D59a; #58, #64)
- [x] `IdentityFormController` (`submit()`, `busy`, `canSubmit`), `IdentityForm.controller`, `VerificationReview.inlineSubmit` / `submitButton` / `isReady`, `PaymentOnboardingView.primaryAction` / `secondaryAction`
- [x] Example KYC details, documents and review pin their submit
- [x] Header title never breaks inside a word; a link that doesn't fit beside it takes its own start-aligned line
- [x] History lists transactions before the month's figures; "Demo tools" folded into the settings sheet
- [x] History at SE 200% shows a transaction row on the first screen (D63, D63a, P7d)

**UI review P7c: full capture refresh and decision record** (D45–D62; #46, #64)
- [x] One `CAPTURE_ONLY` sweep covers every registered catalog look; the full session shoots only the states without a slug
- [x] Catalog (light, dark, 200, id, id_200), kit and flow captures on iPhone 16 Pro; the SE 200% set; the iPad mini set
- [x] iPad mini KYC details, documents and review captures (#64)
- [x] Copy failure label under the glyph (#46 follow-up); document tile badge under the limits at large text; documents scenarios start with the details done
- [x] Design decisions page: "UI review, 1 November 2026" with D45–D62, after captures and issue links; Surfaces shows the phone menu sheet

**Platform scope** (D64; phase 1 targets iOS and Android, phones and tablets)
- [ ] Android phone and tablet capture/review pass (D64)
```

### Phase 2E implementation notes

Series use solid, long-dash (8/4), and dash-dot (8/3/2/3) encoding. MeterSegment.measure supports percentage and number readings. Inspectable sparklines use press-and-hold tooltips. The headline region derives from the amount line, caption line and section gap.

### Phase 3A implementation notes

Text fields retain 16 px input text. Width is deferred to field groups. keyboardType overrides type traits for custom host keyboards. Sizes use H−8 / H / H+8 padding rather than the earlier 40/48/56 sketch.

Measured text-field heights: 48 / 56 / 64 dp (small / medium / large).

### Phase 3B implementation notes

Icon buttons retain tooltips and 48 dp targets. External links announce link role and hint, with directional alignment and trailing icons. Menu trigger receives toggle and focusNode and returns a kit button. Copy feedback is inline; success reverts after 1500 ms. Banners report dismissal once.

### Phase 4A implementation notes

Layout primitives use semantic enums and internal resolvers. PaymentIcon.tone accepts an icon override. Image providers and copy operations belong to the host. Accordion leading remains deprecated until 0.3.0 (D123).

### Phase 4B-1 implementation notes

Fields share labels, disabled scope and errors. Select supports Form validation and focus nodes; date patterns are app-wide. Identity date values are ISO calendar dates. Fields fill their parent; css width is not mirrored. Multiple values use the .multiple factory. Currency changes report reparsed values after a frame.

### Phase 4B implementation notes

Multiple selections use .multiple factories, date ranges use fromPreset, and presets open in a kit sheet. Fields fill rather than mirror css width. Select integrates Form validators and focus nodes. Phase 5 retains history filter integration, identity grouping and province search in the real flow.

### Phase 4C-1 implementation notes

PropertyList, responsive Table and table skeleton are implemented. Tables collapse below 600 dp or at large text; wide cells repeat column labels in semantics.

### Phase 4C-2 implementation notes

At most one primary action. Auto overflow moves actions from the end, retaining the first; destructive actions always occupy a separate final menu group. The layout computes visible buttons immediately, while menu contents and focus exclusion update after layout. Vertical groups retain host order; overflowing non-collapsing rows put the emphasized action on top. menuTrigger uses the existing menu builder contract. TaskList supports one level of children and uses distinct shapes and spoken status. Receipt has one action; TransactionDetail actions remain arbitrary host widgets.

### Phase 4C-3 implementation notes

D43 amended 1 Nov 2026: the owner approves local sorting and filtering exclusively over host-supplied rows. Offset/cursor pages are never filtered or reordered locally; callbacks report intent. Local sorting is stable and cycles ascending, descending, host order. Select-all covers this page and retains off-page selections. batchActions is a kit addition for host statement actions. Narrow tables render only the current page in a non-scrolling Column. ID cells are bounded at 160 dp. Plan cut: column reorder and resize are deferred to Phase 6; enabling either flag asserts false. Control columns omit cell padding because the planned padded 48 dp checkbox cell overflowed by 8 dp.

### Phase 4D-1 implementation notes

Views own their body scroll with an unbounded non-scrolling fallback; hosts own scaffolds and routes. FocusView size belongs to its presentation function. Drag dismissal is disabled; PopScope protects close, scrim, Escape and Back, with a guarded confirmation dialog. Brand types are asserted. Sign-in has no free widget slot or credential editor; learn-more is a separate focus route. Onboarding completion is post-frame on the transition, without timers, and phone content precedes collapsed tasks. Settings status lives in the header live region. Plan deviation: the test host also needs GlobalCupertinoLocalizations.delegate for Indonesian iOS route localization; missing it produced a Flutter localization error.

### Phase 4D-2 implementation notes

DetailPage owns its vertical scroll and must not be nested in FullPageView; OverviewPage and modules never scroll vertically. Primary/secondary columns use 2:1 at 840 dp and otherwise stack. Breadcrumbs collapse to the immediate parent. Pending uses skeleton blocks. Module errors use warning tone (D25). DetailValue adds subText, and extraActions use a menu. Code wraps by default and noWrap fades overflowing edges. Fitted tabs measure labels at the current text scale and fall back to horizontal scrolling. Material-owned exception: outlined floating labels are single-line; keep labels short (24 characters or fewer) and put detail in description. The attempted two-line 60-character label at 320 dp and 200% still exceeded max lines, so it was reverted. *UI review P7b (#73): above 1.5× text the label moves above the box and wraps.* Test deviation: the synthetic Flutter test font makes Bank transfer too wide for three equal tabs at 393 dp; the fitting test uses 800 dp while the final captures inspect real simulator typography. Captures are refreshed only for the 4C–4D set plus Code/Tabs under the owner one-run rule.

The Phase 4C–4D API sketches above are synchronized with the implemented optional sort/filter, focus size placement, menu trigger builder, detail values and scroll ownership.

### Phase 5-1 implementation notes

Carry-over alignment and phone table fixes ship with direct module admission, reference copy, grouped identity fields and searchable host options. The owner approved six stacked PRs, the search enum migration and dropping DataTable reorder/resize (D28, deprecated in 6-1). No new dependency or host transport was added.

### Phase 5-2 implementation notes

Sign-in H04, KYC onboarding, history/spending A01 and wide checkout order context use bounded view bodies. The host owns async work, filters, chart totals and task states. API names follow the existing task, refund, money and verification models (see decisions).

### Phase 5-3 implementation notes

A02–A05 exercise transaction details/reporting, settlement statements, fees and grouped settings. Reports send metadata only; downloads are synthetic preparation. The H04 integration story extends sign-in and KYC through payment, detail and reporting. Verification results are recorded in the PR.

### Phase 6-1 implementation notes

Component and pattern navigation now follows D34 and Q4. Thirteen URL moves preserve existing inbound links through three redirect mechanisms. D28 drops reorder/resize with deprecations instead of adding unused drag controls.

### Phase 6-2 implementation notes

The 65 component pages now contain usage from real calls, mapping, closed variants, selection rules, states, do/don't, content, accessibility, example usage and generated API. Three missing kit-specific pages and a small structural lint ship together. The full Phase 6 checklist waits for example screenshots in 6-3.

### Phase 6 implementation notes

The final phase adds named kit specimens, refreshes captures in one sequential simulator session, and connects eight example screen compositions to component and pattern pages. Existing capture modes are retained and extended rather than restructured. Synthetic identities remain masked in review, and no real KTP is used.
