-- Scroll keys from the Ghostty config. Look and feel lives in macos.sh.
rex.bind("shift+pageup", "client.scroll.page_up")
rex.bind("shift+pagedown", "client.scroll.page_down")
rex.bind("cmd+shift+k", "client.scroll.page_up")
rex.bind("cmd+shift+j", "client.scroll.page_down")
rex.bind("cmd+shift+u", "client.scroll.top")
rex.bind("cmd+shift+d", "client.scroll.bottom")

-- Move between panes with ctrl+h/j/k/l, as in tmux.
rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")
