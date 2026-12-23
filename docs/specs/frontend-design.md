# Front-end design spec

Reusable contract for any agent building or restyling a user interface: web, desktop or
native. The orchestrating agent in T3 Code loads it before it delegates or does front-end
work, pastes the relevant parts into each child thread's brief, and uses the
[acceptance checklist](#7-acceptance-checklist) to accept or reject what comes back. Goal:
distinctive, deliberate interfaces, not the generic defaults models fall back to (Inter,
purple gradients on white, centered hero + three cards).

## 1. Applicability and non-goals

**Applies to** any rendered front end: web pages, web apps, dashboards, components,
artifacts, desktop apps (Electron, Tauri, native macOS/Windows/Linux) and native mobile
apps. It is stack-agnostic. CSS, pixel breakpoints and browser tools below are **web
examples**; map them with [1.1](#11-platform-equivalents). On Sammy's default web stack
(Next.js + React, SCSS-module design system per [web-app](../../skills/web-app/SKILL.md))
tokens live in `src/design-system/tokens/*.scss` as CSS variables and components consume
them.

### 1.1 Platform equivalents

Same contracts everywhere; only the mechanism changes. Non-web rows are recommendations by
analogy (see [section 3](#3-evidence-vs-recommendations)); verify API names against the
platform's own docs before relying on them.

| Concern | Web (example) | Desktop / native equivalent |
|---|---|---|
| Tokens | CSS custom properties, SCSS token files | Electron/Tauri: the same CSS variables. Native: the platform's theme/resource layer (e.g. SwiftUI asset-catalog colors + a type-style enum, Compose theme objects, XAML resource dictionaries, QML/Qt style properties), one named value per role |
| Size classes | ~390px mobile, ~1440px desktop, 320px minimum | the app's declared minimum window, its default window, and a large/maximized window; phone + tablet size classes on mobile; 1x and 2x display scale |
| States | hover, `:focus-visible`, empty, loading, error | plus focused vs unfocused window, menus, dialogs/sheets, disabled, offline, first run, light/dark and high-contrast appearance |
| Type defaults | Inter / Roboto / Arial / `system-ui` as reflex | the platform system face is a legitimate *deliberate* choice where native conventions matter; then put distinctiveness in color, layout, iconography or one display face, and state the reason in the plan |
| Motion fallback | `prefers-reduced-motion` | the OS reduce-motion / animation setting (e.g. Reduce Motion on Apple platforms, animation effects off on Windows, remove animations on Android); same rule: non-essential motion off |
| Text scaling | browser zoom to 200% | the OS text-size / Dynamic Type setting at its larger steps |
| Focus | visible `:focus-visible` ring | visible keyboard focus on every control, full keyboard access, native focus ring or an equally visible custom one |
| Rendered verification | Playwright, T3 preview tools, a real browser | Electron: Playwright's Electron support or the app's own window capture; native desktop: an OS window screenshot of the running app; iOS/Android: simulator or emulator (in T3, the device tools); never only a build log |

**Not:**

- A replacement for an existing brand or design system. If the product has one, use it;
  this spec only governs what the system leaves open.
- A component library, a fixed palette, or a house style. Every direction below is an
  example, not a default.
- An accessibility audit. It sets a [quality floor](#56-quality-floor), not full WCAG
  conformance.

## 2. How to use it (orchestrator workflow)

1. **Load** this spec when a task creates or restyles visible UI. Skip it for logic-only
   changes that leave the rendered result untouched.
2. **Write the visual direction brief** ([5.1](#51-visual-direction-brief-first)) yourself
   or with the user, before any child starts. If the user gave references or words about
   look and feel, quote them verbatim.
3. **Brief the child** with: the direction brief, the existing design system (paths to
   tokens/components) or "none", the contracts in section 5 (paste or link), the
   [brief snippet](#65-ready-to-paste-child-brief), and how to run the app.
4. **Gate on the plan.** The child returns a design plan ([5.2](#52-plan-then-critique))
   before building. Review it against the brief and the
   [generic-defaults list](#53-anti-generic-rules); send back revisions if needed.
5. **Accept the build** only with the hand-back below, checked against section 7.

**Child hands back:**

| Item | Content |
|---|---|
| Design plan | final version, with what changed after critique |
| Screenshots | each size class from [1.1](#11-platform-equivalents) (web: desktop ~1440px and mobile ~390px; desktop app: min, default and large window), plus key states (hover/focus, empty, error, loading, dark mode if any); file paths |
| Checklist | section 7, each item pass / fail / n.a. with one line of evidence |
| Tokens | where they live; confirmation that components use no hardcoded colors |
| Gaps | anything not verified (e.g. "no browser / app window capture available, not visually verified") |

## 3. Evidence vs recommendations

- **Evidence** = what a cited source reports. Sources are vendor docs, vendor blogs, one
  practitioner blog, and W3C/MDN. The vendor reports are qualitative (example outputs, no
  metrics), so treat them as informed practice, not controlled results.
- **Recommendation** = a rule this spec sets, derived from that evidence. It is a working
  contract for agents, not a proven fact; change it if it stops producing good work.
- **Scope of evidence:** every source is about web UI (or WCAG/MDN web guidance). Applying
  it to desktop and native apps, and the [platform equivalents](#11-platform-equivalents),
  is a recommendation by analogy, not reported evidence. WCAG contrast ratios are used as
  the target bar on every platform.

## 4. Evidence and recommendations

### 4.1 Evidence

| # | Finding | Source |
|---|---|---|
| E1 | Unguided, a model asked for a landing page "will almost always conform to Inter fonts, purple gradients on white backgrounds, and minimal animations", attributed to "distributional convergence" toward safe, high-probability choices. | [1] |
| E2 | Models are steerable: a ~400-token reusable prompt on typography, color/theme, motion and backgrounds visibly improved SaaS landing, blog and dashboard examples (qualitative). It says "Dominant colors with sharp accents outperform timid, evenly-distributed palettes", recommends CSS variables, and that "one well-orchestrated page load with staggered reveals ... creates more delight than scattered micro-interactions". | [1] |
| E3 | Steering away from one default lands on the next: models still converge on choices such as Space Grotesk. | [1] |
| E4 | Current AI-design clusters: cream (~#F4F1EA) + high-contrast serif + terracotta (~#D97757); near-black + acid-green or vermilion; broadsheet hairline layouts; the "SaaS-card kit" (identical rounded cards, same soft shadow, decorative gradient washes); template chrome (ALL-CAPS eyebrows, middle-dot meta strings, monospace data labels, arrows appended to links/buttons); big number + small label + gradient accent; accenting a single headline word; fade-and-slide-up on every section. | [2] |
| E5 | Process: design plan first (4-6 named hex colors, type roles, layout with ASCII wireframes, principles), review it against the brief for generic defaults, revise, then build. "Spend your boldness in one place." "The brief's own words always win"; preserve an existing design system. One or two type families; lines under 80 characters. "Critique your own work as you build, taking screenshots to review if your environment supports it." | [2] |
| E6 | "When prompts are underspecified, models often fall back to high-frequency patterns from the training data." Define design system and constraints upfront, give references or a mood board, set hard rules (first viewport reads as one composition, avoid Inter/Roboto/Arial/system stacks, no flat single-color backgrounds, default no cards, two typefaces max, one accent, one primary CTA above the fold), define tokens (background, surface, primary text, muted text, accent) and type roles (display, headline, body, caption). | [3] |
| E7 | Without clear references "the UI might look generic". Give screenshots of multiple states and breakpoints, reuse the repo's design-system tokens and components, open the app in a real browser via Playwright, compare at several sizes, iterate on look, not just on whether it builds. | [4] |
| E8 | Agent browser self-inspection is point-in-time and non-deterministic: the agent checks what it thought to check (maybe desktop, not mobile). Deterministic visual diffs in CI complement it. | [9] |
| E9 | Giving the model design-system context (tokens, components) makes output match the brand. Design systems also keep teams from "shipping the same generic UIs cobbled together from the same pool of AI-generated parts"; only 32% of designers and developers trust AI output. | [6], [7] |
| E10 | Element-level selection (component, computed styles, props) plus a screenshot lets an agent edit running UI precisely. | [8] |
| E11 | UI review rules: visible `:focus-visible` focus, honor `prefers-reduced-motion`, animate `transform`/`opacity` only, never `transition: all`, `tabular-nums` for numeric columns, `text-wrap: balance`/`pretty` on headings, handle long content and empty states. | [5] |
| E12 | Text contrast ≥ 4.5:1 (large text ≥ 3:1); UI components and meaningful graphics ≥ 3:1 against adjacent colors. Non-essential motion can cause discomfort for people with vestibular disorders; `prefers-reduced-motion` exposes the user's setting. | [10], [11], [12] |
| E13 | Practitioner tells: purple/violet-to-indigo gradient, Inter, glass cards, centered everything with three feature cards, stock shadcn blocks, placeholder emoji/line icons. Suggests a "squint test". (Opinion.) | [13] |

### 4.2 Recommendations

| # | Rule | From |
|---|---|---|
| R1 | No code before a written direction brief with one named aesthetic direction. | E1, E6 |
| R2 | No build before a plan that passes critique against the brief and the generic-defaults list. | E5 |
| R3 | Every listed default is banned *as an unconsidered choice*; using one needs a reason tied to the brief. | E1, E3, E4, E13 |
| R4 | Tokens first; components consume tokens; existing systems win. | E2, E6, E9 |
| R5 | One dominant color + one sharp accent; one orchestrated motion moment; boldness spent in one place. | E2, E5 |
| R6 | Quality floor is non-negotiable; distinctive never excuses failing it. | E11, E12 |
| R7 | No acceptance without rendered screenshots at desktop and mobile, reviewed by the agent; say so explicitly if none could be taken. | E5, E7, E8 |
| R8 | For long-lived apps, add deterministic visual tests in CI rather than trusting agent self-inspection alone. | E8 |

## 5. Contracts

### 5.1 Visual direction brief first

Written before code, 5-10 lines:

| Field | Example |
|---|---|
| Subject | what the product is, in its own vocabulary |
| Audience | who uses it, where, on what device |
| Direction | one named aesthetic, e.g. "railway timetable", not "modern and clean" |
| References | links/screenshots, or real-world objects (a ticket, a lab report, a record sleeve) |
| Must / must not | user's own words verbatim; existing brand constraints |
| Bold move | the one place the design spends its boldness |

Ground the direction in the subject matter: borrow from the physical or cultural world the
product lives in.

### 5.2 Plan-then-critique

The child writes a compact plan before building:

- **Palette:** 4-6 named hex values with roles (web example: `--color-bg`,
  `--color-surface`, `--color-text`, `--color-text-muted`, `--color-accent`, optional
  `--color-rule`; native: the same roles in the platform's token layer), plus contrast
  ratios for each text/background pair.
- **Type:** families and roles (display, headline, body, caption/data), scale, weights.
- **Layout:** concept in one sentence + ASCII wireframe for each size class (web: desktop
  and mobile; desktop app: minimum and large window).
- **Motion:** the one orchestrated moment, and the reduced-motion fallback.
- **Unique:** what makes it this product and not any product; the bold move.

**Critique** (child first, orchestrator second): for each item in
[5.3](#53-anti-generic-rules), "present? if yes, does the brief justify it?" Then the
squint test: blur the wireframe; if it is centered hero + three equal boxes, revise.

### 5.3 Anti-generic rules

Banned unless the brief asks for it or gives a reason it serves the subject:

| Category | Default to avoid |
|---|---|
| Color | purple / violet / indigo gradients, esp. on white; the template's `--color-primary: #6366f1` ([_colors.scss](../../templates/web-app/src/design-system/tokens/_colors.scss)) kept by inertia; timid evenly spread palettes; flat single-color backgrounds with no atmosphere |
| Type | Inter, Roboto, Arial, `system-ui` / the OS system face with no stated reason ([_typography.scss](../../templates/web-app/src/design-system/tokens/_typography.scss) ships only sizes; pick families deliberately); Space Grotesk as the "not-Inter" reflex |
| Second-order clusters | cream + high-contrast serif + terracotta; near-black + acid green or vermilion; broadsheet hairline layout as costume |
| Layout | centered hero + three feature cards; identical rounded cards with the same soft shadow (SaaS-card kit); glass cards; big number + small label + gradient accent |
| Chrome | ALL-CAPS eyebrows above every heading; middle-dot meta strings; monospace data labels as decoration; arrows appended to buttons/links; one accented word in the headline; numbered markers on things that are not a sequence; placeholder emoji / generic line icons; stock component blocks unstyled |
| Motion | fade-and-slide-up on every section; scattered hover gimmicks |

Precedence: **the brief's own words win** (if it asks for a purple gradient, build a good
one) → **existing design system** → this list.

### 5.4 Typography, color, layout, motion

**Typography**
- One or two families with distinct roles (e.g. display + text). If two, make them clearly
  different, not two similar sans.
- Deliberate scale (e.g. 1.25 or 1.333 ratio) as tokens; few weights, used consistently.
- Body measure under 80 characters (aim 60-75); `text-wrap: balance` on headings,
  `pretty` on paragraphs; `font-variant-numeric: tabular-nums` in tables and figures.
- Web: load fonts with `font-display: swap` (on Next.js: `next/font`). Desktop/native:
  bundle the fonts with the app and respect the OS text-size setting. Define fallbacks.

**Color and surfaces**
- One dominant color sets the mood; one sharp accent marks the few things that matter
  (primary action, live state). Neutrals carry the rest.
- Surface hierarchy: background → surface → raised, distinguished by value, border or
  texture, not by shadow on everything. Add atmosphere (grain, subtle tonal shift,
  pattern drawn from the subject) instead of a flat fill.
- All colors are tokens (CSS variables on web; theme resources natively); no raw hex in
  components.
- Distinctive does not excuse contrast: check every pair (section 5.6).

**Layout, rhythm, density**
- Pick a grid and a spacing scale (tokens) and align to them; asymmetry on purpose.
- Clear hierarchy: one thing first per viewport or window. The first view reads as one
  composition.
- Desktop apps: follow the platform's window chrome, menu and shortcut conventions; spend
  distinctiveness inside the content, not by breaking expected controls.
- Density fits the audience: dashboards may be dense; marketing pages need air.
- Structural devices (rules, numbers, labels, columns) must encode real information.
- Default away from centered hero + three cards; justify cards when used.

**Motion**
- One orchestrated moment (e.g. a staggered load reveal or a meaningful state change)
  beats many small effects.
- Motion explains: state change, spatial relationship, feedback. No decoration loops.
- Animate cheap, compositor-friendly properties (web: `transform` and `opacity`; never
  `transition: all`).
- Gate non-essential motion on the user's reduce-motion setting (web:
  `@media (prefers-reduced-motion: no-preference)`; native: the OS setting per
  [1.1](#11-platform-equivalents)) or provide an instant/opacity-only fallback.

### 5.5 Design-token discipline

1. Define tokens (color roles, type families/scale, spacing, radius, motion durations/easing)
   before writing components.
2. Components consume tokens only. A new value needed twice becomes a token.
3. No one-off hardcoded colors, font sizes or shadows in components.
4. Native/desktop: one token layer in the platform's theme mechanism
   ([1.1](#11-platform-equivalents)); views read roles, never literals.
5. On the web-app stack: replace values in `src/design-system/tokens/*.scss` of the
   *generated app* (never the repo template), keep the variable names the components use,
   add new ones alongside.
6. Existing design system present (including a platform system the product has
   adopted): use its tokens and components; propose additions, do not fork it.

#### Selects, dropdowns and popovers

Always use a custom select, dropdown or popover for in-app choices and floating
panels. Reuse the repository’s existing components. If one is missing, build a
shared component from the same typography, spacing, borders, colors and focus
styles. Style the trigger and the open surface, including hover, focus, selected,
disabled and empty states. Avoid unstyled platform menus and default accent colors.

Preserve accessible names, values and selection state. Support keyboard navigation,
Enter to choose, Escape to dismiss, outside clicks and focus return. Keep long
lists scrollable and panels inside the window. Verify open and closed states at
the smallest and largest supported sizes. Keep OS-owned dialogs and menu bars
under platform control.

### 5.6 Quality floor

| Check | Bar |
|---|---|
| Text contrast | ≥ 4.5:1; large text (≥ 24px, or ≥ 18.66px bold) ≥ 3:1 |
| Non-text contrast | focus rings, input borders, icons that convey meaning ≥ 3:1 against adjacent colors |
| Focus | visible keyboard focus on every interactive element (web: `:focus-visible`; never `outline: none` without replacement) |
| Keyboard | everything reachable and operable; logical order |
| Responsive | web: works at 320px to 1440px+, no horizontal scroll; desktop: usable from the declared minimum window to maximized; comfortable touch targets on touch devices (44px recommended) |
| Reduced motion | the platform setting is honored |
| Text scaling | layout survives browser zoom 200% / the OS larger text sizes |
| Content | long strings, empty, loading and error states handled |
| Semantics | web: landmarks, headings in order, labels on inputs, alt text; native: accessibility labels/roles for the platform screen reader |

### 5.7 Rendered visual verification loop

Mandatory for any visible change:

1. Run the app (web: dev server or static build; desktop/native: the built app,
   simulator or emulator).
2. Render it for real (web: Playwright, T3 preview tools or a browser; others: see
   [1.1](#11-platform-equivalents)).
3. Screenshot every size class (web: ~1440px and ~390px; desktop: min, default and large
   window) and each key state, in light and dark if both exist.
4. Look at every screenshot. Critique against the plan, the brief and
   [5.3](#53-anti-generic-rules); run the squint test; check the quality floor.
5. Fix, re-screenshot, repeat until it matches the plan.
6. Hand back the final screenshots with paths.

No way to render and capture (no browser, window capture, simulator or emulator): say
"not visually verified" in the hand-back; never claim it. A successful build is not visual
verification.

## 6. Examples

Directions are illustrations; do not reuse them as defaults. Font names are examples of a
role, not picks to copy. Each works as a desktop or native theme too: the palette becomes
the token layer and the web layout notes map to window regions.

### 6.1 Editorial: "municipal annual report"

For a civic data site or long-form reports.

| Token | Hex | Role |
|---|---|---|
| bg | `#EEF0EB` | cool paper (not cream) |
| text | `#16201C` | ink, 14.6:1 |
| muted | `#4A5550` | captions, 6.8:1 |
| accent | `#1F4FD8` | cobalt for links and the one chart series that matters, 5.8:1 |
| rule | `#9AA39C` | column rules |

- **Type:** a sturdy text serif for headlines and body (e.g. Source Serif 4) + a plain
  grotesk for tables and captions (e.g. Public Sans), tabular figures.
- **Layout:** asymmetric 12-col grid; a wide reading column with a narrow margin column for
  footnotes and figures; tables are first-class, not cards.
- **Motion:** almost none; charts draw once on first scroll into view (transform-based),
  static under reduced motion.

### 6.2 Industrial / technical: "plant control panel"

For an ops dashboard or hardware product.

| Token | Hex | Role |
|---|---|---|
| bg | `#D9DAD4` | concrete grey |
| text | `#1B1C1E` | ink, 12.1:1 |
| muted | `#4B4D50` | secondary, 6.0:1 |
| accent | `#FF5A1F` | safety orange, **fill only** with ink text (5.5:1) |
| surface | `#C9CAC3` | recessed panels |

- Orange vs concrete is only 2.2:1, so orange elements carry a 1px ink edge to meet the
  3:1 non-text bar. Shows why plans must list contrast.
- **Type:** a condensed grotesk for display (e.g. Archivo, condensed widths) + a monospace
  *only* for live numeric readouts, with tabular-nums.
- **Layout:** dense panel grid with labeled zones like a control board; status encoded by
  position and shape as well as color.
- **Motion:** one moment: values tick to their reading on load; alarms pulse opacity only;
  reduced motion shows final values.

### 6.3 Warm analog / craft: "forest field guide"

For a small outdoor brand or a hobby community.

| Token | Hex | Role |
|---|---|---|
| bg | `#1E2B22` | deep forest (dominant) |
| surface | `#2A3A2F` | panels |
| text | `#EDE6D3` | bone, 11.8:1 |
| muted | `#A9B3A0` | lichen, 6.8:1 (5.5:1 on surface) |
| accent | `#D9A520` | mustard, 6.6:1, for the primary action and highlights |

- **Type:** a characterful display face with soft terminals (e.g. Bricolage Grotesque) + a
  readable book serif for body (e.g. Literata).
- **Layout:** specimen-plate pages: large illustration or photo with numbered callouts that
  point at real features; subtle paper grain over the dark green.
- **Motion:** callouts draw their leader lines in sequence on load; static under reduced
  motion.

### 6.4 Before / after: generic purple-gradient hero

Product: a tool that finds duplicate tracks in a DJ library.

**Before (generic):**

```
┌──────────────────────────────────────────┐
│   [indigo→violet gradient, white text]   │
│        ✨ AI-POWERED LIBRARY CLEANUP      │
│     Clean your music library *faster*    │
│      [ Get started → ]  [ Learn more ]   │
│  ┌────────┐  ┌────────┐  ┌────────┐      │
│  │ ⚡ Fast │  │ 🔒 Safe │  │ 🎯 Smart│      │
│  └────────┘  └────────┘  └────────┘      │
└──────────────────────────────────────────┘
Inter, #6366f1→#8b5cf6, rounded cards, fade-up on every section
```

Fails: purple gradient, Inter, ALL-CAPS eyebrow, accented headline word, arrow on button,
emoji icons, three identical cards, nothing about the subject.

**After ("record-sleeve back cover"):**

| Token | Hex | Role |
|---|---|---|
| bg | `#DDE3E6` | cool sleeve grey |
| text | `#0F2233` | navy ink, 12.5:1 |
| muted | `#4D5F6B` | 5.1:1 |
| accent | `#FF3D7F` | fluoro pink sticker; fill with navy text (4.8:1) + navy edge |

```
┌──────────────────────────────────────────┐
│ Your crate has 214 doubles.   ┌───────┐  │
│ Keep the best copy of each.   │ Scan  │  │ ← pink sticker CTA
│                               └───────┘  │
│ ── SIDE A ─────────────────────────────  │
│ 01 Artist – Title (Extended)   WAV  6:42 │
│ 02 Artist – Title (Extended)   MP3  6:41 │ ← struck through, "−1"
│ 03 Artist – Title              FLAC 4:10 │
└──────────────────────────────────────────┘
```

- **Type:** a heavy grotesk for the headline (not Inter, not Space Grotesk) + a
  sleeve-notes text face; tabular-nums in the tracklist.
- **Layout:** left-aligned; the hero *is* a real tracklist showing a duplicate being
  resolved, so the structure encodes the product. No cards.
- **Motion:** the one moment: on load the lower-quality duplicate row strikes through and
  collapses (transform/opacity). Reduced motion: shown already resolved.
- **Bold move:** the tracklist hero. Everything else stays quiet.

### 6.5 Ready-to-paste child brief

```md
## Front-end design contract (docs/specs/frontend-design.md)

Direction brief:
- Subject: <...>
- Audience: <...>
- Direction: <one named aesthetic>
- References: <links / objects>
- Must / must not (user's words): <...>
- Bold move: <one place>
- Existing design system: <paths> | none
- Platform: web | desktop (<framework>) | native (<platform>); size classes: <list>

Before building, return a design plan: 4-6 named hex tokens with contrast ratios, type
families + roles + scale, layout concept + ASCII wireframe per size class, the one
motion moment + reduced-motion fallback, and what makes it unique. Critique it against the
generic-defaults list (purple/indigo gradients, Inter/Roboto/Arial/system-ui, Space
Grotesk, cream+serif+terracotta, near-black+acid green, centered hero + three cards,
identical rounded cards, ALL-CAPS eyebrows, arrows on buttons, fade-up on every section).
The brief's words win; an existing design system wins over this list. Wait for approval.

Then build: tokens first (CSS variables on web; the platform theme layer natively),
components consume tokens only. Meet the quality floor: contrast 4.5:1 text / 3:1 UI,
visible keyboard focus, keyboard operable, every size class, OS/browser reduce-motion and
text-size settings, empty/long/error states.

Use custom selects, dropdowns and popovers styled to match the repository. Test keyboard
operation, dismissal, focus return and open states near window edges.

Verify visually: run the app, screenshot each size class (web: ~1440 and ~390; desktop:
min, default, large window) plus key states, look at them, critique, fix, repeat. Hand
back: final plan, screenshot paths, section 7 checklist with pass/fail/n.a., token
locations, and anything not verified. If you cannot render and capture it, say "not
visually verified".
```

## 7. Acceptance checklist

The orchestrator accepts UI work only when every item passes or is justified n.a.

- [ ] Direction brief existed before code, with one named direction.
- [ ] Design plan delivered and critiqued before build; final plan matches the result.
- [ ] Brief's explicit words honored; existing design system preserved.
- [ ] No item from [5.3](#53-anti-generic-rules) present without a stated reason.
- [ ] Squint test: the page is not centered hero + three equal boxes.
- [ ] One or two type families with clear roles; not an unconsidered default; body measure
      under 80 characters.
- [ ] Palette has a dominant color and one sharp accent; tokens in one layer (CSS
      variables or the platform theme); no hardcoded colors in components.
- [ ] In-app selects, dropdowns and popovers use shared custom controls. Verify the
      trigger and open panel, keyboard behavior and viewport edges.
- [ ] One orchestrated motion moment at most; cheap properties (web: `transform`/`opacity`);
      the reduce-motion setting honored.
- [ ] Contrast: text ≥ 4.5:1 (large ≥ 3:1), UI/graphics ≥ 3:1; ratios listed.
- [ ] Visible keyboard focus on all interactive elements; keyboard operable; larger
      text sizes survive.
- [ ] Works at every size class from [1.1](#11-platform-equivalents); long content, empty,
      loading and error states handled.
- [ ] Rendered screenshots at every size class (and key states) attached and reviewed, or
      "not visually verified" stated.
- [ ] Project checks pass (on web-app: `npm test`, component tests per
      [web-app](../../skills/web-app/SKILL.md); elsewhere, the project's own test command).

## 8. Open questions and assumptions

- **Assumption:** the T3 orchestrator can paste spec sections into child briefs; this is a
  doc, not an installed skill, so children outside this repo only see what is pasted.
  [AGENTS.md](../../AGENTS.md) routes UI work here for agents inside this repo.
- **Open:** should this become a skill (or be folded into `web-app`) so installs carry it?
  Kept as a doc for now per scope.
- **Open:** should the [web-app template](../../templates/web-app/src/design-system/tokens/_colors.scss)
  stop shipping indigo `#6366f1` and `system-ui` so new apps cannot inherit them by
  inertia? Out of scope here.
- **Open:** deterministic visual regression in CI (R8): which tool, and for which apps
  (web and desktop may need different tools).
- **Assumption:** the desktop/native mappings in [1.1](#11-platform-equivalents) are
  unsourced analogies; add platform sources (e.g. Apple HIG, Material, Fluent) to the
  evidence if this spec is used heavily for native work.
- **Open:** which desktop stack the current desktop app uses; pick its token layer and
  capture method before the first brief.
- **Assumption:** the default-cluster list ages fast (E3); revisit it when outputs start
  converging on a new look.
- **Evidence limits:** the vendor sources report qualitative examples, not measured
  outcomes; recommendations are working rules.

## 9. Sources

1. Anthropic, "Improving frontend design through Skills" - https://claude.com/resources/articles/improving-frontend-design-through-skills
2. Anthropic, frontend-design skill (SKILL.md) - https://github.com/anthropics/skills/blob/main/skills/frontend-design/SKILL.md
3. OpenAI, "Designing delightful frontends with GPT-5.4" (2026-03-20) - https://developers.openai.com/blog/designing-delightful-frontends-with-gpt-5-4
4. OpenAI Codex use case, "Build responsive front-end designs" - https://developers.openai.com/codex/use-cases/frontend-designs
5. Vercel, Web Interface Guidelines (agent command) - https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md ; announcement: https://vercel.com/changelog/web-interface-guidelines-now-available-as-an-agent-command
6. v0 Docs, "Design systems" - https://v0.app/docs/design-systems
7. Figma, "Design systems and AI: Why MCP servers are the unlock" (2025-08-06) - https://www.figma.com/blog/design-systems-ai-mcp/
8. Cursor, "Direct agents with visual prompts in Design Mode" (2026-06-05) - https://cursor.com/blog/design-mode
9. Argos, "Playwright MCP and visual testing" - https://argos-ci.com/blog/playwright-mcp-visual-testing
10. W3C, WCAG 2.2 Understanding SC 1.4.3 Contrast (Minimum) - https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html
11. W3C, WCAG 2.2 Understanding SC 1.4.11 Non-text Contrast - https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html
12. MDN, `prefers-reduced-motion` - https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion
13. Joshua Snoddy, "Why Do AI-Generated Websites All Look the Same?" (2026-07-13, practitioner opinion) - https://www.joshuasnoddy.com/blog/why-ai-websites-look-the-same/
