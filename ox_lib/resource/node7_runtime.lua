-- NODE7 Development Studios
-- Consolidated RedM runtime for ox_lib.
-- Keeps client/server additions in one file to reduce resource file count and startup I/O.

local isServer = IsDuplicityVersion()

do
-- NODE7 Development Studios
-- Event-driven NODE7 core bridge. No permanent polling thread.

local coreResource = 'node7-core'
local lastReady

local function isReady()
    return GetResourceState(coreResource) == 'started'
end

local function getCoreObject()
    if not isReady() then return nil end

    local ok, core = pcall(function()
        return exports[coreResource]:GetCoreObject()
    end)

    return ok and core or nil
end

local function emitCoreState(force)
    local ready = isReady()
    if not force and ready == lastReady then return end

    lastReady = ready
    TriggerEvent('ox_lib:node7:coreState', ready)

    if ready then
        print('[ox_lib] NODE7 core bridge connected.')
    end
end

exports('IsNode7CoreReady', isReady)
exports('GetNode7CoreObject', getCoreObject)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= coreResource and resourceName ~= GetCurrentResourceName() then return end
    SetTimeout(0, function()
        emitCoreState(resourceName == GetCurrentResourceName())
    end)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= coreResource then return end
    emitCoreState(true)
end)

SetTimeout(0, function()
    emitCoreState(true)
end)
end

if not isServer then
    do
-- NODE7 Development Studios
-- JSON-safe NUI transport for RedM.
-- Keeps callbacks and other runtime-only values in Lua while stripping them
-- from the payload sent to Chromium.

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

    if primitiveTypes[valueType] then
        return value
    end

    local dimensions = vectorDimensions[valueType]
    if dimensions then
        local result = { x = value.x, y = value.y }
        if dimensions >= 3 then result.z = value.z end
        if dimensions >= 4 then result.w = value.w end
        return result
    end

    if valueType ~= 'table' then
        -- Functions, threads, userdata and C functions cannot be represented by JSON.
        return nil
    end

    seen = seen or {}
    if seen[value] then
        -- Cyclic tables cannot be represented by JSON.
        return nil
    end

    seen[value] = true

    local result = {}
    local tableKind = table.type and table.type(value) or nil

    if tableKind == 'array' then
        for index = 1, #value do
            local cleaned = sanitizeValue(value[index], seen)
            if cleaned ~= nil then
                result[#result + 1] = cleaned
            end
        end
    else
        for key, entry in pairs(value) do
            local keyType = type(key)
            if keyType == 'string' or keyType == 'number' then
                local cleaned = sanitizeValue(entry, seen)
                if cleaned ~= nil then
                    result[key] = cleaned
                end
            end
        end
    end

    seen[value] = nil
    return result
end

---@param payload any
---@return any
function lib.sanitizeNuiData(payload)
    return sanitizeValue(payload, {})
end

---@param payload table
function lib.sendNuiMessage(payload)
    return nativeSendNuiMessage(lib.sanitizeNuiData(payload))
end
    end

    do
-- NODE7 Development Studios
-- Prevent stale NUI focus or a stale rendered surface after ox_lib restarts.

local function resetOxUi()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)

    lib.sendNuiMessage({
        action = 'resetUi'
    })
end

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    CreateThread(function()
        Wait(250)
        resetOxUi()
    end)
end)

AddEventHandler('onClientResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end)
    end

    do
-- NODE7 Development Studios
-- In-game test commands for the RedM ox_lib interface.

local function notify(title, description, notifyType, duration)
    lib.notify({
        title = title,
        description = description,
        type = notifyType or 'info',
        duration = duration or 4500,
        position = 'top-right',
        showDuration = true,
    })
end

local function requestTest(testName)
    TriggerServerEvent('ox_lib:node7:test:request', testName or 'help')
end

local function testNotify()
    lib.notify({ title = 'Frontier Dispatch', description = 'The RedM notification system is working.', type = 'info', duration = 4500 })
    Wait(350)
    lib.notify({ title = 'Supplies Secured', description = 'Success notification test.', type = 'success', duration = 4500 })
    Wait(350)
    lib.notify({ title = 'Trail Warning', description = 'Warning notification test.', type = 'warning', duration = 4500 })
    Wait(350)
    lib.notify({ title = 'Action Failed', description = 'Error notification test.', type = 'error', duration = 4500 })
end

local function testTextUi()
    lib.showTextUI('[E] Inspect the wagon', { position = 'right-center', icon = 'horse' })
    SetTimeout(6000, function()
        lib.hideTextUI()
    end)
end

local function testProgress()
    CreateThread(function()
        local success

        success = lib.progressCircle({
            duration = 5000,
            label = 'Tracking the trail',
            canCancel = true,
            disable = { combat = true },
        })

        notify('Progress Test', success and 'The progress completed successfully.' or 'The progress was cancelled.', success and 'success' or 'warning')
    end)
end

local function testAlert()
    CreateThread(function()
        local result = lib.alertDialog({
            header = 'Sheriff Notice',
            content = 'This is the redesigned **RedM alert dialog**. Confirm or cancel to test NUI focus cleanup.',
            centered = true,
            cancel = true,
            labels = { cancel = 'Decline', confirm = 'Accept' },
        })

        notify('Alert Result', ('Selected: %s'):format(result or 'none'), result == 'confirm' and 'success' or 'warning')
    end)
end

local function testInput()
    CreateThread(function()
        local result = lib.inputDialog('Frontier Registration', {
            { type = 'input', label = 'Character Name', placeholder = 'John Marston', required = true, minLength = 2 },
            { type = 'number', label = 'Age', default = 28, min = 18, max = 100, required = true },
            {
                type = 'select',
                label = 'Occupation',
                required = true,
                default = 'rancher',
                options = {
                    { value = 'rancher', label = 'Rancher' },
                    { value = 'lawman', label = 'Lawman' },
                    { value = 'trader', label = 'Trader' },
                    { value = 'outlaw', label = 'Outlaw' },
                },
            },
            { type = 'slider', label = 'Reputation', min = 0, max = 100, step = 5, default = 50 },
            { type = 'checkbox', label = 'I confirm these details are correct', checked = true },
            { type = 'textarea', label = 'Background', placeholder = 'Optional character background...' },
        }, { allowCancel = true, size = 'lg' })

        notify('Input Result', result and 'Input data returned successfully.' or 'Input dialog was cancelled.', result and 'success' or 'warning')
    end)
end

local function testContext()
    lib.registerContext({
        {
            id = 'ox_node7_test_context_details',
            title = 'Stable Services',
            menu = 'ox_node7_test_context',
            canClose = true,
            options = {
                {
                    title = 'Board Current Horse',
                    description = 'Store the active horse at the nearest stable.',
                    icon = 'horse',
                    onSelect = function()
                        notify('Stable Services', 'Nested context callback worked without JSON errors.', 'success')
                    end,
                },
                {
                    title = 'Feed and Brush',
                    description = 'Restore condition before returning to the trail.',
                    icon = 'heart',
                    progress = 84,
                    metadata = {
                        Condition = '84%',
                        Feed = 'Available',
                    },
                    onSelect = function()
                        notify('Stable Services', 'Horse care option selected.', 'success')
                    end,
                },
            },
        },
        {
            id = 'ox_node7_test_context',
            title = 'Frontier Services',
            canClose = true,
            onExit = function()
                notify('Frontier Ledger', 'Context menu closed cleanly.', 'info', 2500)
            end,
            options = {
                {
                    title = 'Stable Services',
                    description = 'Board, feed, or retrieve a horse.',
                    icon = 'horse',
                    menu = 'ox_node7_test_context_details',
                    arrow = true,
                },
                {
                    title = 'Supply Ledger',
                    description = 'Review current stock and deliveries.',
                    icon = 'book',
                    progress = 72,
                    metadata = {
                        Stock = '72%',
                        Status = 'Operational',
                    },
                    onSelect = function()
                        notify('Supply Ledger', 'Function callback stayed in Lua and was not JSON encoded.', 'success')
                    end,
                },
                {
                    title = 'County Notice',
                    description = 'Read-only information entry test.',
                    icon = 'info',
                    readOnly = true,
                    metadata = {
                        District = 'New Hanover',
                        Issued = 'Today',
                    },
                },
                {
                    title = 'Unavailable Route',
                    description = 'Disabled option test.',
                    icon = 'lock',
                    disabled = true,
                },
            },
        },
    })

    lib.showContext('ox_node7_test_context')
end

local function testMenu()
    lib.registerMenu({
        id = 'ox_node7_test_menu',
        title = 'Trading Post',
        position = 'top-left',
        canClose = true,
        options = {
            { label = 'Buy Provisions', description = 'Select an amount.', icon = 'bag-shopping', values = { '1 crate', '2 crates', '5 crates' }, defaultIndex = 1 },
            { label = 'Express Delivery', description = 'Toggle delivery priority.', icon = 'truck-fast', checked = false, close = false },
            { label = 'Current Stock', description = 'Visual progress option.', icon = 'box', progress = 64, close = false },
            { label = 'Close Ledger', description = 'Complete the menu callback test.', icon = 'book' },
        },
    }, function(selected, scrollIndex, args, checked)
        notify('Menu Selection', ('Option %s | Index %s | Checked %s'):format(selected, scrollIndex or 'n/a', tostring(checked)), 'success')
    end)

    lib.showMenu('ox_node7_test_menu')
end

local function testRadial()
    lib.clearRadialItems()

    lib.registerRadial({
        id = 'ox_node7_test_radial_more',
        items = {
            { label = 'Camp', icon = 'campground', onSelect = function() notify('Camp', 'Submenu callback worked.', 'success') end },
            { label = 'Journal', icon = 'book', onSelect = function() notify('Journal', 'Submenu callback worked.', 'success') end },
        },
    })

    lib.addRadialItem({
        { id = 'ox_test_horse', label = 'Horse', icon = 'horse', onSelect = function() notify('Horse', 'Radial selection worked.', 'success') end },
        { id = 'ox_test_wagon', label = 'Wagon', icon = 'truck', onSelect = function() notify('Wagon', 'Radial selection worked.', 'success') end },
        { id = 'ox_test_more', label = 'More', icon = 'book', menu = 'ox_node7_test_radial_more' },
        { id = 'ox_test_close', label = 'Close', icon = 'xmark', onSelect = function() lib.hideRadial() end },
    })

    if not lib.openRadial() then
        notify('Radial Test', 'Close the pause menu or any focused NUI and run the command again.', 'error')
    end
end

local function testSkill()
    CreateThread(function()
        local success = lib.skillCheck({ 'easy', 'medium', 'hard' }, { 'w', 'a', 'd' })
        notify('Skill Check', success and 'Skill check passed.' or 'Skill check failed.', success and 'success' or 'error')
    end)
end

local tests = {
    notify = testNotify,
    textui = testTextUi,
    progress = testProgress,
    circle = testProgress,
    alert = testAlert,
    input = testInput,
    context = testContext,
    menu = testMenu,
    radial = testRadial,
    skill = testSkill,
}

local helpText = table.concat({
    '/oxtest notify',
    '/oxtest textui',
    '/oxtest progress',
    '/oxtest circle',
    '/oxtest alert',
    '/oxtest input',
    '/oxtest context',
    '/oxtest menu',
    '/oxtest radial',
    '/oxtest skill',
    '/oxtest all',
}, ' | ')

local function showHelp()
    notify('OX Library Test Suite', helpText, 'info', 12000)
    print(('[ox_lib] NODE7 test commands: %s'):format(helpText))
end

RegisterNetEvent('ox_lib:node7:test:denied', function(permission)
    local message = ('Missing ACE permission: %s'):format(permission or 'node7.oxlib.test')
    notify('Permission Denied', message, 'error', 7000)
    TriggerEvent('chat:addMessage', { args = { '^1OX Library', message } })
end)

RegisterNetEvent('ox_lib:node7:test:run', function(testName)
    if testName == 'help' then
        showHelp()
        return
    end

    if testName == 'all' then
        CreateThread(function()
            testNotify()
            Wait(1800)
            testTextUi()
            Wait(800)
            testProgress(false)
            Wait(5600)
            testContext()
            Wait(1200)
            testMenu()
        end)
        return
    end

    local handler = tests[testName]
    if handler then
        handler()
    else
        showHelp()
    end
end)

RegisterCommand('oxtest', function(_, args)
    requestTest(tostring(args[1] or 'help'):lower())
end, false)

local directCommands = {
    oxtesthelp = 'help',
    oxtestnotify = 'notify',
    oxtesttextui = 'textui',
    oxtestprogress = 'progress',
    oxtestcircle = 'circle',
    oxtestalert = 'alert',
    oxtestinput = 'input',
    oxtestcontext = 'context',
    oxtestmenu = 'menu',
    oxtestradial = 'radial',
    oxtestskill = 'skill',
    oxtestall = 'all',
}

for commandName, testName in pairs(directCommands) do
    RegisterCommand(commandName, function()
        requestTest(testName)
    end, false)
end

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    print('[ox_lib] NODE7 RedM test commands registered. Use /oxtest help.')
end)
    end
else
    do
-- NODE7 Development Studios
-- Server-authoritative ACE router for the ox_lib RedM test suite.

local permission = 'node7.oxlib.test'

local validTests = {
    help = true,
    notify = true,
    textui = true,
    progress = true,
    circle = true,
    alert = true,
    input = true,
    context = true,
    menu = true,
    radial = true,
    skill = true,
    all = true,
}

local function hasTestPermission(source)
    if source == 0 then return true end

    return IsPlayerAceAllowed(source, permission)
end

RegisterNetEvent('ox_lib:node7:test:request', function(requestedTest)
    local source = source

    if type(requestedTest) ~= 'string' then
        requestedTest = 'help'
    end

    requestedTest = requestedTest:lower()

    if not validTests[requestedTest] then
        requestedTest = 'help'
    end

    if not hasTestPermission(source) then
        print(('[ox_lib] Denied NODE7 test request from player %s. Missing ACE: %s'):format(source, permission))
        TriggerClientEvent('ox_lib:node7:test:denied', source, permission)
        return
    end

    TriggerClientEvent('ox_lib:node7:test:run', source, requestedTest)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    print(('[ox_lib] NODE7 RedM test router ready. ACE object: %s'):format(permission))
end)
    end
end
