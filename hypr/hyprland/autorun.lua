--- Auto run ---

hl.on("hyprland.start", function ()

    --- PC Main ---

    hl.exec_cmd("quickshell -c /etc/xdg/quickshell/VeloxShell")

    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("sunshine")


    --- Apps ---

    hl.exec_cmd("firefox")
    hl.exec_cmd("discord-canary --ozone-platform-hint=auto --enable-features=WaylandWindowDecorations")


    --- Copy/Paste History ---

    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")


    --- Misc ---
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")

end)