-- NODE7 Development Studios
-- Optional NODE7 core bridge. ox_lib remains the dependency and starts first.

local bridge = {}
local coreResource = 'node7-core'

function bridge.getResourceName()
    return coreResource
end

function bridge.getState()
    return GetResourceState(coreResource)
end

function bridge.isReady()
    return GetResourceState(coreResource) == 'started'
end

function bridge.waitForCore(timeout)
    timeout = tonumber(timeout) or 10000
    local deadline = GetGameTimer() + math.max(0, timeout)

    while GetResourceState(coreResource) ~= 'started' do
        if GetGameTimer() >= deadline then
            return false
        end
        Wait(100)
    end

    return true
end

function bridge.getCoreObject()
    if GetResourceState(coreResource) ~= 'started' then
        return nil
    end

    local ok, core = pcall(function()
        return exports[coreResource]:GetCoreObject()
    end)

    if ok then return core end
    return nil
end

function bridge.getAceObject()
    return 'node7.oxlib.test'
end

return bridge
