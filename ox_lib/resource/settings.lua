-- NODE7 RedM ox_lib settings.
-- Interface placement is intentionally fixed to middle-right for framework consistency.

if GetResourceKvpInt('reset_locale') ~= 1 then
    DeleteResourceKvp('locale')
    SetResourceKvpInt('reset_locale', 1)
end

---@generic T
---@param fn fun(key): unknown
---@param key string
---@param default? T
---@return T
local function safeGetKvp(fn, key, default)
    local ok, result = pcall(fn, key)
    if not ok then
        DeleteResourceKvp(key)
        return default
    end
    return result or default
end

local settings = {
    default_locale = GetConvar('ox:locale', 'en'),
    notification_position = 'center-right',
    notification_audio = safeGetKvp(GetResourceKvpInt, 'notification_audio') == 1,
}

local userLocales = GetConvarInt('ox:userLocales', 1) == 1
settings.locale = userLocales and safeGetKvp(GetResourceKvpString, 'locale') or settings.default_locale

local function set(key, value)
    if settings[key] == value then return false end
    settings[key] = value

    local valueType = type(value)
    if valueType == 'nil' then
        DeleteResourceKvp(key)
    elseif valueType == 'string' then
        SetResourceKvp(key, value)
    elseif valueType == 'table' then
        SetResourceKvp(key, json.encode(value))
    elseif valueType == 'number' then
        SetResourceKvpInt(key, value)
    elseif valueType == 'boolean' then
        SetResourceKvpInt(key, value and 1 or 0)
    else
        return false
    end

    return true
end

RegisterCommand('ox_lib', function()
    local rows = {
        {
            type = 'checkbox',
            label = locale('ui.settings.notification_audio'),
            checked = settings.notification_audio,
        },
    }

    if userLocales then
        rows[#rows + 1] = {
            type = 'select',
            label = locale('ui.settings.locale'),
            description = locale('ui.settings.locale_description', settings.locale),
            options = GlobalState['ox_lib:locales'],
            default = settings.locale,
            required = true,
            icon = 'book',
        }
    end

    local input = lib.inputDialog(locale('settings'), rows)
    if not input then return end

    set('notification_audio', input[1])

    if userLocales and input[2] and set('locale', input[2]) then
        lib.setLocale(input[2])
    end
end)

return settings
