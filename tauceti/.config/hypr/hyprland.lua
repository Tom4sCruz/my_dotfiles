-- Hyprland Lua config -- converted from hyprland.conf
-- Reference: https://wiki.hypr.land/Configuring/Start/
--            https://github.com/hyprwm/Hyprland/blob/main/example/hyprland.lua

------------------
---- MONITORS ----
------------------

-- External screens are matched by their description ("desc:..."), not by port,
-- so the AOC and the TV (both on HDMI-A-1) each get their own settings on plug-in.
-- To add a new screen: plug it in, run `hyprctl monitors | grep description`,
-- and add a rule with output = "desc:<that string>".

-- Laptop panel
hl.monitor({
	output = "eDP-1",
	mode = "1920x1080@60",
	position = "0x0",
	scale = 1,
	vrr = 0,
})

-- AOC 24G4 desk monitor: native 1080p@180, left of the laptop
hl.monitor({
	output = "desc:AOC 24G4 12VQ9HA000592",
	mode = "1920x1080@180",
	position = "-1920x0",
	scale = 1,
})

-- TV: 4K above the laptop, centred horizontally (use "0x-2160" to left-align)
hl.monitor({
	output = "desc:Sony SONY TV  *00 0x01010101",
	mode = "3840x2160@60",
	position = "-960x-2160",
	scale = 1,
})

-- Any other screen (projector, unknown TV...): sensible defaults
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1,
})

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local fileManager = "kitty -e yazi"
local menu = "qs ipc call launcher toggle || wofi --show drun"
local browser = "zen-browser"

local custom_sh = "/home/tomas/.local/bin"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
	-- hl.exec_cmd("waybar") -- replaced by the quickshell bar (~/.config/quickshell)
	hl.exec_cmd("hypridle")
	hl.exec_cmd("qs") -- quickshell popups (~/.config/quickshell)
	-- hl.exec_cmd("hyprpaper")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
	general = {
		gaps_in = 2, -- counted per window: 4 between two
		gaps_out = 4, -- Theme.gap

		border_size = 2,

		col = {
			active_border = "rgba(c0fe04ff)", -- Theme.focus
			inactive_border = "rgba(00000000)", -- invisible: only the focused window shows a border
		},

		resize_on_border = true,
		allow_tearing = false,

		layout = "dwindle",
	},

	decoration = {
		rounding = 0, -- Theme.radius

		active_opacity = 1,
		inactive_opacity = 1,

		dim_special = 0.4, -- darken the workspace behind the scratchpad (SUPER+S); default 0.2

		shadow = {
			enabled = false,
			range = 4,
			render_power = 3,
			color = "rgba(1a1a1aee)",
		},

		blur = {
			enabled = true,
			size = 6,
			passes = 3,
			vibrancy = 0.1696,
		},
	},

	-- Windows and workspaces switch at once: Hyprland can only move them smoothly, which does
	-- not match the slabs that quickshell builds its panels from.
	animations = {
		enabled = false,
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		background_color = 0xff000000,
		disable_splash_rendering = true,
		allow_session_lock_restore = true,
	},
})

-- Not played (animations are off above), but the 3-finger swipe takes its direction from this style:
-- without it, workspaces scroll sideways.
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "default", style = "slidevert" })

---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout = "pt",
		follow_mouse = 1,
		sensitivity = 0,

		touchpad = {
			natural_scroll = true,
		},
	},

	cursor = {
		no_hardware_cursors = true,
	},
})

-- 3-finger vertical swipe switches workspaces (matches the vertical workspace list in the sidebar)
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })

-- Example per-device config
hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
-- hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd(menu))
-- hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + K", hl.dsp.layout("swapsplit"))
hl.bind(mainMod .. " + L", hl.dsp.workspace.swap_monitors({ monitor1 = "eDP-1", monitor2 = "HDMI-A-1" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

-- [Custom] Execute custom programs
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("qs ipc call power toggle || wlogout -b 1 -r 10 -R 20"))
hl.bind("Print", hl.dsp.exec_cmd(custom_sh .. "/screenshot-area"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(custom_sh .. "/screenshot-all"))

-- [Custom] Move focused window around
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces (mainMod + 0-9) / move active window to workspace (mainMod + SHIFT + 0-9)
for i = 1, 10 do
	local key = i % 10 -- 10 -> key "0"
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- [Custom] Previous / next workspace on the focused monitor, like the 3-finger swipe:
-- top + up = stay, bottom + down = new workspace (unless it's already empty)
local function workspace_step(dir)
	return function()
		local cur = hl.get_active_workspace()
		if not cur or not cur.monitor then
			return
		end
		local ids = {}
		for _, w in ipairs(hl.get_workspaces()) do
			if not w.special and w.id and w.id > 0 and w.monitor and w.monitor.id == cur.monitor.id then
				table.insert(ids, w.id)
			end
		end
		table.sort(ids)
		local i = 1
		for k, id in ipairs(ids) do
			if id == cur.id then
				i = k
			end
		end
		if dir < 0 then
			if i > 1 then
				hl.dispatch(hl.dsp.focus({ workspace = ids[i - 1] }))
			end
		elseif i < #ids then
			hl.dispatch(hl.dsp.focus({ workspace = ids[i + 1] }))
		elseif cur.windows > 0 then
			hl.dispatch(hl.dsp.focus({ workspace = "emptynm" }))
		end
	end
end
hl.bind(mainMod .. " + CTRL + up", workspace_step(-1))
hl.bind(mainMod .. " + CTRL + down", workspace_step(1))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+ && qs ipc call osd brightness"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%- && qs ipc call osd brightness"),
	{ locked = true, repeating = true }
)

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Quickshell animates its own surfaces (launcher, popups, OSD...). Keeps Hyprland's layer
-- animations off them, should the animations above ever be turned on again.
hl.layer_rule({
	name = "quickshell-no-anim",
	match = { namespace = "^quickshell-.*$" },
	no_anim = true,
})

-- Ignore maximize requests from apps.
hl.window_rule({
	name = "suppress-maximize",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

-- Float + place Bluetooth Manager
hl.window_rule({
	name = "float-blueman-manager",
	match = { class = "^(blueman-manager)$" },
	float = true,
	size = { 90, 500 },
	move = { "monitor_w-320", "35" },
})

-- Float + place Network Manager
hl.window_rule({
	name = "float-nm-connection-editor",
	match = { class = "^(nm-connection-editor)$" },
	float = true,
	size = { 110, 400 },
	move = { "monitor_w-220", "35" },
})

-- Float Pavucontrol
hl.window_rule({
	name = "float-pavucontrol",
	match = { class = "^(org.pulseaudio.pavucontrol)$" },
	float = true,
	size = { 1000, 700 },
})

-- Float misc Tk dialogs
hl.window_rule({
	name = "float-tk",
	match = { class = "^(Tk)$" },
	float = true,
})
