-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                        Autostart                             ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

-- ── Event handlers ──

-- Track processed window addresses to avoid re-maximizing during
-- drag/resize operations (which re-fire window.open).
local maximized = {}

hl.on("window.open", function(w)
    if maximized[w.address] then return end
    maximized[w.address] = true
    hl.exec_cmd("~/.config/hypr/scripts/maximize.sh")
end)

-- Clean up tracked addresses when windows close
hl.on("window.close", function(w)
    maximized[w.address] = nil
end)

-- raise the focused window above others on any focus change
-- fixes alt+tab via snappy-switcher where the focused window
-- doesn't get raised above the previous one
-- the raise is silently dropped when a maximized xwayland window is involved, a proton
-- game covering the monitor keeps the top of the stack and hyprland ignores the raise, so
-- the focused window only reaches the front if everything else is pushed down instead
-- the check is on covered monitor area and not on fullscreen alone, because a maximized
-- float reports fullscreen = 0 and would take the branch that never works there
local minCoverRatio = 0.95

local function coversMonitor(focusedWindow)
    if not focusedWindow.floating or focusedWindow.size == nil or focusedWindow.monitor == nil then
        return false
    end

    return focusedWindow.size.x / focusedWindow.monitor.width > minCoverRatio
        and focusedWindow.size.y / focusedWindow.monitor.height > minCoverRatio
end

local function lowerOtherWindows(focusedWindow)
    for _, otherWindow in ipairs(hl.get_windows()) do
        if otherWindow.address ~= focusedWindow.address and otherWindow.workspace ~= nil and otherWindow.workspace.id == focusedWindow.workspace.id then
            hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom", window = "address:" .. otherWindow.address }))
        end
    end
end

hl.on("window.active", function(focusedWindow, reason)
    if focusedWindow == nil then return end

    if focusedWindow.fullscreen > 0 or coversMonitor(focusedWindow) then
        lowerOtherWindows(focusedWindow)
        return
    end

    hl.dispatch(hl.dsp.window.bring_to_top())
end)

hl.on("hyprland.start", function()
    -- Background
    hl.exec_cmd("swaybg -o \\* -i ~/.custom/wallpapers/1378781.png -m fill")

    -- Screen temperature (night mode)
    hl.exec_cmd("hyprsunset -t 4000 &")

    -- Input method
    hl.exec_cmd("fcitx5 -d &")

    -- Notifications
    hl.exec_cmd("mako &")

    -- Network applet
    hl.exec_cmd("nm-applet --indicator &")

    -- Volume overlay (wob)
    hl.exec_cmd("bash -c 'mkfifo /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob && tail -f /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob | wob & disown'")



    -- DBus environment
    hl.exec_cmd("systemctl --user import-environment &")
    hl.exec_cmd("hash dbus-update-activation-environment 2>/dev/null &")
    hl.exec_cmd("dbus-update-activation-environment --systemd &")

    -- Polkit auth agent, graphical-session.target is RefuseManualStart=yes so it never
    -- activates and its WantedBy never fires, start the agent directly instead
    -- the explicit import closes the race with the backgrounded imports above,
    -- hyprpolkitagent has ConditionEnvironment=WAYLAND_DISPLAY and a user manager
    -- without it skips the unit as condition-failed
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY && systemctl --user start hyprpolkitagent")

    -- Idle handler
    hl.exec_cmd("swayidle -w timeout 300 '~/.config/hypr/scripts/lock.sh -f' before-sleep '~/.config/hypr/scripts/lock.sh -f'")

    -- Snappy Switcher daemon (wrapper waits for Hyprland + auto-restarts on crash)
    hl.exec_cmd("SNAPPY_BINARY=/usr/bin/snappy-switcher snappy-wrapper")

    -- Apps
    hl.exec_cmd("ghostty")
    hl.exec_cmd("discord")
    hl.exec_cmd("steam")
end)
