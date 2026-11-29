-- The laptop's own screen is off while the lid is shut and another display
-- is on, so nothing ends up on a screen you cannot see. Workspace 1 lives on
-- the laptop (lua/workspaces.lua); with its screen off, Hyprland shows it on
-- the display that is left.
--
-- With no other display the screen stays on: a closed lid then sleeps the
-- laptop (system/etc/systemd/logind.conf.d/lid.conf), and it has to be there
-- when the lid opens again.
local monitor_names = require("lua.monitor_names")

-- The switch's name, as `hyprctl devices` lists it.
local lid_switch = "Lid Switch"

-- Hyprland only reports the lid when it moves, so the first answer comes
-- from the kernel: the laptop may have been started with the lid shut.
local function lid_is_closed()
    local pipe = io.popen("cat /proc/acpi/button/lid/*/state 2>/dev/null")
    if not pipe then
        return false
    end
    local state = pipe:read("a") or ""
    pipe:close()
    return state:find("closed", 1, true) ~= nil
end

local closed = lid_is_closed()
local screen_off -- what was last asked for; nil until the first time

local function other_display_is_on()
    for _, monitor in ipairs(hl.get_monitors()) do
        if monitor.name ~= monitor_names.laptop and monitor.enabled then
            return true
        end
    end
    return false
end

local function update()
    local off = closed and other_display_is_on()
    if off == screen_off then
        return
    end
    screen_off = off
    -- Only this one setting changes; the rest of the laptop's rule
    -- (lua/monitors.lua) stays as it is.
    hl.monitor({ output = monitor_names.laptop, disabled = off })
end

-- Displays come and go in bursts, at startup and on a dock. Wait until they
-- have settled, and stay out of Hyprland's way while it is handling one.
local function update_soon()
    hl.timer(update, { timeout = 200, type = "oneshot" })
end

-- A display that is waking up drops off for about a second and comes back.
-- Wait that out, or the laptop's screen would turn on and off again each
-- time the screens wake.
local function update_later()
    hl.timer(update, { timeout = 3000, type = "oneshot" })
end

hl.bind("switch:on:" .. lid_switch, function()
    closed = true
    update_soon()
end, { locked = true, description = "Laptop screen off, if another display is on" })

hl.bind("switch:off:" .. lid_switch, function()
    closed = false
    update_soon()
end, { locked = true, description = "Laptop screen back on" })

hl.on("monitor.added", update_soon)
hl.on("monitor.removed", update_later)

-- Hyprland reads its config again on every save, and that puts the screen
-- back on (lua/monitors.lua), so decide again each time. At startup no
-- display is listed yet, and the screen stays on until one is added.
update()
