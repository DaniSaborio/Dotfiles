# Inventario — Qué guardamos y qué NO

Este documento detalla exactamente qué paquetes, configuraciones, scripts y archivos se incluyen en el repositorio e instalador (`install.rs`) para **Arch Linux puro**, y qué se excluyó intencionalmente.

---

## 1. Qué SÍ guardamos e instalamos

### A. Configuraciones y archivos subidos a este repositorio

| Componente | Ruta en el repo | Destino en Arch puro | Notas |
| :--- | :--- | :--- | :--- |
| **Zsh (ForgeSH)** | `configs/zsh/.zshrc` | `~/.zshrc` | Incluye `forgesh_fetch`, aliases, historial extendido, predicciones case-insensitive y carga automática de plugins |
| **Niri (Arch puro)** | `configs/niri/config.kdl` | `~/.config/niri/config.kdl` | Monitores (`DP-2` 2560x1440@200, `eDP-1` 1920x1080@120), layouts `latam,us,es`, blur, atajos de volumen (`-l 1.5`), brillo (`amdgpu_bl1`) y `skwd-wall-v2` |
| **Barra Waybar** | `configs/waybar/{config.jsonc,style.css}` | `~/.config/waybar/` | 3 islas flotantes minimalistas oscuras (Arch launcher + workspaces Niri / reloj+fecha / tray, idioma, Wi-Fi, BT, audio, brillo, batería, apagado) |
| **Launcher / Notifs / Lock** | `configs/fuzzel/`, `configs/mako/`, `configs/hypr/` | `~/.config/{fuzzel,mako,hypr}/` | Estilo oscuro minimalista neutro para Arch puro |
| **Kitty** | `configs/kitty/kitty.conf` | `~/.config/kitty/kitty.conf` | Oscuro minimalista + `Terminess Nerd Font Mono` (pixelada) + `zsh` |
| **Wallpapers (Skwd + Wpaperd)** | `configs/skwd-wall-v2/`, `configs/wpaperd/`, `wallpapers/` | `~/.config/skwd-wall-v2/`, `~/.config/wpaperd/`, `~/Pictures/Wallpapers/` | Incluye `config.json`, plantillas `matugen` y `espada.png` |
| **Neovim** | `configs/nvim/{init.lua,lazy-lock.json}` | `~/.config/nvim/` | Configuración completa con `lazy.nvim` y `snacks.nvim` |
| **Topgrade & Fish** | `configs/topgrade/topgrade.toml`, `configs/fish/config.fish` | `~/.config/topgrade.toml`, `~/.config/fish/config.fish` | Conserva tus exclusiones (`tailscale`, `antigravity-cli`) |
| **Zed & VS Code (solo configs)** | `configs/zed/settings.json`, `configs/code/settings.json` | `~/.config/zed/`, `~/.config/Code/User/` | Solo configuraciones guardadas por si los reinstalas |
| **Scripts auxiliares** | `scripts/{power-menu.sh,clipboard-menu.sh}` | `~/.local/bin/` | Menú de energía (`Mod+Esc`) y portapapeles (`Mod+V`) con Fuzzel |

---

### B. Paquetes Oficiales de Arch Linux (`pacman`) instalados por `install.rs`

- **Entorno Niri + Waybar + Wayland:**
  `niri`, `xwayland-satellite`, `waybar`, `fuzzel`, `mako`, `hyprlock`, `swayidle`, `polkit-gnome`, `xdg-desktop-portal-gnome`, `xdg-desktop-portal-gtk`, `wpaperd`, `wl-clipboard`, `cliphist`, `grim`, `slurp`, `wlsunset`, `udiskie`, `greetd`, `greetd-tuigreet`
- **Audio, Red, Bluetooth, Energía y Fuentes:**
  `pipewire`, `pipewire-pulse`, `wireplumber`, `alsa-utils`, `rtkit`, `playerctl`, `brightnessctl`, `power-profiles-daemon`, `upower`, `networkmanager`, `bluez`, `bluez-utils`, `blueman`, `wpa_supplicant`, `wireless-regdb`, `adwaita-icon-theme`, `appmenu-gtk-module`, `libappindicator`, `gnome-keyring`, `noto-fonts`, `noto-fonts-emoji`, `ttf-terminus-nerd`, `terminus-font`, `libjxl`, `imagemagick`, `ffmpeg`, `sox`
- **Shell y Utilidades CLI:**
  `kitty`, `zsh`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `fish`, `git`, `base-devel`, `neovim`, `lazygit`, `yazi`, `eza`, `bat`, `fd`, `tree`, `less`, `jq`, `wget`, `zip`, `unzip`, `fastfetch`, `btop`, `gtop`, `rclone`, `inotify-tools`, `openssh`, `sshpass`, `tailscale`, `ansible`, `baobab`, `ntfs-3g`, `pacman-contrib`, `reflector`, `gemini-cli`
- **Desarrollo:**
  `rust`, `nodejs`, `pnpm`, `python`, `fvm`, `cmake`, `ninja`, `webkit2gtk-4.1`
- **Aplicaciones GUI y Virtualización (KVM/libvirt):**
  `firefox`, `discord`, `obsidian`, `libresprite`, `libvirt`, `dnsmasq`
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
  - Apps: `localsend`, `azahar`
  - GNS3 / Redes: `gns3-gui`, `gns3-server`, `dynamips`, `ubridge`, `vpcs`
- **Cargo:**
  - `tauri-cli` (`cargo-tauri`, desactivable con `--no-cargo`)

---

### D. Servicios `systemd` configurados automáticamente

- Sistema: `NetworkManager.service`, `bluetooth.service`, `libvirtd.service`, `tailscaled.service`, `power-profiles-daemon.service`, `fstrim.timer`, `paccache.timer`
- Usuario: `skwd-walld.service`
- Grupo de usuario: `libvirt`
- Shell por defecto: `/usr/bin/zsh`

---

## 2. Qué NO guardamos ni instalamos (Excluidos)

| Categoría | Elementos excluidos | Motivo |
| :--- | :--- | :--- |
| **Juegos de Steam y datos de juegos** | Cyberpunk 2077, Brawlhalla, For The King II, Stardew Valley, Tabletop Simulator, `~/.local/share/Steam/`, `~/.steam/`, `~/.config/StardewValley/`, `~/.local/share/Tabletop Simulator/`, `.desktop` de juegos | Solicitado explícitamente |
| **Copias de Office de Artcraft** | `wordcraft-bin`, `gridcraft-bin`, `deckcraft-bin`, `~/.config/{wordcraft,gridcraft,deckcraft}/`, `~/.local/share/craft-fonts/` | Solicitado explícitamente |
| **Java y dependientes de Java** | `jdk-openjdk`, `java-runtime-common`, `java-environment-common`, `sklauncher-bin` (Minecraft), `~/.java/`, `~/.openjfx/`, `~/.gervill/`, `~/.config/jadx/`, `~/.local/share/apktool/` | Solicitado explícitamente |
| **VirtualBox** | `virtualbox`, `virtualbox-host-dkms`, grupo `vboxusers`, `~/VirtualBox VMs/`, `~/.config/VirtualBox/` | Solicitado explícitamente |
| **Go** | `go`, `~/.config/go/` | Solicitado explícitamente |
| **Todo lo de KDE (Plasma / KF6)** | `dolphin`, `kwallet`, `kwallet-pam`, `ffmpegthumbs`, `kdegraphics-thumbnailers`, `kimageformats`, `breeze-icons`, `kf6/*`, `kde-colors.colors` | Solicitado explícitamente (cero paquetes KDE; reemplazado por `yazi` y `gnome-keyring`) |
| **Iosevka Nerd Font** | `ttf-iosevka-nerd` (~1.14 GiB) | Reemplazada por `ttf-terminus-nerd` (~31.7 MiB, estilo pixelado) |
| **Todo lo de Emaki (paquetes, tema, colores y fondos)** | `emaki`, `emaki-config`, `emaki-desktop`, `emaki-themes`, `emaki-keyring`, `emaki-mirrorlist`, `emaki-nvidia`, `emaki-font-iosevka`, `niri-emaki`, `quickshell-emaki`, `xdg-desktop-portal-gnome-emaki`, `qt6ct` + paleta Emaki, `breeze-icons`, `emaki-ring.png` | Solicitado explícitamente (Arch puro minimalista sin temática Emaki) |
| **Huérfanos de compilación AUR y debug** | `paru-bin-debug`, `boost`, `catch2`, `cpp-jwt`, `cubeb`, `doxygen`, `ffmpeg4.4`, `gendesk`, `lua54`, `patchelf`, `protobuf`, `python-build`, `python-installer`, `rapidjson`, `robin-map`, `spirv-headers`, `vulkan-memory-allocator` | Dependencias temporales de compilación (`makedepends`) |
| **Assets binarios gigantes de Workshop** | `~/.local/share/Steam/steamapps/workshop/content/431960` (~267 MB), `~/.local/share/skwd-wall-v2/wall.sqlite*` | Demasiado pesado para Git; respaldar localmente o resincronizar con Steam Workshop |
| **Secretos, credenciales y datos personales** | `~/.ssh/`, `~/.config/rclone/rclone.conf`, `~/.local/share/kwalletd/`, `~/.pki/`, `~/.claude.json`, `~/.gemini/`, `~/.config/antigravity/`, `~/.config/discord/`, `~/.config/obsidian/`, `~/.config/mozilla/`, `~/.zsh_history`, `~/.vagrant.d/`, `~/Documents/`, `~/Notes/`, `~/Projects/` | Seguridad y privacidad |
