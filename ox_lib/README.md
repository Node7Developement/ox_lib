# ox_lib — NODE7 RedM Framework Edition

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
