# Dotfiles — Arch Linux Puro

Repositorio de configuración e instalador standalone en Rust (`install.rs`) para montar **Arch Linux puro** con:

- **Niri** (`niri` oficial de Arch) con tus monitores (`DP-2` 2560x1440@200 y `eDP-1` 1920x1080@120), layouts `latam,us,es`, blur, esquinas redondeadas y atajos personales.
- **Waybar** minimalista oscura en 3 islas flotantes (lanzador + workspaces Niri / reloj + fecha / tray, teclado, red, bluetooth, audio, brillo, batería, apagado), junto con **Fuzzel**, **Mako** y **Hyprlock** en estilo neutro oscuro (sin temática ni assets de Emaki).
- **Zsh** completo (tu `forgesh_fetch`, aliases, historial extendido y autosugerencias *case-insensitive*).
- **Wallpapers** (`skwd-wall-v2-bin`, `wpaperd`, plantillas `matugen`, y `espada.png`).
- **Todos tus binarios/paquetes actuales**, **excluyendo** juegos de Steam, suite de Office de Artcraft, Java, VirtualBox, Go y todo lo relacionado con Emaki.

---

## Instalación rápida en Arch Linux puro

```bash
sudo pacman -S --needed git rust base-devel
git clone git@github.com:DaniSaborio/Dotfiles.git ~/Dotfiles
cd ~/Dotfiles

# Simular primero sin hacer cambios (recomendado)
rustc install.rs -O -o arch-install
./arch-install --dry-run

# Ejecutar instalación completa
./arch-install
```

También funciona con Cargo:

```bash
cargo run --release -- --dry-run
cargo run --release
```

### Opciones de `install.rs`

| Flag | Descripción |
| :--- | :--- |
| `--dry-run` | Muestra todos los comandos y archivos sin modificar el sistema |
| `--list` | Imprime el inventario completo de qué se instala/guarda y qué se excluye |
| `--only-configs` | Despliega únicamente dotfiles, Waybar, scripts y wallpapers |
| `--only-packages` | Instala únicamente paquetes (`pacman`, `paru`/AUR y `cargo`) |
| `--no-nvidia` | Omite los paquetes de drivers NVIDIA |
| `--no-steam` | Omite el cliente `steam` y `skwd-deck-steamworks-bin` |
| `--no-cargo` | Omite `cargo install tauri-cli` |
| `--no-services` | Omite habilitar servicios `systemd` y cambiar el shell a Zsh |

> **Backups:** Antes de sobrescribir archivos existentes en `$HOME` o `~/.config`, `install.rs` guarda una copia automática en `~/.dotfiles-backup-<timestamp>/`.

---

## Estructura del repositorio

```text
Dotfiles/
├── install.rs                  # Instalador standalone en Rust (0 dependencias externas)
├── Cargo.toml                  # Permite ejecutar también con `cargo run`
├── INVENTORY.md                # Lista detallada de qué se guarda y qué NO se guarda
├── configs/
│   ├── zsh/.zshrc              # Tu Zsh + ForgeSH fetch + plugins
│   ├── niri/config.kdl         # Niri para Arch puro
│   ├── waybar/                 # Barra flotante minimalista oscura (config.jsonc + style.css)
│   ├── fuzzel/fuzzel.ini       # Lanzador minimalista oscuro
│   ├── mako/config             # Notificaciones minimalistas oscuras
│   ├── hypr/hyprlock.conf      # Pantalla de bloqueo minimalista oscura
│   ├── kitty/kitty.conf        # Kitty minimalista oscuro + zsh
│   ├── skwd-wall-v2/           # Config + plantillas matugen
│   ├── wpaperd/config.toml     # Fallback de wallpaper (espada.png)
│   ├── nvim/                   # Neovim (init.lua + lazy-lock.json)
│   ├── topgrade/topgrade.toml  # Configuración de topgrade
│   ├── fish/config.fish        # Configuración de fish
│   ├── zed/settings.json       # Configuración guardada de Zed
│   └── code/settings.json      # Configuración guardada de VS Code
├── scripts/
│   ├── power-menu.sh           # Menú de apagado con Fuzzel (Mod+Esc)
│   └── clipboard-menu.sh       # Historial de portapapeles con cliphist + Fuzzel (Mod+V)
└── wallpapers/
    └── espada.png              # Tu fondo en ~/Pictures/espada.png
```

---

## Pasos posteriores en Arch puro

1. **Habilitar `[multilib]` (si usarás Steam Workshop con Skwd Wall v2):** descomenta `[multilib]` e `Include = /etc/pacman.d/mirrorlist` en `/etc/pacman.conf` y ejecuta `sudo pacman -Sy`.
2. **Iniciar Niri desde `greetd`:** edita `/etc/greetd/config.toml` con:
   ```toml
   [default_session]
   command = "tuigreet --cmd niri-session"
   user = "greeter"
   ```
   y habilita `sudo systemctl enable greetd`.
3. **Fondos de Wallpaper Engine (opcional):** por su tamaño (~267 MB) no se subieron a Git. Si quieres llevarlos sin volver a descargarlos, respalda localmente `~/.local/share/Steam/steamapps/workshop/content/431960`.

Ver la lista completa de elementos incluidos y excluidos en [INVENTORY.md](./INVENTORY.md).
