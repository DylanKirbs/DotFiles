local wezterm = require("wezterm")
local act = wezterm.action
local mux = wezterm.mux
local config = wezterm.config_builder()

config.enable_wayland = false

-- Start zsh as the default shell
config.default_prog = { "/usr/bin/env", "zsh", "-l" }

-- Configure a unix domain and attach to it by default
config.unix_domains = {
	{
		name = "unix",
	},
}

config.window_padding = {
	left = 0,
	right = 0,
	top = 0,
	bottom = 0,
}

config.font = wezterm.font("JetBrains Mono")
config.color_scheme = "Molokai"

-- config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.pane_focus_follows_mouse = true

config.leader = {
	key = "a",
	mods = "CTRL",
	timeout_milliseconds = 2000,
}

config.key_tables = {
	resize_pane = {
		{ key = "LeftArrow", action = act.AdjustPaneSize({ "Left", 1 }) },
		{ key = "RightArrow", action = act.AdjustPaneSize({ "Right", 1 }) },
		{ key = "UpArrow", action = act.AdjustPaneSize({ "Up", 1 }) },
		{ key = "DownArrow", action = act.AdjustPaneSize({ "Down", 1 }) },

		-- Vi style keys
		{ key = "h", action = act.AdjustPaneSize({ "Left", 1 }) },
		{ key = "l", action = act.AdjustPaneSize({ "Right", 1 }) },
		{ key = "k", action = act.AdjustPaneSize({ "Up", 1 }) },
		{ key = "j", action = act.AdjustPaneSize({ "Down", 1 }) },

		-- Exit resize mode
		{ key = "Escape", action = "PopKeyTable" },
		{ key = "Enter", action = "PopKeyTable" },
		{ key = "q", action = "PopKeyTable" },
	},
}

config.keys = {
	-- Pane Management
	{ key = "_", mods = "SHIFT|CTRL", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
	{ key = "|", mods = "SHIFT|CTRL", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "r", mods = "CTRL|SHIFT", action = act.ActivateKeyTable({ name = "resize_pane", one_shot = false }) },
	-- Muxing
	{ key = "a", mods = "LEADER", action = act.ShowLauncherArgs({ flags = "FUZZY|DOMAINS" }) },
	{ key = "d", mods = "LEADER", action = act.DetachDomain("CurrentPaneDomain") },
	{
		key = "s",
		mods = "LEADER",
		action = act.ShowLauncherArgs({ flags = "FUZZY|WORKSPACES" }),
	},
	{
		key = "$",
		mods = "LEADER|SHIFT",
		action = act.PromptInputLine({
			description = "Enter new name for session",
			action = wezterm.action_callback(function(window, pane, line)
				if line then
					mux.rename_workspace(window:mux_window():get_workspace(), line)
				end
			end),
		}),
	},
}

wezterm.on("update-status", function(window, pane)
	local name = window:active_key_table()
	if name == "resize_pane" then
		-- Create a highly visible, contrasting banner on the right side
		window:set_right_status(wezterm.format({
			{ Background = { Color = "#ff5555" } },
			{ Foreground = { Color = "#000000" } },
			{ Attribute = { Intensity = "Bold" } },
			{ Text = " ↕ MODE: RESIZE PANE " },

			{ Background = { Color = "#333333" } },
			{ Foreground = { Color = "#ffffff" } },
			{ Text = " Use Arrow Keys / HJKL | Esc to Exit " },
		}))
	elseif name then
		-- If there is no special handling for the key table
		-- just display it as TABLE: <name>
		window:set_right_status("TABLE: " .. name .. " ")
	else
		-- If no key table is active, clear the right status
		window:set_right_status("")
	end
end)

return config
