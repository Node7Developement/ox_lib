-- Hide every ox_lib NUI surface while the native pause menu is active.
local pauseVisible = false

CreateThread(function()
    while true do
        local active = IsPauseMenuActive()

        if active ~= pauseVisible then
            pauseVisible = active
            lib.sendNuiMessage({
                action = 'setVisibility',
                data = not active
            })
        end

        Wait(active and 100 or 250)
    end
end)
