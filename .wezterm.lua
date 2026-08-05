local wezterm = require 'wezterm'
local mux = wezterm.mux
local config = wezterm.config_builder()

-- ====================================================================
-- STARTUP DEFAULT LAYOUTS (Home Setup)
-- ====================================================================

wezterm.on('gui-startup', function(cmd)
  -- ------------------------------------------------------------------
  -- 1. TAB: WellnessWWW (Blue)
  -- ------------------------------------------------------------------
  local tab_wellness, pane_wellness_left, window = mux.spawn_window({
    workspace = 'default',
    cwd = 'C:\\git\\wellnesswww\\',
  })
  tab_wellness:set_title('WellnessWWW')
  pane_wellness_left:send_text("claude\n") -- Automatically fires 'claude' in the left pane

  local pane_wellness_right = pane_wellness_left:split{
    direction = 'Right',
    cwd = 'C:\\git\\wellnesswww\\',
    size = 0.5,
  }

  -- ------------------------------------------------------------------
  -- 2. TAB: JLDesigns (Red)
  -- ------------------------------------------------------------------
  local tab_jldesigns, pane_jldesigns_left = window:spawn_tab({
    cwd = 'C:\\git\\jldesigns\\',
  })
  tab_jldesigns:set_title('JLDesigns')
  pane_jldesigns_left:send_text("claude\n")

  local pane_jldesigns_right = pane_jldesigns_left:split{
    direction = 'Right',
    cwd = 'C:\\git\\jldesigns\\',
    size = 0.5,
  }

  -- Focus back on the first tab and its left pane on load
  pane_wellness_left:activate()
end)

-- ====================================================================
-- KEY BINDINGS
-- ====================================================================

config.keys = {
  -- Ctrl + T to create a new tab, then prompt for its name (Esc to skip)
  {
    key = 't',
    mods = 'CTRL',
    action = wezterm.action_callback(function(window, pane)
      local tab, new_pane, _ = window:mux_window():spawn_tab { domain = 'CurrentPaneDomain' }
      window:perform_action(
        wezterm.action.PromptInputLine {
          description = 'Enter name for new tab (Esc to skip):',
          action = wezterm.action_callback(function(win, p, line)
            if line and line ~= '' then
              tab:set_title(line)
            end
          end),
        },
        new_pane
      )
    end),
  },

  -- Ctrl + W to close the entire current tab
  {
    key = 'w',
    mods = 'CTRL',
    action = wezterm.action.CloseCurrentTab { confirm = true },
  },

  -- Ctrl + Shift + W to close the current active SPLIT VIEW (Pane)
  {
    key = 'W',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.CloseCurrentPane { confirm = true },
  },

  -- Ctrl + Tab to move to the next tab
  {
    key = 'Tab',
    mods = 'CTRL',
    action = wezterm.action.ActivateTabRelative(1),
  },

  -- Ctrl + Shift + Tab to move to the previous tab
  {
    key = 'Tab',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.ActivateTabRelative(-1),
  },

  -- Ctrl + V to Paste from clipboard
  {
    key = 'v',
    mods = 'CTRL',
    action = wezterm.action.PasteFrom 'Clipboard',
  },

  -- Ctrl + C to Copy to clipboard (only if text is highlighted)
  {
    key = 'c',
    mods = 'CTRL',
    action = wezterm.action_callback(function(window, pane)
      local has_selection = window:get_selection_text_for_pane(pane) ~= ""
      if has_selection then
        window:perform_action(wezterm.action.CopyTo 'Clipboard', pane)
        window:perform_action(wezterm.action.ClearSelection, pane)
      else
        -- If no text is selected, pass Ctrl+C through to the terminal 
        window:perform_action(wezterm.action.SendKey { key = 'c', mods = 'CTRL' }, pane)
      end
    end),
  },

  -- Ctrl + R to interactively rename the current tab
  {
    key = 'r',
    mods = 'CTRL',
    action = wezterm.action.PromptInputLine {
      description = 'Enter new name for tab:',
      action = wezterm.action_callback(function(window, pane, line)
        if line then
          window:active_tab():set_title(line)
        end
      end),
    },
  },

  -- Default: Ctrl + Shift + T to open a split pane VERTICALLY (stacked up/down)
  {
    key = 'T',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' },
  },

  -- Directional Splits: Ctrl + Shift + Arrow Keys to specify where to split
  {
    key = 'LeftArrow',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitPane { direction = 'Left' },
  },
  {
    key = 'RightArrow',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitPane { direction = 'Right' },
  },
  {
    key = 'UpArrow',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitPane { direction = 'Up' },
  },
  {
    key = 'DownArrow',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitPane { direction = 'Down' },
  },

  -- Navigate Splits: Move Pane using Ctrl + Arrow keys
  {
    key = 'LeftArrow',
    mods = 'CTRL',
    action = wezterm.action.ActivatePaneDirection 'Left',
  },
  {
    key = 'RightArrow',
    mods = 'CTRL',
    action = wezterm.action.ActivatePaneDirection 'Right', -- FIXED: Removed trailing stray 'y'
  },
  {
    key = 'UpArrow',
    mods = 'CTRL',
    action = wezterm.action.ActivatePaneDirection 'Up',
  },
  {
    key = 'DownArrow',
    mods = 'CTRL',
    action = wezterm.action.ActivatePaneDirection 'Down',
  },

  -- Scrollback: Shift + Up/Down scrolls the terminal window by a few lines
  {
    key = 'UpArrow',
    mods = 'SHIFT',
    action = wezterm.action.ScrollByLine(-3),
  },
  {
    key = 'DownArrow',
    mods = 'SHIFT',
    action = wezterm.action.ScrollByLine(3),
  },

  -- Ctrl + PageUp/PageDown scrolls a full page at a time
  {
    key = 'PageUp',
    mods = 'CTRL',
    action = wezterm.action.ScrollByPage(-1),
  },
  {
    key = 'PageDown',
    mods = 'CTRL',
    action = wezterm.action.ScrollByPage(1),
  },
}

-- ====================================================================
-- WINDOW STYLING & TAB COLORING
-- ====================================================================

config.window_decorations = "INTEGRATED_BUTTONS | RESIZE"

-- Scrollbar (off by default in WezTerm). Lives in the right window padding.
config.enable_scroll_bar = true
config.window_padding = {
  left = 4,
  right = '1cell', -- reserves room for the scrollbar
  top = 4,
  bottom = 4,
}

config.colors = {
  tab_bar = {
    background = '#1a1a1a',
  },
  scrollbar_thumb = '#555555',
}

wezterm.on('format-tab-title', function(tab, tabs, panes, config, hover, max_width)
  local title = tab.tab_title
  if not title or #title == 0 then
    title = tab.active_pane.title
  end

  local bg = '#333333'
  local fg = '#ffffff'
  
  if title == 'WellnessWWW' then
    bg = tab.is_active and '#0056b3' or '#002d5e'
  elseif title == 'JLDesigns' then
    bg = tab.is_active and '#b30000' or '#5e0000'
  elseif tab.is_active then
    bg = '#4e4e4e'
  end

  return {
    { Background = { Color = bg } },
    { Foreground = { Color = fg } },
    { Text = ' ' .. title .. ' ' },
  }
end)

return config