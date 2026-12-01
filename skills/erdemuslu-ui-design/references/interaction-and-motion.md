# Interaction, Micro-UX & Motion Craft

Load this file when designing or polishing forms, lists/tables, dialogs, navigation, interactive states, or animations.

---

## 1. High-Signal Micro-UX Rules (React + Tailwind)

### Overflow & Content Resilience
- **Flex/Grid truncation:** Always add `min-w-0` on flex/grid children that contain `truncate` or `line-clamp-*` text—otherwise long emails, URLs, or Turkish compound words blow out the container.
- **Turkish copy length:** Turkish UI labels are typically 15–25% longer than English. Avoid rigid narrow pixel widths (`w-[120px]`) on buttons, tabs, and badges; use `min-w-*` + `px-*` + `whitespace-nowrap` where appropriate and verify mobile wrapping (`375px`).
- **Long lists & tables:** Wrap data tables in `overflow-x-auto` or collapse gracefully into mobile rows; never let the whole page scroll horizontally (`overflow-x`).

### Forms & Inputs
- **Semantic input attributes:** Always set accurate `type` (`email`, `tel`, `url`, `search`, `number`), `inputMode`, and `autoComplete` (`email`, `current-password`, `new-password`, `one-time-code`).
- **Never block paste:** Never prevent `onPaste` on password, OTP, email, or card fields.
- **Clickable labels & hit targets:** Pair every input with `<label htmlFor>` (or wrap checkbox/radio inside `<label>`). Keep interactive touch targets ≥ `36px–44px` (`h-9`–`h-11` on mobile).
- **Validation timing:** Validate on blur or submit first; once a field has an error, clear/revalidate eagerly as the user fixes it. Never yell red errors on the very first keystroke.
- **Submit feedback:** Disable the submit button during pending async requests (`disabled={isPending}`, `aria-busy={isPending}`), show an inline spinner, and keep button width stable so the layout doesn't jump.

### Navigation, URL State & Destructive Guards
- **Links vs Buttons:** Anything that navigates to a URL must be `<Link>` / `<a href>` (so `Cmd+Click`, middle-click, and open-in-new-tab work natively). Actions that mutate state or open UI controls must be `<button type="button">`.
- **URL as UI state:** Sync shareable filters, search queries, active tabs, sort order, and pagination with URL search params so refresh and link-sharing preserve state.
- **Destructive action safety:** Separate destructive buttons visually from primary actions and require either a verb-specific confirmation dialog (*"Projeyi sil"*) or an immediate **Undo** toast for reversible deletes.
- **Right container for the task:**
  - Quick choice / small settings → Popover or Dropdown
  - Editing a record while referencing the list behind it → Slide-over Sheet / Drawer
  - Inline rename or toggle → Direct inline edit
  - High-stakes interruption or multi-step commitment → Modal Dialog

### Visual State Completeness
Every data-driven component must intentionally design:
1. **Loading:** Skeleton matching the final element's exact geometry (`h-*`, `rounded-*`, `aspect-*`)—avoid generic centered spinners for full sections.
2. **Empty:** Clear explanation + single actionable button (never a blank white box or bare `"Veri yok"`).
3. **Error:** Inline alert near the failed surface with what went wrong and a working **Tekrar dene / Retry** action.
4. **Optimistic / Feedback:** Immediate visual confirmation (state flip, subtle toast) matching the button's verb.

---

## 2. Motion Restraint & Performance

### Core Motion Rules
- **Motion answers action or draws one focus:** Motion confirming user input (drawer open, tab indicator slide, accordion expand, toast entry) builds clarity. Scattered fade-and-slide-up animations on every scroll section read as AI-generated noise.
- **One authored moment:** On `Persuade` / `Experience` surfaces, design at most **one** cohesive entrance or signature interactive moment. On `Operate` / `Read` surfaces, stick to crisp functional transitions (`Hareket 1–2`).
- **Compositor-only properties:** Animate `transform`, `opacity`, and (sparingly) `clip-path`. Never animate `width`, `height`, `top`, `left`, `margin`, or `padding` (causes layout thrashing).

### Timing & Easing Defaults
- **Micro-feedback (hover, focus, toggle, press):** `120–180ms`, `ease-out`.
- **UI reveals (dropdown, tooltip, popover, tab indicator):** `160–220ms`, `cubic-bezier(0.16, 1, 0.3, 1)` (snappy exponential ease-out).
- **Large surfaces (modal, drawer, sheet):** `220–300ms` enter, `150–200ms` exit (exits should feel slightly quicker than entrances).
- **Reduced motion (mandatory):** Always respect user preference via Tailwind `motion-reduce:transition-none motion-reduce:animate-none` (or Motion's `<MotionConfig reducedMotion="user">`).
- **Start visible when non-critical:** Never leave core above-the-fold content stuck at `opacity: 0` waiting for JS hydration.

### React / Tailwind / Motion Snippets
```tsx
// Clean interactive press + focus + reduced motion
<button
  type="button"
  className="inline-flex h-9 items-center justify-center rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground transition-colors duration-150 hover:bg-primary/90 active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:pointer-events-none disabled:opacity-50 motion-reduce:transition-none motion-reduce:active:scale-100"
>
  Save changes
</button>
```
