# Dotfiles — Migración de Emaki a Arch Linux Puro

Repositorio de configuración e instalador en Rust (`install.rs`) para migrar tu entorno actual de **Emaki Linux** a **Arch Linux puro** manteniendo:

- **Compositor Niri** (`niri` oficial de Arch) con tus monitores (`DP-2` 2560x1440@200 y `eDP-1` 1920x1080@120), distribuciones de teclado (`latam,us,es`), tema oscuro cálido con bordes redondeados + blur y todos tus atajos personalizados.
- **Barra estilo Emaki en Arch puro** hecha con **Waybar** (3 islas flotantes estilo *liquid glass* oscuro: botón Arch rosa `#e780aa` + workspaces Niri a la izquierda, reloj + fecha al centro, y bandeja/teclado/red/bluetooth/audio/brillo/batería/apagado a la derecha), complementada con **Fuzzel**, **Mako** y **Hyprlock** con la misma paleta de Emaki.
- **Zsh** completo (tu `forgesh_fetch`, aliases, historial extendido y autosugerencias *case-insensitive*).
- **Wallpapers** (`skwd-wall-v2-bin`, `wpaperd`, plantillas `matugen`, y fondos locales).
- **Todos tus binarios/paquetes actuales**, **excluyendo** juegos de Steam, suite de Office de Artcraft (`wordcraft`, `gridcraft`, `deckcraft`) y Java (`jdk-openjdk`, `sklauncher`).

---

## Instalación rápida en Arch Linux puro

Una vez instalado Arch Linux base (con `git` y `rust`, o instalándolos con `sudo pacman -S git rust base-devel`):

```bash
git clone git@github.com:DaniSaborio/Dotfiles.git ~/Dotfiles
cd ~/Dotfiles

# Simular primero sin hacer cambios (recomendado)
rustc install.rs -O -o arch-install
./arch-install --dry-run

# Ejecutar instalación completa
./arch-install
```

También funciona directamente con Cargo:

```bash
cargo run --release -- --dry-run
cargo run --release
```

### Opciones de `install.rs`

| Flag | Descripción |
| :--- | :--- |
| `--dry-run` | Muestra todos los comandos y archivos que se copiarían sin modificar el sistema |
| `--list` | Imprime el inventario completo de qué se instala/guarda y qué se excluye |
| `--only-configs` | Despliega únicamente dotfiles, barra Waybar, scripts y wallpapers |
| `--only-packages` | Instala únicamente paquetes (`pacman`, `paru`/AUR y `cargo`) |
| `--no-nvidia` | Omite los paquetes de drivers NVIDIA |
| `--no-steam` | Omite el cliente `steam` y `skwd-deck-steamworks-bin` (si no usarás Wallpaper Engine Workshop) |
| `--no-cargo` | Omite `cargo install tauri-cli` |
| `--no-services` | Omite habilitar servicios `systemd` y cambiar el shell a Zsh |

> **Nota sobre backups:** Antes de sobrescribir cualquier archivo existente en `$HOME` o `~/.config`, `install.rs` guarda una copia automática en `~/.dotfiles-backup-<timestamp>/`.

---

## Estructura del repositorio

```text
Dotfiles/
├── install.rs                  # Instalador standalone en Rust (0 dependencias externas)
├── Cargo.toml                  # Permite ejecutar también con `cargo run`
├── INVENTORY.md                # Lista detallada de qué se guarda y qué NO se guarda
├── configs/
│   ├── zsh/.zshrc              # Tu Zsh + ForgeSH fetch + plugins
│   ├── niri/config.kdl         # Niri standalone para Arch puro
│   ├── waybar/                 # Barra flotante estilo Emaki (config.jsonc + style.css)
│   ├── fuzzel/fuzzel.ini       # Lanzador con paleta Emaki
│   ├── mako/config             # Notificaciones con paleta Emaki
│   ├── hypr/hyprlock.conf      # Pantalla de bloqueo con paleta Emaki
│   ├── kitty/kitty.conf        # Kitty con tema Emaki incluido
│   ├── skwd-wall-v2/           # Config + plantillas matugen
│   ├── wpaperd/config.toml     # Fallback de wallpaper
│   ├── nvim/                   # Neovim (init.lua + lazy-lock.json)
│   ├── qt6ct/                  # Paleta oscura Emaki para apps Qt6
│   ├── topgrade/topgrade.toml  # Configuración de topgrade
│   ├── fish/config.fish        # Configuración de fish
│   ├── zed/settings.json       # Configuración guardada de Zed
│   └── code/settings.json      # Configuración guardada de VS Code
├── scripts/
│   ├── power-menu.sh           # Menú de apagado con Fuzzel (Mod+Esc)
│   └── clipboard-menu.sh       # Historial de portapapeles con cliphist + Fuzzel (Mod+V)
└── wallpapers/
    ├── espada.png              # Tu fondo en ~/Pictures/espada.png
    └── emaki-ring.png          # Fondo activo de Emaki
```

---

## Pasos posteriores en Arch puro

1. **Habilitar `[multilib]` (si usarás Steam Workshop para Skwd Wall v2):** descomenta `[multilib]` e `Include = /etc/pacman.d/mirrorlist` en `/etc/pacman.conf` y ejecuta `sudo pacman -Sy`.
2. **Iniciar Niri desde `greetd`:** edita `/etc/greetd/config.toml` con:
   ```toml
   [default_session]
   command = "tuigreet --cmd niri-session"
   user = "greeter"
   ```
   y habilita `sudo systemctl enable greetd`.
3. **Fondos de Wallpaper Engine (opcional):** por su tamaño (~267 MB) los fondos descargados de Steam Workshop no se subieron a Git. Si quieres llevarlos sin volver a descargarlos, respalda localmente `~/.local/share/Steam/steamapps/workshop/content/431960`.

Ver la lista completa de elementos incluidos y excluidos en [INVENTORY.md](./INVENTORY.md).
