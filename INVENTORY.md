# Inventario de Migración — Qué guardamos y qué NO

Este documento detalla exactamente qué paquetes, configuraciones, scripts y archivos se incluyen en el repositorio e instalador (`install.rs`) para **Arch Linux puro**, y qué se excluyó intencionalmente.

---

## 1. Qué SÍ guardamos e instalamos

### A. Configuraciones y archivos subidos a este repositorio

| Componente | Ruta en el repo | Destino en Arch puro | Notas |
| :--- | :--- | :--- | :--- |
| **Zsh (ForgeSH)** | `configs/zsh/.zshrc` | `~/.zshrc` | Incluye `forgesh_fetch`, aliases, historial extendido, predicciones case-insensitive y carga automática de plugins desde `~/.zsh/` o `/usr/share/zsh/plugins/` |
| **Niri (Arch puro)** | `configs/niri/config.kdl` | `~/.config/niri/config.kdl` | Independiente de `/etc/emaki/niri.kdl`. Incluye monitores (`DP-2` 2560x1440@200, `eDP-1` 1920x1080@120), layouts `latam,us,es`, blur, bordes redondeados, atajos de volumen (`-l 1.5`), brillo (`amdgpu_bl1`) y `skwd-wall-v2` |
| **Barra estilo Emaki** | `configs/waybar/{config.jsonc,style.css}` | `~/.config/waybar/` | Imitación en Waybar de las 3 islas flotantes *liquid glass* de Emaki (Arch launcher + workspaces Niri / reloj+fecha / bandeja, idioma, Wi-Fi, BT, audio, brillo, batería, apagado) |
| **Launcher / Notifs / Lock** | `configs/fuzzel/`, `configs/mako/`, `configs/hypr/` | `~/.config/{fuzzel,mako,hypr}/` | Reemplazan los paneles integrados de `emaki-shell` usando la misma paleta cálida oscura + acento rosa `#e780aa` |
| **Kitty** | `configs/kitty/kitty.conf` | `~/.config/kitty/kitty.conf` | Tema Emaki integrado directamente (sin depender de `/usr/share/emaki/kitty/theme.conf`) + `Iosevka Nerd Font Mono` + `zsh` |
| **Wallpapers (Skwd + Wpaperd)** | `configs/skwd-wall-v2/`, `configs/wpaperd/`, `wallpapers/` | `~/.config/skwd-wall-v2/`, `~/.config/wpaperd/`, `~/Pictures/Wallpapers/` | Incluye `config.json`, todas las plantillas `matugen`, `espada.png` y `emaki-ring.png` |
| **Neovim** | `configs/nvim/{init.lua,lazy-lock.json}` | `~/.config/nvim/` | Configuración completa con `lazy.nvim` y `snacks.nvim` |
| **Qt6ct (Tema oscuro)** | `configs/qt6ct/` | `~/.config/qt6ct/` | Paleta Emaki oscura adaptada a rutas de usuario en Arch puro |
| **Topgrade & Fish** | `configs/topgrade/topgrade.toml`, `configs/fish/config.fish` | `~/.config/topgrade.toml`, `~/.config/fish/config.fish` | Conserva tus exclusiones (`tailscale`, `antigravity-cli`) |
| **Zed & VS Code (solo configs)** | `configs/zed/settings.json`, `configs/code/settings.json` | `~/.config/zed/`, `~/.config/Code/User/` | Solo configuraciones guardadas por si los reinstalas (no se instalan binarios porque tampoco estaban instalados actualmente) |
| **Scripts auxiliares** | `scripts/{power-menu.sh,clipboard-menu.sh}` | `~/.local/bin/` | Menú de energía (`Mod+Esc`) y portapapeles (`Mod+V`) con Fuzzel |

---

### B. Paquetes Oficiales de Arch Linux (`pacman`) instalados por `install.rs`

- **Entorno Niri + Barra estilo Emaki + Wayland:**
  `niri`, `xwayland-satellite`, `waybar`, `fuzzel`, `mako`, `hyprlock`, `swayidle`, `polkit-gnome`, `xdg-desktop-portal-gnome`, `xdg-desktop-portal-gtk`, `wpaperd`, `wl-clipboard`, `cliphist`, `grim`, `slurp`, `wlsunset`, `udiskie`, `greetd`, `greetd-tuigreet`
- **Audio, Red, Bluetooth, Energía y Temas/Fuentes:**
  `pipewire`, `pipewire-pulse`, `wireplumber`, `alsa-utils`, `rtkit`, `playerctl`, `brightnessctl`, `power-profiles-daemon`, `upower`, `networkmanager`, `bluez`, `bluez-utils`, `blueman`, `wpa_supplicant`, `wireless-regdb`, `qt6ct`, `breeze-icons`, `adwaita-icon-theme`, `appmenu-gtk-module`, `libappindicator`, `kwallet`, `kwallet-pam`, `noto-fonts`, `noto-fonts-emoji`, `ttf-iosevka-nerd`, `terminus-font`, `dolphin`, `ffmpegthumbs`, `kdegraphics-thumbnailers`, `kimageformats`, `libjxl`, `imagemagick`, `ffmpeg`, `sox`
- **Shell y Utilidades CLI:**
  `kitty`, `zsh`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `fish`, `git`, `base-devel`, `neovim`, `lazygit`, `yazi`, `eza`, `bat`, `fd`, `tree`, `less`, `jq`, `wget`, `zip`, `unzip`, `fastfetch`, `btop`, `gtop`, `rclone`, `inotify-tools`, `openssh`, `sshpass`, `tailscale`, `ansible`, `baobab`, `ntfs-3g`, `pacman-contrib`, `reflector`, `gemini-cli`
- **Desarrollo:**
  `rust`, `go`, `nodejs`, `pnpm`, `python`, `fvm`, `cmake`, `ninja`, `webkit2gtk-4.1`
- **Aplicaciones GUI y Virtualización:**
  `firefox`, `discord`, `obsidian`, `libresprite`, `virtualbox`, `virtualbox-host-dkms`, `libvirt`, `dnsmasq`
- **Sistema / Hardware / Btrfs:**
  `amd-ucode`, `btrfs-progs`, `snapper`, `snap-pac`, `grub-btrfs`, `zram-generator`
- **NVIDIA (opcional, desactivable con `--no-nvidia`):**
  `nvidia-open`, `nvidia-utils`, `nvidia-prime`, `libva-nvidia-driver`
- **Cliente Steam (opcional, desactivable con `--no-steam`):**
  `steam` — incluido únicamente como backend para Wallpaper Engine en `skwd-wall-v2`, **sin instalar ningún juego**.

---

### C. Paquetes AUR (`paru`) y Cargo instalados por `install.rs`

- **AUR (`paru-bin` se compila automáticamente si no existe):**
  - Wallpapers: `skwd-wall-v2-bin`, `skwd-deck-steamworks-bin` (se omite con `--no-steam`)
  - CLI y Dev: `antigravity-cli`, `coil-cli`, `topgrade`, `vagrant`, `wl-screenrec`
  - Apps: `localsend`, `azahar` (emulador 3DS)
  - GNS3 / Redes: `gns3-gui`, `gns3-server`, `dynamips`, `ubridge`, `vpcs`
- **Cargo:**
  - `tauri-cli` (`cargo-tauri`, desactivable con `--no-cargo`)

---

### D. Servicios `systemd` configurados automáticamente

- Sistema: `NetworkManager.service`, `bluetooth.service`, `libvirtd.service`, `tailscaled.service`, `power-profiles-daemon.service`, `fstrim.timer`, `paccache.timer`
- Usuario: `skwd-walld.service`
- Grupos de usuario: `libvirt`, `vboxusers`
- Shell por defecto: `/usr/bin/zsh`

---

## 2. Qué NO guardamos ni instalamos (Excluidos)

| Categoría | Elementos excluidos | Motivo |
| :--- | :--- | :--- |
| **Juegos de Steam y datos de juegos** | Cyberpunk 2077, Brawlhalla, For The King II, Stardew Valley, Tabletop Simulator, `~/.local/share/Steam/`, `~/.steam/`, `~/.config/StardewValley/`, `~/.local/share/Tabletop Simulator/`, accesos directos `.desktop` de juegos | Solicitado explícitamente (*menos los juegos de steam*) |
| **Copias de Office de Artcraft (Storyteller)** | `wordcraft-bin`, `gridcraft-bin`, `deckcraft-bin`, `~/.config/{wordcraft,gridcraft,deckcraft}/`, `~/.local/share/craft-fonts/` | Solicitado explícitamente (*copias de office de artcraft*) |
| **Java y apps dependientes de Java** | `jdk-openjdk`, `java-runtime-common`, `java-environment-common`, `sklauncher-bin` (depende de `java-runtime>=17`), `~/.java/`, `~/.openjfx/`, `~/.gervill/`, `~/.config/jadx/`, `~/.local/share/apktool/` | Solicitado explícitamente (*y java*) |
| **Paquetes exclusivos de Emaki** | `emaki`, `emaki-config`, `emaki-desktop`, `emaki-themes`, `emaki-keyring`, `emaki-mirrorlist`, `emaki-nvidia`, `emaki-font-iosevka`, `niri-emaki`, `quickshell-emaki`, `xdg-desktop-portal-gnome-emaki` | Reemplazados por equivalentes oficiales de Arch puro (`niri`, `waybar`, `mako`, `fuzzel`, `hyprlock`, `ttf-iosevka-nerd`, `xdg-desktop-portal-gnome`) |
| **Huérfanos de compilación AUR y debug** | `paru-bin-debug`, `boost`, `catch2`, `cpp-jwt`, `cubeb`, `doxygen`, `ffmpeg4.4`, `gendesk`, `lua54`, `patchelf`, `protobuf`, `python-build`, `python-installer`, `rapidjson`, `robin-map`, `spirv-headers`, `vulkan-memory-allocator` | Dependencias temporales de compilación (`makedepends`), no binarios de uso diario |
| **Assets binarios gigantes de Workshop** | `~/.local/share/Steam/steamapps/workshop/content/431960` (~267 MB), `~/.local/share/skwd-wall-v2/wall.sqlite*` (caché local) | Demasiado pesado para Git; respaldar localmente o resincronizar con Steam Workshop |
| **Secretos, credenciales y datos personales** | `~/.ssh/`, `~/.config/rclone/rclone.conf`, `~/.local/share/kwalletd/`, `~/.pki/`, `~/.claude.json`, `~/.gemini/`, `~/.config/antigravity/`, `~/.config/discord/`, `~/.config/obsidian/`, `~/.config/mozilla/`, `~/.zsh_history`, `~/VirtualBox VMs/`, `~/.vagrant.d/`, `~/Documents/`, `~/Notes/`, `~/Projects/` | Seguridad y privacidad — nunca deben subirse a un repositorio Git |
