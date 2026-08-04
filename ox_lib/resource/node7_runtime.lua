-- NODE7 Development Studios
-- Strict RedM runtime bridge for ox_lib.
-- Keeps ox_lib API compatibility while providing a lightweight NODE7 core bridge
-- and JSON-safe NUI transport.

local isServer = IsDuplicityVersion()

if not isServer and GetGameName() ~= 'redm' then
    error('ox_lib NODE7 edition supports RedM only.', 0)
end
local coreResource = 'node7-core'
local lastReady

local function isCoreReady()
    return GetResourceState(coreResource) == 'started'
end

local function getCoreObject()
    if not isCoreReady() then return nil end

    local ok, core = pcall(function()
        return exports[coreResource]:GetCoreObject()
    end)

    return ok and core or nil
end

local function emitCoreState(force)
    local ready = isCoreReady()
    if not force and ready == lastReady then return end

    lastReady = ready
    TriggerEvent('ox_lib:node7:coreState', ready)
end

exports('IsNode7CoreReady', isCoreReady)
exports('GetNode7CoreObject', getCoreObject)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= coreResource and resourceName ~= GetCurrentResourceName() then return end
    SetTimeout(0, function()
        emitCoreState(true)
    end)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= coreResource then return end
    emitCoreState(true)
end)

SetTimeout(0, function()
    emitCoreState(true)
end)

if isServer then return end

local nativeSendNuiMessage = SendNUIMessage
local primitiveTypes = {
    ['nil'] = true,
    boolean = true,
    number = true,
    string = true,
}
local vectorDimensions = {
    vector2 = 2,
    vector3 = 3,
    vector4 = 4,
    quaternion = 4,
}

local function sanitizeValue(value, seen)
    local valueType = type(value)

    if primitiveTypes[valueType] then return value end

    local dimensions = vectorDimensions[valueType]
    if dimensions then
        local result = { x = value.x, y = value.y }
        if dimensions >= 3 then result.z = value.z end
        if dimensions >= 4 then result.w = value.w end
        return result
    end

    if valueType ~= 'table' then return nil end

    seen = seen or {}
    if seen[value] then return nil end
    seen[value] = true

    local result = {}
    local tableKind = table.type and table.type(value) or nil

    if tableKind == 'array' then
        for index = 1, #value do
            local cleaned = sanitizeValue(value[index], seen)
            if cleaned ~= nil then result[#result + 1] = cleaned end
        end
    else
        for key, entry in pairs(value) do
            local keyType = type(key)
            if keyType == 'string' or keyType == 'number' then
                local cleaned = sanitizeValue(entry, seen)
                if cleaned ~= nil then result[key] = cleaned end
            end
        end
    end

    seen[value] = nil
    return result
end

function lib.sanitizeNuiData(payload)
    return sanitizeValue(payload, {})
end

function lib.sendNuiMessage(payload)
    return nativeSendNuiMessage(lib.sanitizeNuiData(payload))
end

local function resetOxUi()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    lib.sendNuiMessage({ action = 'resetUi' })
end

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    SetTimeout(200, resetOxUi)
end)

AddEventHandler('onClientResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end)
