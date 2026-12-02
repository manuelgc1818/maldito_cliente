---
name: web-accessibility
description: Use when building or reviewing forms, navigation, dialogs, and interactive React UI for keyboard access, semantic HTML, focus, labels, errors, and contrast.
---

# Web Accessibility

1. Use native semantic elements before ARIA roles.
2. Every form control needs a visible label and an associated accessible error message.
3. Make validation errors discoverable through `aria-describedby` and `aria-invalid`.
4. Ensure all actions work with keyboard navigation and retain a visible focus indicator.
5. Respect `prefers-reduced-motion` and verify responsive layouts.
6. Use browser automation to check keyboard navigation and document the result.
