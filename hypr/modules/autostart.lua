-- Start Quickshell when Hyprland starts.
hl.on("hyprland.start", function()
    hl.exec_cmd("qs")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("hyprpm reload")
end)
