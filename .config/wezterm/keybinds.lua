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
    { key = 'X',    mods = 'CTRL',       action = act.ActivateCopyMode },
    { key = 'X',    mods = 'SHIFT|CTRL', action = act.ActivateCopyMode },
    { key = 'x',    mods = 'SHIFT|CTRL', action = act.ActivateCopyMode },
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
    copy_mode = {
      { key = 'Tab',        mods = 'NONE',  action = act.CopyMode 'MoveForwardWord' },
      { key = 'Tab',        mods = 'SHIFT', action = act.CopyMode 'MoveBackwardWord' },
      { key = 'Enter',      mods = 'NONE',  action = act.CopyMode 'MoveToStartOfNextLine' },
      { key = 'Escape',     mods = 'NONE',  action = act.CopyMode 'Close' },
      { key = 'i',          mods = 'NONE',  action = act.CopyMode 'Close' },
      { key = '[',          mods = 'CTRL',  action = act.CopyMode 'Close' },
      { key = 'y',          mods = 'CTRL',  action = act.CopyMode{ MoveByPage = (-0.05) } },
      { key = 'e',          mods = 'CTRL',  action = act.CopyMode{ MoveByPage = (0.1) } },
      { key = 'Space',      mods = 'NONE',  action = act.CopyMode{ SetSelectionMode = 'Cell' } },
      { key = '$',          mods = 'NONE',  action = act.CopyMode 'MoveToEndOfLineContent' },
      { key = '$',          mods = 'SHIFT', action = act.CopyMode 'MoveToEndOfLineContent' },
      { key = ',',          mods = 'NONE',  action = act.CopyMode 'JumpReverse' },
      { key = '0',          mods = 'NONE',  action = act.CopyMode 'MoveToStartOfLine' },
      { key = ';',          mods = 'NONE',  action = act.CopyMode 'JumpAgain' },
      { key = 'F',          mods = 'NONE',  action = act.CopyMode{ JumpBackward = { prev_char = false } } },
      { key = 'F',          mods = 'SHIFT', action = act.CopyMode{ JumpBackward = { prev_char = false } } },
      { key = 'G',          mods = 'NONE',  action = act.CopyMode 'MoveToScrollbackBottom' },
      { key = 'G',          mods = 'SHIFT', action = act.CopyMode 'MoveToScrollbackBottom' },
      { key = 'H',          mods = 'NONE',  action = act.CopyMode 'MoveToViewportTop' },
      { key = 'H',          mods = 'SHIFT', action = act.CopyMode 'MoveToViewportTop' },
      { key = 'L',          mods = 'NONE',  action = act.CopyMode 'MoveToViewportBottom' },
      { key = 'L',          mods = 'SHIFT', action = act.CopyMode 'MoveToViewportBottom' },
      { key = 'M',          mods = 'NONE',  action = act.CopyMode 'MoveToViewportMiddle' },
      { key = 'M',          mods = 'SHIFT', action = act.CopyMode 'MoveToViewportMiddle' },
      { key = 'O',          mods = 'NONE',  action = act.CopyMode 'MoveToSelectionOtherEndHoriz' },
      { key = 'O',          mods = 'SHIFT', action = act.CopyMode 'MoveToSelectionOtherEndHoriz' },
      { key = 'T',          mods = 'NONE',  action = act.CopyMode{ JumpBackward = { prev_char = true } } },
      { key = 'T',          mods = 'SHIFT', action = act.CopyMode{ JumpBackward = { prev_char = true } } },
      { key = 'V',          mods = 'NONE',  action = act.CopyMode{ SetSelectionMode = 'Line' } },
      { key = 'V',          mods = 'SHIFT', action = act.CopyMode{ SetSelectionMode = 'Line' } },
      { key = '^',          mods = 'NONE',  action = act.CopyMode 'MoveToStartOfLineContent' },
      { key = '^',          mods = 'SHIFT', action = act.CopyMode 'MoveToStartOfLineContent' },
      { key = 'b',          mods = 'NONE',  action = act.CopyMode 'MoveBackwardWord' },
      { key = 'b',          mods = 'ALT',   action = act.CopyMode 'MoveBackwardWord' },
      { key = 'b',          mods = 'CTRL',  action = act.CopyMode 'PageUp' },
      { key = 'c',          mods = 'CTRL',  action = act.CopyMode 'Close' },
      { key = 'd',          mods = 'CTRL',  action = act.CopyMode{ MoveByPage = (0.5) } },
      { key = 'e',          mods = 'NONE',  action = act.CopyMode 'MoveForwardWordEnd' },
      { key = 'f',          mods = 'NONE',  action = act.CopyMode{ JumpForward = { prev_char = false } } },
      { key = 'f',          mods = 'ALT',   action = act.CopyMode 'MoveForwardWord' },
      { key = 'f',          mods = 'CTRL',  action = act.CopyMode 'PageDown' },
      { key = 'g',          mods = 'NONE',  action = act.CopyMode 'MoveToScrollbackTop' },
      { key = 'g',          mods = 'CTRL',  action = act.CopyMode 'Close' },
      { key = 'h',          mods = 'NONE',  action = act.CopyMode 'MoveLeft' },
      { key = 'j',          mods = 'NONE',  action = act.CopyMode 'MoveDown' },
      { key = 'k',          mods = 'NONE',  action = act.CopyMode 'MoveUp' },
      { key = 'l',          mods = 'NONE',  action = act.CopyMode 'MoveRight' },
      { key = 'm',          mods = 'ALT',   action = act.CopyMode 'MoveToStartOfLineContent' },
      { key = 'o',          mods = 'NONE',  action = act.CopyMode 'MoveToSelectionOtherEnd' },
      { key = 'q',          mods = 'NONE',  action = act.CopyMode 'Close' },
      { key = 't',          mods = 'NONE',  action = act.CopyMode{ JumpForward = { prev_char = true } } },
      { key = 'u',          mods = 'CTRL',  action = act.CopyMode{ MoveByPage = (-0.5) } },
      { key = 'v',          mods = 'NONE',  action = act.CopyMode{ SetSelectionMode = 'Cell' } },
      { key = 'v',          mods = 'CTRL',  action = act.CopyMode{ SetSelectionMode = 'Block' } },
      { key = 'w',          mods = 'NONE',  action = act.CopyMode 'MoveForwardWord' },
      { key = 'y',          mods = 'NONE',  action = act.Multiple{ { CopyTo = 'ClipboardAndPrimarySelection' }, { CopyMode = 'Close' } } },
      { key = 'PageUp',     mods = 'NONE',  action = act.CopyMode 'PageUp' },
      { key = 'PageDown',   mods = 'NONE',  action = act.CopyMode 'PageDown' },
      { key = 'End',        mods = 'NONE',  action = act.CopyMode 'MoveToEndOfLineContent' },
      { key = 'Home',       mods = 'NONE',  action = act.CopyMode 'MoveToStartOfLine' },
      { key = 'LeftArrow',  mods = 'NONE',  action = act.CopyMode 'MoveLeft' },
      { key = 'LeftArrow',  mods = 'ALT',   action = act.CopyMode 'MoveBackwardWord' },
      { key = 'RightArrow', mods = 'NONE',  action = act.CopyMode 'MoveRight' },
      { key = 'RightArrow', mods = 'ALT',   action = act.CopyMode 'MoveForwardWord' },
      { key = 'UpArrow',    mods = 'NONE',  action = act.CopyMode 'MoveUp' },
      { key = 'DownArrow',  mods = 'NONE',  action = act.CopyMode 'MoveDown' },
    },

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
