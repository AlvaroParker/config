hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("XCURSOR_SIZE", "20")

hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "20")

-- Apps started from the desktop (editors' dev containers) reach rootless
-- Podman the same way the shell does (zshrc).
local runtime_dir = os.getenv("XDG_RUNTIME_DIR")
if runtime_dir then
    hl.env("DOCKER_HOST", "unix://" .. runtime_dir .. "/podman/podman.sock")
end
