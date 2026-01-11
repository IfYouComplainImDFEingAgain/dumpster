# Theming System

## Overview

The theming system uses CSS custom properties (variables) for all colors, spacing, and visual properties. The base (light) theme defines all tokens in `var.scss`, and child themes (like dark mode in `dark-mode.scss`) override token values.

**Key Principle**: Components reference tokens via `var(--token-name)`. Theme switching works by overriding token values only.

## Current Architecture

```
resources/css/
├── main.scss           # Entry point - imports all modules
├── var.scss            # Design tokens (CSS custom properties)
├── dark-mode.scss      # Dark theme token overrides
├── _variables.scss     # SCSS variables (build-time constants)
│
├── generic.scss        # Base resets and globals
├── layout.scss         # Page layout, containers, grid
├── nav.scss            # Navigation components
│
├── form.scss           # Forms, inputs, buttons, BBCode toolbar
├── modal.scss          # Modal dialogs
├── struct.scss         # Structural components (forums, threads, cards, activity)
├── thread.scss         # Thread and post styling
├── chat.scss           # Chat room interface
├── users.scss          # User profiles, followers, member lists
├── admin.scss          # Admin panel (dashboard, tables, settings, etc.)
├── notifications.scss  # Notification components
├── wysiwyg.scss        # WYSIWYG editor
├── unfurl.scss         # Link unfurl/preview cards
├── _highlight.scss     # Syntax highlighting for code blocks
│
└── vendor/             # Third-party CSS
```

## Design Tokens

All tokens are defined in `var.scss` as CSS custom properties on `:root`.

### Token Categories

| Category | Examples |
|----------|----------|
| **Backgrounds** | `--bg-primary`, `--bg-secondary`, `--bg-tertiary`, `--bg-hover`, `--bg-active` |
| **Text** | `--text-primary`, `--text-secondary`, `--text-muted`, `--text-hint` |
| **Borders** | `--border-primary`, `--border-light`, `--border-hover` |
| **Links** | `--link-color`, `--link-hover`, `--link-visited` |
| **Status** | `--success-*`, `--danger-*`, `--warning-*`, `--info-*` |
| **Inputs** | `--input-bg`, `--input-border`, `--input-focus-border` |
| **Shadows** | `--shadow-sm`, `--shadow-md`, `--shadow-focus` |
| **Layout** | `--container-max`, `--nav-height`, `--sidebar-width` |

### Using Tokens in Components

```scss
// CORRECT - Use tokens via var()
.card {
    background: var(--bg-primary);
    border: 1px solid var(--border-primary);
    color: var(--text-primary);

    &:hover {
        background: var(--bg-hover);
    }
}

// WRONG - Don't hardcode colors
.card {
    background: #ffffff;  // DON'T DO THIS
    border: 1px solid #dee2e6;  // DON'T DO THIS
}
```

## Dark Mode

Dark mode is implemented in `dark-mode.scss` using the `html.dark` selector. It overrides token values:

```scss
html.dark {
    // Override surface colors
    --bg-primary: #1a1a1b;
    --bg-secondary: #242526;
    --bg-tertiary: #2d2d2e;

    // Override text colors
    --text-primary: #e4e6eb;
    --text-secondary: #b0b3b8;

    // Override border colors
    --border-primary: #3a3b3c;
    --border-light: #2d2e2f;

    // etc.
}
```

### Theme Toggle

The theme is controlled by:
1. `html.dark` class on the root element
2. User preference stored in settings
3. Auto mode respects `prefers-color-scheme`

JavaScript handles the toggle and persistence (see `resources/js/theme.js`).

### Preventing FOUC

A small inline script in `public.html` reads the theme preference before CSS loads:

```html
<script>
    const theme = localStorage.getItem('theme');
    if (theme === 'dark' || (theme === 'auto' &&
        window.matchMedia('(prefers-color-scheme: dark)').matches)) {
        document.documentElement.classList.add('dark');
    }
</script>
```

## Creating a New Theme

1. Create a new SCSS file (e.g., `high-contrast.scss`)
2. Override tokens using a selector (e.g., `html.high-contrast`)
3. Import in `main.scss`
4. Add toggle logic in JavaScript

Example:

```scss
// high-contrast.scss
html.high-contrast {
    --bg-primary: #000000;
    --text-primary: #ffffff;
    --border-primary: #ffffff;
    --link-color: #ffff00;
    // Override all necessary tokens
}
```

## Module Responsibilities

| Module | Purpose |
|--------|---------|
| `var.scss` | All design tokens (light theme defaults) |
| `dark-mode.scss` | Dark theme token overrides |
| `generic.scss` | CSS reset, base element styles |
| `layout.scss` | Page structure, containers, responsive grid |
| `form.scss` | Form controls, buttons, toolbar |
| `struct.scss` | Forums, threads, cards, activity feeds, badges, alerts |
| `thread.scss` | Thread view, posts, reactions, author info |
| `admin.scss` | Admin panel (dashboard, tables, settings, mass actions) |
| `users.scss` | User profiles, member lists, followers |
| `notifications.scss` | Notification list and items |
| `modal.scss` | Modal dialogs and overlays |
| `chat.scss` | Chat room interface |
| `wysiwyg.scss` | Rich text editor |

## Import Order in main.scss

```scss
@use 'var';           // 1. Design tokens first
@use 'generic';       // 2. Base styles
@use 'layout';        // 3. Layout framework
@use 'nav';           // 4. Navigation
@use 'chat';          // 5. Components (alphabetical)
@use 'thread';
@use 'form';
@use 'modal';
@use 'struct';
@use 'users';
@use 'admin';
@use 'highlight';
@use 'unfurl';
@use 'notifications';
@use 'wysiwyg';
@use 'dark-mode';     // 6. Theme overrides LAST
```

The dark-mode import must come last so its token overrides take precedence.

## Best Practices

### Do
- Use semantic token names (`--bg-primary` not `--white`)
- Reference tokens via `var(--token-name)`
- Add new tokens to `var.scss` when needed
- Override tokens in theme files only
- Test both light and dark modes

### Don't
- Hardcode colors in component files
- Add `html.dark` selectors to component files
- Create one-off tokens for single components
- Mix theme logic with component logic

## Accessibility

- Focus states use `--shadow-focus` token
- Reduced motion is respected via `prefers-reduced-motion`
- Color contrast meets WCAG AA at token level
- `:focus-visible` used for keyboard navigation

## Build

```bash
npm run build  # or npx webpack
```

Output: `public/assets/style.css`
