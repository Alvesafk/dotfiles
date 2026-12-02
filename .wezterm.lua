local wezterm = require 'wezterm'

local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find('windows') ~= nil

config.initial_cols = 120
config.initial_rows = 28

config.font = wezterm.font 'FiraCode Nerd Font'
config.font_size = 12

config.color_scheme = 'Kanagawa (Gogh)'

config.window_background_opacity = 0.8

config.window_padding = {
	left = '2px',
	right = '2px',
	top = '1px',
	bottom = '1px',
}

config.inactive_pane_hsb = {
	saturation = 0.8,
	brightness = 0.6,
}

config.audible_bell = 'Disabled'

config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.tab_max_width = 32

config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'

if is_windows then
	config.win32_system_backdrop = 'Acrylic'

	config.default_prog = { 'powershell.exe', '-NoLogo' }

	config.launch_menu = {
		{ label = 'PowerShell', args = { 'powershell.exe', '-NoLogo' } },
		{ label = 'WSL',        args = { 'wsl.exe', '--cd', '~' } },
		{ label = 'CMD',        args = { 'cmd.exe' } },
	}
else
	config.launch_menu = {
		{ label = 'zsh',  args = { 'zsh', '-l' } },
		{ label = 'bash', args = { 'bash', '-l' } },
	}
end

local act = wezterm.action

config.leader = { key = 'Space', mods = 'SHIFT', timeout_milliseconds = 1000 }

config.keys = {
	{ key = 'l',          mods = 'ALT',    action = act.ShowLauncherArgs { flags = 'LAUNCH_MENU_ITEMS' } },
	{ key = '\\',         mods = 'LEADER', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
	{ key = '-',          mods = 'LEADER', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
	{ key = 'h',          mods = 'LEADER', action = act.ActivatePaneDirection 'Left' },
	{ key = 'j',          mods = 'LEADER', action = act.ActivatePaneDirection 'Down' },
	{ key = 'k',          mods = 'LEADER', action = act.ActivatePaneDirection 'Up' },
	{ key = 'l',          mods = 'LEADER', action = act.ActivatePaneDirection 'Right' },
	{ key = 'LeftArrow',  mods = 'LEADER', action = act.AdjustPaneSize { 'Left', 5 } },
	{ key = 'DownArrow',  mods = 'LEADER', action = act.AdjustPaneSize { 'Down', 3 } },
	{ key = 'UpArrow',    mods = 'LEADER', action = act.AdjustPaneSize { 'Up', 3 } },
	{ key = 'RightArrow', mods = 'LEADER', action = act.AdjustPaneSize { 'Right', 5 } },
	{ key = 'z',          mods = 'LEADER', action = act.TogglePaneZoomState },
	{ key = 'x',          mods = 'LEADER', action = act.CloseCurrentPane { confirm = true } },
}

wezterm.on('update-right-status', function(window, pane)
	local text = ''
	if window:leader_is_active() then
		text = ' leader '
	end
	window:set_right_status(wezterm.format {
		{ Attribute = { Intensity = 'Bold' } },
		{ Text = text },
	})
end)

local function basename(path)
	path = path:gsub('[/\\]+$', '')
	local name = path:match('([^/\\]+)$')
	return name or path
end

wezterm.on('format-tab-title', function(tab, tabs, panes, cfg, hover, max_width)
	local title = tab.tab_title
	if not title or #title == 0 then
		local cwd = tab.active_pane.current_working_dir
		if cwd then
			local path = type(cwd) == 'userdata' and cwd.file_path or tostring(cwd)
			title = basename(path)
			if title == '' then title = '/' end
		else
			title = tab.active_pane.title
		end
	end
	local text = string.format(' %d: %s ', tab.tab_index + 1, title)
	return wezterm.truncate_right(text, max_width)
end)

return config
