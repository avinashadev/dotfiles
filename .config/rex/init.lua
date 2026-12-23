-- Rex config, migrated from tmux, Herdr and Alacritty.

-- tmux (~/.tmux.conf), prefix ctrl+b
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>r", "client.config.reload")                         -- ~/.tmux.conf:28
rex.bind("ctrl+b>shift+\\", "pane.split", { direction = "right" })   -- ~/.tmux.conf:35
rex.bind("ctrl+b>-", "pane.split", { direction = "down" })           -- ~/.tmux.conf:36

-- tmux repeatable bindings (bind -r): ctrl+b ctrl+r enters, enter/escape leaves
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+b>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/r", "client.config.reload")                         -- ~/.tmux.conf:28

-- Alacritty (~/.config/alacritty/alacritty.toml)
rex.bind("cmd+n", "client.window.new")                               -- alacritty.toml:100
