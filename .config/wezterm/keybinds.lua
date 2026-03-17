local wezterm = require 'wezterm'
local act = wezterm.action

return {
  keys = {
    -- ----------------------------------------------
    -- Application
    -- ----------------------------------------------
    { key = 'Enter', mods = 'ALT',        action = act.ToggleFullScreen },
    { key = 'Q',     mods = 'CTRL',       action = act.QuitApplication },
    { key = 'Q',     mods = 'SHIFT|CTRL', action = act.QuitApplication },
    { key = 'q',     mods = 'SHIFT|CTRL', action = act.QuitApplication },
    { key = 'q',     mods = 'SUPER',      action = act.QuitApplication },
    { key = 'H',     mods = 'CTRL',       action = act.HideApplication },
    { key = 'H',     mods = 'SHIFT|CTRL', action = act.HideApplication },
    { key = 'h',     mods = 'SHIFT|CTRL', action = act.HideApplication },
    { key = 'h',     mods = 'SUPER',      action = act.HideApplication },
    { key = 'M',     mods = 'CTRL',       action = act.Hide },
    { key = 'M',     mods = 'SHIFT|CTRL', action = act.Hide },
    { key = 'm',     mods = 'SHIFT|CTRL', action = act.Hide },
    { key = 'm',     mods = 'SUPER',      action = act.Hide },
    { key = 'N',     mods = 'CTRL',       action = act.SpawnWindow },
    { key = 'N',     mods = 'SHIFT|CTRL', action = act.SpawnWindow },
    { key = 'n',     mods = 'SHIFT|CTRL', action = act.SpawnWindow },
    { key = 'n',     mods = 'SUPER',      action = act.SpawnWindow },
    { key = 'R',     mods = 'CTRL',       action = act.ReloadConfiguration },
    { key = 'R',     mods = 'SHIFT|CTRL', action = act.ReloadConfiguration },
    { key = 'r',     mods = 'SHIFT|CTRL', action = act.ReloadConfiguration },
    { key = 'r',     mods = 'SUPER',      action = act.ReloadConfiguration },

    -- ----------------------------------------------
    -- Font size
    -- ----------------------------------------------
    { key = '+',  mods = 'CTRL',       action = act.IncreaseFontSize },
    { key = '+',  mods = 'SHIFT|CTRL', action = act.IncreaseFontSize },
    { key = '=',  mods = 'CTRL',       action = act.IncreaseFontSize },
    { key = '=',  mods = 'SHIFT|CTRL', action = act.IncreaseFontSize },
    { key = '=',  mods = 'SUPER',      action = act.IncreaseFontSize },
    { key = '-',  mods = 'CTRL',       action = act.DecreaseFontSize },
    { key = '-',  mods = 'SUPER',      action = act.DecreaseFontSize },
    { key = '0',  mods = 'CTRL',       action = act.ResetFontSize },
    { key = '0',  mods = 'SHIFT|CTRL', action = act.ResetFontSize },
    { key = '0',  mods = 'SUPER',      action = act.ResetFontSize },
    { key = ')',  mods = 'CTRL',       action = act.ResetFontSize },
    { key = ')',  mods = 'SHIFT|CTRL', action = act.ResetFontSize },

    -- ----------------------------------------------
    -- Clipboard
    -- ----------------------------------------------
    { key = 'C',    mods = 'CTRL',       action = act.CopyTo 'Clipboard' },
    { key = 'C',    mods = 'SHIFT|CTRL', action = act.CopyTo 'Clipboard' },
    { key = 'c',    mods = 'SHIFT|CTRL', action = act.CopyTo 'Clipboard' },
    { key = 'c',    mods = 'SUPER',      action = act.CopyTo 'Clipboard' },
    { key = 'V',    mods = 'CTRL',       action = act.PasteFrom 'Clipboard' },
    { key = 'V',    mods = 'SHIFT|CTRL', action = act.PasteFrom 'Clipboard' },
    { key = 'v',    mods = 'SHIFT|CTRL', action = act.PasteFrom 'Clipboard' },
    { key = 'v',    mods = 'SUPER',      action = act.PasteFrom 'Clipboard' },
    { key = 'Copy',  mods = 'NONE',      action = act.CopyTo 'Clipboard' },
    { key = 'Paste', mods = 'NONE',      action = act.PasteFrom 'Clipboard' },

    -- ----------------------------------------------
    -- Scroll
    -- ----------------------------------------------
    { key = 'PageUp',   mods = 'SHIFT', action = act.ScrollByPage(-1) },
    { key = 'PageDown', mods = 'SHIFT', action = act.ScrollByPage(1) },
    { key = 'K',        mods = 'CTRL',       action = act.ClearScrollback 'ScrollbackOnly' },
    { key = 'K',        mods = 'SHIFT|CTRL', action = act.ClearScrollback 'ScrollbackOnly' },
    { key = 'k',        mods = 'SHIFT|CTRL', action = act.ClearScrollback 'ScrollbackOnly' },

    -- ----------------------------------------------
    -- Search / UI
    -- ----------------------------------------------
    { key = 'F',    mods = 'CTRL',       action = act.Search 'CurrentSelectionOrEmptyString' },
    { key = 'F',    mods = 'SHIFT|CTRL', action = act.Search 'CurrentSelectionOrEmptyString' },
    { key = 'f',    mods = 'SHIFT|CTRL', action = act.Search 'CurrentSelectionOrEmptyString' },
    { key = 'f',    mods = 'SUPER',      action = act.Search 'CurrentSelectionOrEmptyString' },
    { key = 'P',    mods = 'CTRL',       action = act.ActivateCommandPalette },
    { key = 'P',    mods = 'SHIFT|CTRL', action = act.ActivateCommandPalette },
    { key = 'p',    mods = 'SHIFT|CTRL', action = act.ActivateCommandPalette },
    { key = 'L',    mods = 'CTRL',       action = act.ShowDebugOverlay },
    { key = 'L',    mods = 'SHIFT|CTRL', action = act.ShowDebugOverlay },
    { key = 'l',    mods = 'SHIFT|CTRL', action = act.ShowDebugOverlay },
    { key = 'l',    mods = 'ALT',        action = act.ShowLauncher },
    { key = 'U',    mods = 'SHIFT|CTRL', action = act.CharSelect{ copy_on_select = true, copy_to = 'ClipboardAndPrimarySelection' } },
    { key = 'u',    mods = 'SHIFT|CTRL', action = act.CharSelect{ copy_on_select = true, copy_to = 'ClipboardAndPrimarySelection' } },
    { key = 'Z',    mods = 'CTRL',       action = act.TogglePaneZoomState },
    { key = 'Z',    mods = 'SHIFT|CTRL', action = act.TogglePaneZoomState },
    { key = 'z',    mods = 'SHIFT|CTRL', action = act.TogglePaneZoomState },
    { key = 'phys:Space', mods = 'SHIFT|CTRL', action = act.QuickSelect },

    -- ----------------------------------------------
    -- Special key remaps
    -- ----------------------------------------------
    { key = '[',     mods = 'CTRL',       action = act.SendKey { key = 'Escape' } },  -- Ctrl+[ → Escape
    { key = '_',     mods = 'SHIFT|CTRL', action = act.SendString("\x1f") },           -- Ctrl+_ → Undo
    { key = 'Enter', mods = 'SHIFT',      action = act.SendString("\x1b\r") },         -- Shift+Enter → ESC+Enter

    -- ----------------------------------------------
    -- Leader key bindings (Ctrl-q)
    -- ----------------------------------------------
    -- Pane navigation
    { key = 'h', mods = 'LEADER', action = act.ActivatePaneDirection 'Left' },
    { key = 'j', mods = 'LEADER', action = act.ActivatePaneDirection 'Down' },
    { key = 'k', mods = 'LEADER', action = act.ActivatePaneDirection 'Up' },
    { key = 'l', mods = 'LEADER', action = act.ActivatePaneDirection 'Right' },
    -- Pane splitting
    { key = 'v', mods = 'LEADER', action = act.SplitVertical{ domain = 'CurrentPaneDomain' } },
    { key = 's', mods = 'LEADER', action = act.SplitHorizontal{ domain = 'CurrentPaneDomain' } },
    -- Pane resizing
    { key = 'H', mods = 'LEADER|SHIFT', action = act.AdjustPaneSize{ 'Left', 5 } },
    { key = 'J', mods = 'LEADER|SHIFT', action = act.AdjustPaneSize{ 'Down', 5 } },
    { key = 'K', mods = 'LEADER|SHIFT', action = act.AdjustPaneSize{ 'Up', 5 } },
    { key = 'L', mods = 'LEADER|SHIFT', action = act.AdjustPaneSize{ 'Right', 5 } },
    -- Pane management
    { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane{ confirm = true } },
    { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
  },

  key_tables = {
    search_mode = {
      { key = 'Enter',     mods = 'NONE', action = act.CopyMode 'PriorMatch' },
      { key = 'Escape',    mods = 'NONE', action = act.CopyMode 'Close' },
      { key = 'n',         mods = 'CTRL', action = act.CopyMode 'NextMatch' },
      { key = 'p',         mods = 'CTRL', action = act.CopyMode 'PriorMatch' },
      { key = 'r',         mods = 'CTRL', action = act.CopyMode 'CycleMatchType' },
      { key = 'u',         mods = 'CTRL', action = act.CopyMode 'ClearPattern' },
      { key = 'PageUp',    mods = 'NONE', action = act.CopyMode 'PriorMatchPage' },
      { key = 'PageDown',  mods = 'NONE', action = act.CopyMode 'NextMatchPage' },
      { key = 'UpArrow',   mods = 'NONE', action = act.CopyMode 'PriorMatch' },
      { key = 'DownArrow', mods = 'NONE', action = act.CopyMode 'NextMatch' },
    },
  }
}
