--[[
    ox_lib keybind module
    Original project: https://github.com/overextended/ox_lib
    RedM compatibility layer: NODE7 Development Studios

    Licensed under LGPL-3.0-or-later.
]]

---@class KeybindProps
---@field name string
---@field description string
---@field defaultMapper? string
---@field defaultKey? string
---@field control? number RedM input hash override.
---@field disabled? boolean
---@field disable? fun(self: CKeybind, toggle: boolean)
---@field onPressed? fun(self: CKeybind)
---@field onReleased? fun(self: CKeybind)
---@field [string] any

---@class CKeybind : KeybindProps
---@field currentKey string
---@field disabled boolean
---@field isPressed boolean
---@field hash number
---@field getCurrentKey fun(self: CKeybind): string
---@field isControlPressed fun(self: CKeybind): boolean

local keybinds = {}
local isRedM = cache.game == 'redm'

-- RedM does not consistently expose RegisterKeyMapping on every artifact.
-- These hashes use RDR2 input actions, so binds continue to work on older builds.
local redmControls = {
    z = 0x0F39B3D4,          -- INPUT_SELECT_RADAR_MODE
    e = 0xCEFD9220,          -- INPUT_ENTER
    r = 0xE30CD707,          -- INPUT_RELOAD
    u = 0xD8F73058,          -- U keyboard key
    b = 0x4CC0E2FE,          -- INPUT_OPEN_SATCHEL_MENU
    j = 0xF3830D8E,          -- INPUT_OPEN_JOURNAL
    tab = 0x80F28E95,        -- INPUT_PLAYER_MENU
    space = 0xD9D0E1C0,      -- INPUT_JUMP
    backspace = 0x156F7119,  -- INPUT_FRONTEND_CANCEL
    enter = 0xC7B5340A,      -- INPUT_FRONTEND_ACCEPT
    up = 0x6319DB71,         -- INPUT_FRONTEND_UP
    down = 0x05CA7C52,       -- INPUT_FRONTEND_DOWN
    left = 0xA65EBAB4,       -- INPUT_FRONTEND_LEFT
    right = 0xDEB34313,      -- INPUT_FRONTEND_RIGHT
}

local keybind_mt = {
    disabled = false,
    isPressed = false,
    defaultKey = '',
    defaultMapper = 'keyboard',
}

function keybind_mt:__index(index)
    return index == 'currentKey' and self:getCurrentKey() or keybind_mt[index]
end

function keybind_mt:getCurrentKey()
    if isRedM then
        return (self.defaultKey or ''):upper()
    end

    return GetControlInstructionalButton(0, self.hash, true):sub(3)
end

function keybind_mt:isControlPressed()
    if isRedM then
        return self.hash and IsControlPressed(0, self.hash) or false
    end

    return self.isPressed
end

function keybind_mt:disable(toggle)
    self.disabled = toggle == true
end

if isRedM then
    CreateThread(function()
        while true do
            local wait = 500

            for _, bind in pairs(keybinds) do
                if bind.hash and not bind.disabled then
                    wait = 0

                    if IsControlJustPressed(0, bind.hash) then
                        bind.isPressed = true
                        if bind.onPressed then bind:onPressed() end
                    end

                    if IsControlJustReleased(0, bind.hash) then
                        bind.isPressed = false
                        if bind.onReleased then bind:onReleased() end
                    end
                elseif bind.isPressed then
                    bind.isPressed = false
                end
            end

            Wait(wait)
        end
    end)
end

---@param data KeybindProps
---@return CKeybind
function lib.addKeybind(data)
    ---@cast data CKeybind
    data.disabled = data.disabled == true
    data.isPressed = false

    if isRedM then
        local key = tostring(data.defaultKey or ''):lower()
        data.hash = data.control or redmControls[key]

        if not data.hash then
            lib.print.warn(('No RedM control mapping exists for keybind "%s" (%s). Supply a RedM control hash using the control field.')
                :format(data.name, data.defaultKey or 'unknown'))
        end

        keybinds[data.name] = setmetatable(data, keybind_mt)
        return data
    end

    data.hash = joaat('+' .. data.name) | 0x80000000
    keybinds[data.name] = setmetatable(data, keybind_mt)

    RegisterCommand('+' .. data.name, function()
        if data.disabled or IsPauseMenuActive() then return end
        data.isPressed = true
        if data.onPressed then data:onPressed() end
    end)

    RegisterCommand('-' .. data.name, function()
        if data.disabled or IsPauseMenuActive() then return end
        data.isPressed = false
        if data.onReleased then data:onReleased() end
    end)

    RegisterKeyMapping('+' .. data.name, data.description, data.defaultMapper, data.defaultKey)

    if data.secondaryKey then
        RegisterKeyMapping('~!+' .. data.name, data.description, data.secondaryMapper or data.defaultMapper, data.secondaryKey)
    end

    SetTimeout(500, function()
        TriggerEvent('chat:removeSuggestion', ('/+%s'):format(data.name))
        TriggerEvent('chat:removeSuggestion', ('/-%s'):format(data.name))
    end)

    return data
end

return lib.addKeybind
