# NIDE Roadmap

This document records the long-term direction of NIDE so contributors can see
where the project is going and why. It is a living document, not a promise of
dates. Update it when scope or priorities change.

Last updated: 2026-11-18

## Vision

NIDE starts as a small, readable wlroots compositor and grows into a simple,
hackable desktop environment:

- easy for contributors to understand and modify,
- a first-class shell (`nide-shell`) built on standard Wayland protocols,
- a small application toolkit (`libnide-ui`) that makes native NIDE
  applications easy to build,
- built-in settings and desktop services once the environment is ready.

The goal is not to reproduce KDE. Prefer a small number of clear layers and
standard protocols over a large framework. The project should stay approachable
for a developer who wants to add or change one feature.

The recursive name still stands until the environment is complete: NIDE is not
a full desktop environment yet.

## Principles

1. **Standard protocols first.** Use Wayland, wlroots, XDG, and freedesktop
   standards before inventing NIDE-specific protocols.
2. **One responsibility per binary.** The compositor, shell, settings app, and
   toolkit are separate programs with clear boundaries.
3. **Build real applications before extracting a toolkit.** A public API must
   be derived from at least two working applications, not designed upfront.
4. **No custom UI library until it is justified.** Use Cairo, Pango, and
   existing toolkits where they fit. A NIDE toolkit is a later milestone.
5. **Keep the compositor core small.** Shell features and desktop services
   belong in separate processes wherever practical.
6. **A crash in the shell must not take down the compositor.** Separate
   processes are preferred for panels, notifications, and settings.
7. **Documentation, comments, and user-facing text are English.**

## Architecture

```text
nide             Wayland compositor (windows, input, outputs, focus)
nide-shell       Panel and desktop shell (layer-shell client)
nide-settings    Settings application
libnide-ui       Client-side toolkit for NIDE applications (later)
common/          Small shared source files compiled into multiple binaries,
                 not a public library
```

The compositor stays responsible for window management and the built-in
launcher. The shell is an external Wayland client. Applications remain normal
Wayland clients and should run on other compositors whenever they only use
standard protocols.

## Milestones

### 0.5.0 - Breaking Limitations

Theme: remove the "no panel" limitation and prove that NIDE can host a real
desktop shell.

**Protocol foundation**

- Implement `wlr-layer-shell`: background, bottom, top, and overlay layers;
  anchors, margins, exclusive zones, and keyboard interactivity.
- Track a per-output usable area after exclusive zones are applied.
- Implement `wlr-foreign-toplevel-management`: titles, app IDs, activation,
  and close requests.
- Implement `xdg-activation` for focus requests from shell clients.
- Restructure the scene graph into explicit layer trees so raising a window
  can never cover a panel.

**Geometry**

- Maximize, snap, new-window placement, and the launcher respect the usable
  area.
- Fullscreen still fills the entire output. Top and bottom layer surfaces are
  hidden while a fullscreen window is active.
- Recompute maximized and snapped geometry when a panel changes its exclusive
  zone.

**Input**

- Pointer events reach layer surfaces.
- Clicking a panel does not clear keyboard focus from the active window.
- Keyboard focus moves to a layer surface only when it requests keyboard
  interactivity.

**`nide-shell` MVP (preview)**

- Standalone Wayland client using `wl_shm` and Cairo, without GTK or Qt.
- Top or bottom bar with a clock, text-only window pills, and a launcher
  button. No tray, tooltips, or popups yet.
- Clicking a pill focuses its window; middle or right click closes it.
- The launcher button asks the compositor to open its built-in launcher over a
  small Unix socket control channel (`nide msg launcher`).
- `--launcher-command` lets the panel work on compositors other than NIDE.
- Keyboard interactivity is `NONE` for the MVP panel.

**Control channel**

- Line-based Unix socket in `$XDG_RUNTIME_DIR`, readable only by the user.
- Commands initially: `launcher`, `close-focused`, `quit`.
- `nide msg COMMAND` connects to the running instance without starting a new
  compositor.

**Exit criteria**

- A standard layer-shell client such as Waybar can run on NIDE.
- A top or bottom bar with an exclusive zone does not overlap maximized or
  snapped windows.
- Fullscreen windows cover the output and hide top/bottom bars.
- Clicking the panel does not defocus the active application.
- Window pills focus and close windows correctly.
- The launcher opens from the panel through the control channel.
- Existing launcher, maximize, fullscreen, snap, and drag tests still pass.

**Explicit non-goals for 0.5.0**

- Tray, StatusNotifierItem, and layer-shell popups.
- Icons inside `nide-shell` window pills.
- Notifications, lock screen, and portals.
- XWayland.
- `libnide-ui`.
- Multi-output position and scale configuration.

### 0.6.0 - Desktop Services

Theme: make NIDE behave like an environment rather than a compositor with a
bar.

- Notification service (or first-class support for an existing daemon).
- Session lock and idle management using standard protocols.
- `xdg-desktop-portal` backend for screenshots, file dialogs, and related
  desktop integration.
- `nide-settings` v1: keybindings, maximize margin, launcher options, output
  layout, shell appearance, and session settings.
- Multi-output configuration.
- Theming and icon configuration shared by NIDE and `nide-shell`.
- Evaluate XWayland here or defer it to 0.7.0.
- Expand `nide-shell` modules only after the MVP is stable.

**Exit criteria**

- Settings changes are written safely to configuration files and applied
  without restarting the session.
- Notifications can be displayed and dismissed.
- The session can be locked and unlocked.
- A file picker works through a portal.
- Multi-output layout is usable and documented.

### 0.7.0 - SDK

Theme: make native NIDE applications practical.

- `libnide-ui` preview built on Wayland and Cairo.
- Initial widgets: window with menu bar, buttons, labels, entries, lists,
  dialogs, and basic layout.
- No new compositor protocols required for ordinary applications.
- API documentation and small example applications.
- Migrate `nide-settings` to `libnide-ui` only when the toolkit covers its
  needs; otherwise keep the existing implementation.
- Share icon and theme lookup through ordinary source files, not a public
  library.

**Exit criteria**

- At least two in-house applications use `libnide-ui`.
- The toolkit API is documented and has examples.
- Applications using only standard protocols still run on other compositors.
- Accessibility and IME limitations are documented honestly.

### 1.0.0 - Desktop Environment

Theme: a coherent, documented environment with stable interfaces.

- Shell, settings, notifications, portals, session lock, and multi-output are
  integrated and documented.
- `libnide-ui` has a stable API and a migration policy.
- The launcher, shell, and settings behave consistently.
- Release notes clearly state which standards and protocols are supported.

NIDE should only call itself a full desktop environment when these pieces are
present. Until then, use wording such as "compositor", "compositor and shell",
or "desktop environment preview".

## Technical Watchpoints

These are the parts most likely to cause regressions or scope creep.

- **Scene z-order.** Toplevels must be raised only inside the toplevel tree.
  Layer trees must remain above normal windows.
- **Keyboard focus.** A click on a panel must not implicitly clear focus from
  the active application. Layer surfaces should receive focus only when their
  keyboard-interactivity mode requires it.
- **Exclusive-zone feedback.** Changing a panel's exclusive zone can change
  maximized and snapped geometry. Recompute geometry idempotently and avoid
  layout loops.
- **Fullscreen semantics.** Fullscreen covers the full output; top and bottom
  bars are hidden while it is active.
- **Layer-shell popups.** Needed for tray menus and some tooltips. Treat as a
  follow-up feature rather than part of the MVP.
- **Panel scope.** The shell MVP is a clock, window pills, and a launcher
  button. Tray, battery, audio, network, and notification widgets are later.
- **Toolkit scope.** A Win32-like toolkit is a multi-year effort. Do not start
  it before the shell and settings application exist. Build only what real
  applications need.

## Open Decisions

- Whether `nide-settings` v1 uses GTK4/libadwaita or a smaller Cairo-based
  implementation.
- Whether `nide-shell` configuration uses command-line flags first, then a Lua
  file, or a separate configuration format.
- Exact timing of XWayland: 0.6.0 or 0.7.0.
- Whether the built-in launcher eventually moves into `nide-shell` or remains
  a compositor overlay. Keeping it in the compositor is the current default.
- How much accessibility and input-method support `libnide-ui` must provide
  before it leaves preview status.

## Testing Strategy

- Nested labwc sessions validate `nide-shell` against another layer-shell
  compositor.
- Nested NIDE sessions validate layer-shell, usable areas, input focus, and
  regressions in maximize, snap, fullscreen, drag, and the launcher.
- A minimal layer-shell test client or Waybar validates the protocol before
  `nide-shell` is built.
- Screenshots and input injection remain the primary visual test method.
- Run `make -B` and `./nide --check -c config/config.lua` for every change.

## Relationship to Existing Documents

- [`README.md`](README.md) - current features and usage.
- [`docs/manual.md`](docs/manual.md) - complete user guide.
- [`CHANGELOG.md`](CHANGELOG.md) - released changes.

This roadmap describes intent. Features should not be documented as available
until they are implemented and tested.
