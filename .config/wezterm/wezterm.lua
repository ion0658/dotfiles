local wezterm = require("wezterm")
local launch_menu = {}
local config = {}

if wezterm.config_builder then
    config = wezterm.config_builder()
end

-- カラースキームの設定
config.color_scheme = "Molokai"
config.window_background_opacity = 0.9
config.window_padding = {
    left = 5,
    right = 0,
    top = 0,
    bottom = 0,
}
-- ui settings
config.font = wezterm.font_with_fallback({
    "Moralerspace Neon HW"
})
config.font_size = 16.0
config.use_ime = true
config.enable_scroll_bar = true
config.tab_bar_at_bottom = false
config.use_fancy_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.max_fps = 120
config.animation_fps = 120

-- start with window maximized
wezterm.on('gui-startup', function(cmd)
    local _tab, _pane, window = wezterm.mux.spawn_window(cmd or {})
    window:gui_window():toggle_fullscreen()
end)

-- keybindings
config.leader = { key = "q", mods = "CTRL", timeout_milliseconds = 1000 }
config.keys = {
    {
        key = 'Enter',
        mods = 'ALT',
        action = wezterm.action.ToggleFullScreen,
    },
    {
        key = 'C',
        mods = 'CTRL',
        action = wezterm.action.CopyTo 'Clipboard',
    },
    {
        key = 'V',
        mods = 'CTRL',
        action = wezterm.action.PasteFrom 'Clipboard',
    },
    {
        mods = "LEADER",
        key = "t",
        action = wezterm.action.ShowLauncher,
    },
    {
        key = "t",
        mods = "SHIFT|CTRL",
        action = wezterm.action.SpawnTab("CurrentPaneDomain"),
    },
    {
        -- close pane with cmd+w
        key = "w",
        mods = "ALT|CTRL",
        action = wezterm.action.CloseCurrentPane({ confirm = true }),
    },
    {
        -- split pane with cmd+alt+,
        key = ",",
        mods = "ALT|CTRL",
        action = wezterm.action({ SplitVertical = { domain = "CurrentPaneDomain" } }),
    },
    {
        -- split pane with cmd+alt+.
        key = ".",
        mods = "ALT|CTRL",
        action = wezterm.action({ SplitHorizontal = { domain = "CurrentPaneDomain" } }),
    },
    -- Alt Ctrl hjklでペインの移動
    {
        key = "h",
        mods = "ALT|CTRL",
        action = wezterm.action.ActivatePaneDirection("Left"),
    },
    {
        key = "j",
        mods = "ALT|CTRL",
        action = wezterm.action.ActivatePaneDirection("Down"),
    },
    {
        key = "k",
        mods = "ALT|CTRL",
        action = wezterm.action.ActivatePaneDirection("Up"),
    },
    {
        key = "l",
        mods = "ALT|CTRL",
        action = wezterm.action.ActivatePaneDirection("Right"),
    },
}

local vs_devshell_ps1 = function()
    local cmd_get_vs_path =
    "$vsInstallPath=& ${env:ProgramFiles(x86)}/'Microsoft Visual Studio'/Installer/vswhere.exe -prerelease -latest -property installationPath"
    local cmd_import_dev_mod = "Import-Module \"$vsInstallPath\\Common7\\Tools/Microsoft.VisualStudio.DevShell.dll\""
    local cmd_activate_dev_shell =
    "Enter-VsDevShell -VsInstallPath $vsInstallPath -SkipAutomaticLocation -DevCmdArguments -arch=x64"
    local cmd_use_utf8 = "chcp 65001"

    return
        string.format("&{%s;%s;%s;%s};nu -l", cmd_use_utf8, cmd_get_vs_path, cmd_import_dev_mod, cmd_activate_dev_shell)
end


-- for windows
if wezterm.target_triple:find("msvc") then
    config.wsl_domains = {
        {
            name = "WSL",
            distribution = "Ubuntu-26.04",
            default_cwd = "~",
            default_prog = { "bash", "-i", "-c", "nu", "-l" },
        },
    }
    launch_menu = {
        {
            label = "PowerShell",
            args = { "pwsh.exe", "-NoLogo" },
        },
        {
            label = "NuShell",
            args = { "nu", "-l" }
        },
        {
            label = "NuShell Dev",
            args = {
                "pwsh.exe",
                "-NoLogo",
                "-Command",
                vs_devshell_ps1(),
            },
        },
        {
            label = "cmd",
            args = { "cmd.exe" },
        },
    }
    config.default_prog = {
        "pwsh.exe",
        "-NoLogo",
        "-Command",
        vs_devshell_ps1(),
    }
end

config.launch_menu = launch_menu
return config
