# UX Copywriting Guide

Load this file when authoring or reviewing CTAs, headings, labels, error messages, empty states, toasts, confirmations, or onboarding copy. Always write user-facing copy in the application's active UI language.

---

## 1. Core Principles

1. **User's mental model, not system internals:** Name things by what the person achieves, not how the backend works (`Notification preferences`, not `Webhook configuration`).
2. **Active, specific verbs:** A CTA states the exact outcome of clicking it. Avoid vague `Submit`, `OK`, `Continue`, `Yes`.
3. **End-to-end vocabulary consistency:** Keep the exact same verb across trigger → dialog → confirmation toast (`Publish` → `"Publish this guide?"` → `"Published"`).
4. **One job per string:** Cut filler, exclamation-mark cheerleading, and redundant subtitles that just rephrase the heading above them.
5. **Sentence case by default:** Prefer `Account settings` over `ACCOUNT SETTINGS` or `Account Settings`.
6. **Errors direct, never apologize:** Avoid `"Sorry, an unexpected error occurred."` State what failed in plain language and give the exact recovery step.
7. **Empty states invite action:** Explain what will live here and offer one clear next step.

---

## 2. Before → After Reference

### CTAs & Buttons
| ❌ Generic / Weak | ✅ Clear & Specific |
| :--- | :--- |
| Submit | Save changes |
| Continue | Continue to payment |
| OK | Got it / Close |
| Add | Invite member |
| Delete → Yes | Delete project |

### Action → Feedback Consistency
| Trigger Button | Pending Label | Success Toast |
| :--- | :--- | :--- |
| `Publish` | `Publishing…` | `Published` |
| `Copy link` | — | `Link copied` |
| `Archive` | `Archiving…` | `Archived` (+ `Undo`) |

### Error Messages (What happened + How to fix)
| ❌ Vague / Apologetic | ✅ Actionable |
| :--- | :--- |
| Something went wrong, please try again. | Upload failed. Choose a PDF or PNG under 10 MB and try again. |
| Invalid input. | Enter a valid email address (e.g. name@company.com). |
| Unauthorized (403). | Only workspace admins can edit billing settings. |

### Empty States (Context + Next Action)
| ❌ Dead End | ✅ Helpful Empty State |
| :--- | :--- |
| No data found. | **No projects yet**<br>Create your first project to start collaborating with your team.<br>`[Create project]` |
| No results. | **No results for "`<query>`"**<br>Check the spelling or clear active filters.<br>`[Clear filters]` |

### Destructive Confirmations
- **Title:** Name the exact object (`Delete "Marketing Q4"?`)
- **Body:** State what happens and whether it is irreversible (`This permanently deletes the project and its 14 tasks. This cannot be undone.`)
- **Buttons:** Secondary `Cancel` + Destructive `Delete project` (never `Yes`).

---

## 3. Localization & Typography Details
- **Consistent address register:** In languages with informal/formal pronouns (e.g., Turkish `sen`/`siz`, German `du`/`Sie`), match the repository's existing register and never mix both on the same screen.
- **Avoid robotic literal translations:** Prefer natural native phrasing over word-for-word English translations (e.g., avoid `"Successfully saved!"` — just `"Saved"`).
- **Proper ellipsis character:** Use `…` (`Saving…`) instead of three dots `...` when polishing UI strings.
