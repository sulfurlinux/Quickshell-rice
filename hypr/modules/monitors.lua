-- Monitor configuration.
hl.monitor({
    output = "HDMI-A-1",
    mode = "1680x1050@120Hz",
    position = "0x0",
    scale = 1,
    transform = 0,
})

hl.monitor({
    output = "DP-1",
    mode = "1920x1080@120Hz",
    position = "auto-right",
    scale = 1,
    transform = 0,
})

-- Fallback for additional or unknown monitors.
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})
