--- Environment Variables ---

--- Hyprland/Wayland---
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

--- hl.env("XDG_CURRENT_DESKTOP", "KDE")

hl.env("GS_RENDER_LOOP", "basic")

hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

hl.env("XDG_MENU_PREFIX", "arch-")
hl.env("TERMINAL", "kitty")



--- Video Drivers (NVIDIA) ---
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("XDG_SESSION_TYPE", "wayland")

hl.env("NVD_BACKEND", "direct")

hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("__GL_GSYNC_ALLOWED", "1")
hl.env("__GL_VRR_ALLOWED", "1")
hl.env("__GL_MaxFramesAllowed", "1")

hl.env("WLR_DRM_NO_ATOMIC", "1")

hl.env("__NV_PRIME_RENDER_OFFLOAD", "1")
hl.env("__VK_LAYER_NV_optimus", "NVIDIA_only")