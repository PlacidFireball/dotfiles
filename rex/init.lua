-- Rex config migrated from tmux, Herdr, Ghostty and iTerm2.

pcall(require, "quiq")

-- tmux (~/.tmux.conf), prefix ctrl+space
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>r", "client.config.reload")
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+space>n", "client.tab.next")
rex.bind("ctrl+space>p", "client.tab.previous")
rex.bind("ctrl+space>f", "pane.new_floating")
for i = 1, 9 do
  rex.bind("ctrl+space>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+t", "client.tab.new")
rex.bind("ctrl+shift+t", "client.tab.close")

-- Herdr (~/.config/herdr/config.toml), prefix ctrl+space
rex.bind("ctrl+space>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+space>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+space>shift+c", "session.new")
rex.bind("ctrl+alt+h", "client.tab.previous")
rex.bind("ctrl+alt+l", "client.tab.next")
rex.bind("ctrl+alt+j", "session.next")
rex.bind("ctrl+alt+k", "session.previous")

-- Ghostty (~/.config/ghostty/config)
rex.bind("cmd+c", "pane.copy")
rex.bind("cmd+v", "pane.paste")
rex.bind("cmd+a", "pane.select_all")
rex.bind("cmd+r", "client.config.reload")

-- Pane focus on ctrl+h/j/k/l, vim-tmux-navigator style: when (n)vim runs in
-- the focused pane the key goes to it, and nvim hands focus back to Rex at
-- the edge of its own splits (see ~/.config/nvim/init.lua).
local function is_vim(name)
  name = (name or ""):gsub("^g", "")
  return name == "vim" or name == "nvim" or name == "vi" or name == "view"
    or name == "vimdiff" or name == "nvimdiff" or name == "fzf"
end

rex.action{
  name  = "vim_nav",
  title = "Focus Pane or Send Key to Vim",
  args  = { direction = "string", key = "string" },
  run   = function(ctx, args)
    local proc = rex.block.call("com.superlogical.terminal", "process",
      { block_id = ctx.block_id })
    if proc and proc.foreground and is_vim(proc.foreground.name) then
      rex.client.queue("pane.send_key", { key = args.key })
    else
      rex.client.queue("pane.focus", { direction = args.direction })
    end
  end,
}

rex.bind("ctrl+h", "vim_nav", { direction = "left",  key = "ctrl+h" })
rex.bind("ctrl+j", "vim_nav", { direction = "down",  key = "ctrl+j" })
rex.bind("ctrl+k", "vim_nav", { direction = "up",    key = "ctrl+k" })
rex.bind("ctrl+l", "vim_nav", { direction = "right", key = "ctrl+l" })

-- Resize splits
rex.bind("alt+shift+h", "pane.resize", { direction = "left" })
rex.bind("alt+shift+j", "pane.resize", { direction = "down" })
rex.bind("alt+shift+k", "pane.resize", { direction = "up" })
rex.bind("alt+shift+l", "pane.resize", { direction = "right" })

-- Session cycling
rex.bind("cmd+n", "session.next")
rex.bind("cmd+p", "session.previous")

-- Quick switcher on Go to Anything (blocks) instead of Go to Session
rex.bind("cmd+k", "pane.go_to")

-- nvim never reports itself; detect reruns a bare `nvim` in the pane's cwd, and
-- nvim reloads ./Session.vim from `:mksession` (see nvim/init.lua).
rex.set("resume.trust.nvim", {
  command = { "nvim" },
  detect = true,
})

-- ssh never reports itself; detect reads its command line. Trusts `ssh HOST`
-- only (no remote command). Add used flags here, e.g. ["-A"] = "keep".
rex.set("resume.trust.ssh", {
  command = { "ssh", rex.match.any },
  detect = true,
})
