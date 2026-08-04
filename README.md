[README.md](https://github.com/user-attachments/files/30719733/README.md)
[README.md](https://github.com/user-attachments/files/30582529/README.md)
[README.md](https://github.com/user-attachments/files/30501875/README.md)
# ox_lib — NODE7 RedM Frontier Edition

RedM-focused ox_lib rebuild for the NODE7 Framework. The resource name and normal ox_lib APIs remain compatible with existing resources.

## Fixed in 3.32.3-node7-redm.5

- Rebuilt the context menu as a Red Dead county-services ledger with leather, brass, parchment, numbered entries, metadata, status labels and segmented progress bars.
- Added a JSON-safe NUI transport. Lua callbacks such as `onSelect`, `onExit`, radial callbacks and menu callbacks stay in Lua and are stripped only from the Chromium payload.# ox_lib — NODE7 RedM Frontier Edition

RedM-focused ox_lib rebuild for # ox_lib — NODE7 RedM Framework Edition

Strict RedM build of ox_lib for the NODE7 framework. The resource remains named `ox_lib` and preserves normal ox_lib interface APIs.

## Interface

The context menu, standard menu, text UI, progress bar, input dialog, alert dialog, and notifications use one stable charselect-inspired leather/parchment style at the middle-right of the screen. Decorative entrance animations and the animated progress horse were removed.

Input `select` and `multi-select` rows use button choices rather than browser dropdown menus. Typed text uses bright readable colors, a visible caret, validation feedback, and completion check marks.

## RedM-only runtime

- Manifest targets `rdr3` only.
- RedM control hashes are used directly.
- Non-RedM runtime modules and development-only tools are removed.
- NODE7 core detection is event-driven and optional, allowing ox_lib to start before `node7-core`.
- NUI payloads are JSON-safe while Lua callbacks remain in Lua.
- Production package contains no test commands or test ACE permissions.

## Startup order

```cfg
ensure ox_lib
ensure node7-core
```

## NODE7 bridge

```lua
local ready = lib.node7.isReady()
local core = lib.node7.getCoreObject()
```

```lua
local ready = exports.ox_lib:IsNode7CoreReady()
local core = exports.ox_lib:GetNode7CoreObject()
```

Replace the previous `ox_lib` folder completely.
the NODE7 Framework. The resource name and normal ox_lib APIs remain compatible with existing resources.

## Fixed in 3.32.3-node7-redm.8

- Rebuilt the context menu as a Red Dead county-services ledger with leather, brass, parchment, numbered entries, metadata, status labels and segmented progress bars.

- Replaced unsupported browser dropdowns with RedM-safe button choice lists for `select` and `multi-select` input rows.
- Preserved `lib.inputDialog` return values, so existing resources still receive strings or arrays exactly like normal ox_lib.
- Removed bundled web font files and switched to system serif fonts to reduce package size and avoid extra NUI file loads.
- Added a JSON-safe NUI transport. Lua callbacks such as `onSelect`, `onExit`, radial callbacks and menu callbacks stay in Lua and are stripped only from the Chromium payload.
- Fixed `type 'function' is not supported by JSON` for context menus, radial menus and other NUI interfaces.
- Added the optional `lib.node7` bridge plus `IsNode7CoreReady` and `GetNode7CoreObject` exports.
- Kept the full transparent NUI surface with no full-screen black background or blur.
- Preserved the NODE7 ACE-gated test suite and recipe package.

## Startup order

```cfg
ensure node7-console-brand
exec @ox_lib/permissions.cfg
ensure ox_lib
ensure node7-core
```

Do not duplicate the same ox_lib ACE rules in `server.cfg` and `permissions.cfg`.

## NODE7 core bridge

Resources loading `@ox_lib/init.lua` can use:

```lua
local ready = lib.node7.isReady()
local core = lib.node7.getCoreObject()
```

Resource exports:

```lua
local ready = exports.ox_lib:IsNode7CoreReady()
local core = exports.ox_lib:GetNode7CoreObject()
```

`ox_lib` does not depend on `node7-core`; it starts first and detects the core when available.

## Test commands

```text
/oxtest help
/oxtest notify
/oxtest textui
/oxtest progress
/oxtest circle
/oxtest alert
/oxtest input
/oxtest context
/oxtest menu
/oxtest radial
/oxtest skill
/oxtest all
```

Direct aliases include `/oxtestcontext`, `/oxtestmenu`, `/oxtestradial`, and `/oxtestall`.

Permission object: `node7.oxlib.test`.

## NODE7 RedM interface defaults

- Radial key: **U** (`0xD8F73058`)
- Context menu: original uploaded placement (`top: 15%; right: 25%`)
- Input dialog: centered
- Notifications: original API positions, defaulting to top-right
- Progress: one left-side circular display for both progress APIs

## Optimized NODE7 runtime package

This release keeps the complete ox_lib API and NODE7 RedM interface while reducing package overhead:

- English runtime locale with automatic English fallback.
- No bundled font files; the interface uses native/system fonts for faster RedM NUI loading.
- SVG, CSS, and JavaScript UI assets embedded into one NUI document.
- Dropdown/select rows render as lightweight button choice lists instead of unsupported browser dropdowns.
- NODE7 client/server additions consolidated into one side-aware Lua runtime.
- Event-driven node7-core bridge with no permanent polling loop.
- Explicit NUI/font/locale manifest entries instead of broad web/locales globs.
- Full recipe, ACE permissions, license, README, and GitHub validation files retained.

The optimized archive remains installed as `ox_lib`; replace the previous folder completely.

- Fixed `type 'function' is not supported by JSON` for context menus, radial menus and other NUI interfaces.
- Added the optional `lib.node7` bridge plus `IsNode7CoreReady` and `GetNode7CoreObject` exports.
- Kept the full transparent NUI surface with no full-screen black background or blur.
- Preserved the NODE7 ACE-gated test suite and recipe package.

## Startup order

```cfg
ensure node7-console-brand
exec @ox_lib/permissions.cfg
ensure ox_lib
ensure node7-core
```

Do not duplicate the same ox_lib ACE rules in `server.cfg` and `permissions.cfg`.

## NODE7 core bridge

Resources loading `@ox_lib/init.lua` can use:

```lua
local ready = lib.node7.isReady()
local core = lib.node7.getCoreObject()
```

Resource exports:

```lua
local ready = exports.ox_lib:IsNode7CoreReady()
local core = exports.ox_lib:GetNode7CoreObject()
```

`ox_lib` does not depend on `node7-core`; it starts first and detects the core when available.

## Test commands

```text
/oxtest help
/oxtest notify
/oxtest textui
/oxtest progress
/oxtest circle
/oxtest alert
/oxtest input
/oxtest context
/oxtest menu
/oxtest radial
/oxtest skill
/oxtest all
```

Direct aliases include `/oxtestcontext`, `/oxtestmenu`, `/oxtestradial`, and `/oxtestall`.

Permission object: `node7.oxlib.test`.

## NODE7 RedM interface defaults

- Radial key: **U** (`0xD8F73058`)
- Context menu: original uploaded placement (`top: 15%; right: 25%`)
- Input dialog: centered
- Notifications: original API positions, defaulting to top-right
- Progress: one left-side circular display for both progress APIs

## Optimized NODE7 runtime package

This release keeps the complete ox_lib API and NODE7 RedM interface while reducing package overhead:

- English runtime locale with automatic English fallback.
- Only the three font weights used by the interface.
- SVG, CSS, and JavaScript UI assets embedded into one NUI document.
- NODE7 client/server additions consolidated into one side-aware Lua runtime.
- Event-driven node7-core bridge with no permanent polling loop.
- Explicit NUI/font/locale manifest entries instead of broad web/locales globs.
- Full recipe, ACE permissions, license, README, and GitHub validation files retained.

The optimized archive remains installed as `ox_lib`; replace the previous folder completely.
