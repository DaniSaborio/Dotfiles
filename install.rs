// install.rs — Instalador standalone en Rust (sin dependencias externas) para migrar
// de Emaki Linux a Arch Linux puro con Niri + barra estilo Emaki (Waybar) + Zsh + Skwd Wallpapers.
//
// Compilar y ejecutar:
//   rustc install.rs -O -o arch-install && ./arch-install
// O con Cargo:
//   cargo run --release -- [opciones]

use std::env;
use std::fs;
use std::io;
use std::os::unix::fs::{symlink, PermissionsExt};
use std::path::{Path, PathBuf};
use std::process::{Command, ExitCode};
use std::time::{SystemTime, UNIX_EPOCH};

// ── Paquetes Oficiales de Arch Linux (core / extra) ─────────────────────────

const PACMAN_DESKTOP: &[&str] = &[
    // Compositor Niri + barra y utilidades estilo Emaki en Arch puro
    "niri",
    "xwayland-satellite",
    "waybar",
    "fuzzel",
    "mako",
    "hyprlock",
    "swayidle",
    "polkit-gnome",
    "xdg-desktop-portal-gnome",
    "xdg-desktop-portal-gtk",
    // Wallpapers, portapapeles, capturas y utilidades Wayland
    "wpaperd",
    "wl-clipboard",
    "cliphist",
    "grim",
    "slurp",
    "wlsunset",
    "udiskie",
    // Audio, brillo, energía y red
    "pipewire",
    "pipewire-pulse",
    "wireplumber",
    "alsa-utils",
    "rtkit",
    "playerctl",
    "brightnessctl",
    "power-profiles-daemon",
    "upower",
    "networkmanager",
    "bluez",
    "bluez-utils",
    "blueman",
    "wpa_supplicant",
    "wireless-regdb",
    // Greeter, temas, íconos y fuentes
    "greetd",
    "greetd-tuigreet",
    "qt6ct",
    "breeze-icons",
    "adwaita-icon-theme",
    "appmenu-gtk-module",
    "libappindicator",
    "kwallet",
    "kwallet-pam",
    "noto-fonts",
    "noto-fonts-emoji",
    "ttf-iosevka-nerd",
    "terminus-font",
    // Archivos y multimedia
    "dolphin",
    "ffmpegthumbs",
    "kdegraphics-thumbnailers",
    "kimageformats",
    "libjxl",
    "imagemagick",
    "ffmpeg",
    "sox",
];

const PACMAN_SHELL_CLI: &[&str] = &[
    "kitty",
    "zsh",
    "zsh-autosuggestions",
    "zsh-syntax-highlighting",
    "fish",
    "git",
    "base-devel",
    "neovim",
    "lazygit",
    "yazi",
    "eza",
    "bat",
    "fd",
    "tree",
    "less",
    "jq",
    "wget",
    "zip",
    "unzip",
    "fastfetch",
    "btop",
    "gtop",
    "rclone",
    "inotify-tools",
    "openssh",
    "sshpass",
    "tailscale",
    "ansible",
    "baobab",
    "ntfs-3g",
    "pacman-contrib",
    "reflector",
    "gemini-cli",
];

const PACMAN_DEV: &[&str] = &[
    "rust",
    "go",
    "nodejs",
    "pnpm",
    "python",
    "fvm",
    "cmake",
    "ninja",
    "webkit2gtk-4.1",
];

const PACMAN_APPS: &[&str] = &[
    "firefox",
    "discord",
    "obsidian",
    "libresprite",
    "virtualbox",
    "virtualbox-host-dkms",
    "libvirt",
    "dnsmasq",
];

const PACMAN_SYSTEM: &[&str] = &[
    "amd-ucode",
    "btrfs-progs",
    "snapper",
    "snap-pac",
    "grub-btrfs",
    "zram-generator",
];

const PACMAN_NVIDIA: &[&str] = &[
    "nvidia-open",
    "nvidia-utils",
    "nvidia-prime",
    "libva-nvidia-driver",
];

// Solo el cliente de Steam (NO juegos) para el backend de Wallpaper Engine en Skwd Wall v2
const PACMAN_STEAM_CLIENT: &[&str] = &["steam"];

// ── Paquetes AUR (instalados con paru) ──────────────────────────────────────

const AUR_PACKAGES: &[&str] = &[
    // Wallpapers (Skwd Wall v2)
    "skwd-wall-v2-bin",
    // Herramientas CLI y dev
    "antigravity-cli",
    "coil-cli",
    "topgrade",
    "vagrant",
    "wl-screenrec",
    // Apps y utilidades
    "localsend",
    "azahar",
    // GNS3 (redes y laboratorios)
    "gns3-gui",
    "gns3-server",
    "dynamips",
    "ubridge",
    "vpcs",
];

const AUR_STEAMWORKS_WALLPAPER: &[&str] = &["skwd-deck-steamworks-bin"];

// ── Binarios de Cargo ───────────────────────────────────────────────────────

const CARGO_BINARIES: &[(&str, &str)] = &[("cargo-tauri", "tauri-cli")];

// ── Servicios systemd ───────────────────────────────────────────────────────

const SYSTEM_SERVICES: &[&str] = &[
    "NetworkManager.service",
    "bluetooth.service",
    "libvirtd.service",
    "tailscaled.service",
    "power-profiles-daemon.service",
    "fstrim.timer",
    "paccache.timer",
];

const USER_SERVICES: &[&str] = &["skwd-walld.service"];

// ── Excluidos (documentados para --list) ────────────────────────────────────

const EXCLUDED_SUMMARY: &[(&str, &str)] = &[
    (
        "Juegos de Steam y librerías",
        "Cyberpunk 2077, Brawlhalla, For The King II, Stardew Valley, Tabletop Simulator, ~/.local/share/Steam",
    ),
    (
        "Copias de Office de Artcraft",
        "wordcraft-bin, gridcraft-bin, deckcraft-bin, craft-fonts y sus configs",
    ),
    (
        "Java y dependientes de Java",
        "jdk-openjdk, java-runtime-common, java-environment-common, sklauncher-bin (Minecraft), jadx, apktool",
    ),
    (
        "Paquetes propios de Emaki",
        "emaki, emaki-config, emaki-desktop, emaki-themes, emaki-nvidia, niri-emaki, quickshell-emaki, emaki-font-iosevka",
    ),
    (
        "Secretos y datos privados",
        "~/.ssh, rclone.conf, kwalletd, .claude.json, .gemini, discord/obsidian/firefox perfiles, .zsh_history",
    ),
];

// ── Opciones CLI ────────────────────────────────────────────────────────────

#[derive(Default)]
struct Options {
    dry_run: bool,
    only_configs: bool,
    only_packages: bool,
    no_nvidia: bool,
    no_steam: bool,
    no_cargo: bool,
    no_services: bool,
    list_only: bool,
    help: bool,
}

fn parse_args() -> Result<Options, String> {
    let mut opts = Options::default();
    for arg in env::args().skip(1) {
        match arg.as_str() {
            "--dry-run" => opts.dry_run = true,
            "--only-configs" => opts.only_configs = true,
            "--only-packages" => opts.only_packages = true,
            "--no-nvidia" => opts.no_nvidia = true,
            "--no-steam" => opts.no_steam = true,
            "--no-cargo" => opts.no_cargo = true,
            "--no-services" => opts.no_services = true,
            "--list" => opts.list_only = true,
            "-h" | "--help" => opts.help = true,
            other => return Err(format!("Opción desconocida: {other}")),
        }
    }
    if opts.only_configs && opts.only_packages {
        return Err("No puedes usar --only-configs y --only-packages al mismo tiempo.".into());
    }
    Ok(opts)
}

fn print_help() {
    println!(
        r#"Arch Puro Dotfiles & Package Installer (migración desde Emaki)

USO:
  rustc install.rs -O -o arch-install && ./arch-install [OPCIONES]
  cargo run --release -- [OPCIONES]

OPCIONES:
  --dry-run         Muestra todo lo que se haría sin ejecutar cambios reales
  --list            Muestra la lista completa de qué se instala/guarda y qué se excluye
  --only-configs    Solo copia dotfiles, barra estilo Emaki, scripts y wallpapers
  --only-packages   Solo instala paquetes (pacman, AUR, cargo), omite dotfiles
  --no-nvidia       Omite drivers NVIDIA (nvidia-open, nvidia-prime, etc.)
  --no-steam        Omite el cliente Steam y el backend skwd-deck-steamworks-bin
  --no-cargo        Omite binarios de Cargo (tauri-cli)
  --no-services     Omite activación de servicios systemd y cambio de shell
  -h, --help        Muestra esta ayuda
"#
    );
}

fn print_inventory(opts: &Options) {
    println!("==================================================================");
    println!("  INVENTARIO DE MIGRACIÓN -> ARCH LINUX PURO");
    println!("==================================================================\n");

    println!("[+] PAQUETES OFICIALES (pacman)");
    println!("  Desktop / Niri / Waybar Emaki ({}):", PACMAN_DESKTOP.len());
    println!("    {}\n", PACMAN_DESKTOP.join(", "));
    println!("  Shell / CLI ({}):", PACMAN_SHELL_CLI.len());
    println!("    {}\n", PACMAN_SHELL_CLI.join(", "));
    println!("  Desarrollo ({}):", PACMAN_DEV.len());
    println!("    {}\n", PACMAN_DEV.join(", "));
    println!("  Aplicaciones ({}):", PACMAN_APPS.len());
    println!("    {}\n", PACMAN_APPS.join(", "));
    println!("  Sistema / Btrfs ({}):", PACMAN_SYSTEM.len());
    println!("    {}\n", PACMAN_SYSTEM.join(", "));
    if !opts.no_nvidia {
        println!("  NVIDIA ({}):", PACMAN_NVIDIA.len());
        println!("    {}\n", PACMAN_NVIDIA.join(", "));
    }
    if !opts.no_steam {
        println!("  Steam Client (solo para Skwd Wallpaper Engine, SIN juegos):");
        println!("    {}\n", PACMAN_STEAM_CLIENT.join(", "));
    }

    println!("[+] PAQUETES AUR (paru)");
    println!("  Base AUR ({}):", AUR_PACKAGES.len());
    println!("    {}", AUR_PACKAGES.join(", "));
    if !opts.no_steam {
        println!("  Skwd Steamworks (wallpapers): {}", AUR_STEAMWORKS_WALLPAPER.join(", "));
    }
    println!();

    if !opts.no_cargo {
        println!("[+] BINARIOS DE CARGO");
        for (bin, crate_name) in CARGO_BINARIES {
            println!("    {bin} (crate: {crate_name})");
        }
        println!();
    }

    println!("[+] CONFIGS Y ASSETS GUARDADOS EN ESTE REPO");
    println!("  - ~/.zshrc (ForgeSH fetch + aliases + historial + predicciones case-insensitive)");
    println!("  - ~/.config/niri/config.kdl (standalone para Arch puro + monitores DP-2/eDP-1 + atajos)");
    println!("  - ~/.config/waybar/{{config.jsonc,style.css}} (barra flotante estilo Emaki)");
    println!("  - ~/.config/fuzzel/fuzzel.ini, ~/.config/mako/config, ~/.config/hypr/hyprlock.conf");
    println!("  - ~/.config/kitty/kitty.conf (tema Emaki incluido sin depender de /usr/share/emaki)");
    println!("  - ~/.config/skwd-wall-v2/ (config.json + plantillas matugen)");
    println!("  - ~/.config/wpaperd/config.toml");
    println!("  - ~/.config/nvim/{{init.lua,lazy-lock.json}}");
    println!("  - ~/.config/qt6ct/{{qt6ct.conf,colors/emaki.conf}}");
    println!("  - ~/.config/topgrade.toml, ~/.config/fish/config.fish");
    println!("  - ~/.config/zed/settings.json, ~/.config/Code/User/settings.json");
    println!("  - ~/.local/bin/{{power-menu.sh,clipboard-menu.sh}}");
    println!("  - ~/Pictures/Wallpapers/{{espada.png,emaki-ring.png}}\n");

    println!("[-] EXCLUIDOS INTENCIONALMENTE");
    for (category, details) in EXCLUDED_SUMMARY {
        println!("  - {category}: {details}");
    }
    println!();
}

// ── Utilidades de ejecución y sistema de archivos ───────────────────────────

fn is_root() -> bool {
    if let Ok(output) = Command::new("id").arg("-u").output() {
        return String::from_utf8_lossy(&output.stdout).trim() == "0";
    }
    false
}

fn command_exists(cmd: &str) -> bool {
    Command::new("sh")
        .args(["-c", &format!("command -v {cmd} >/dev/null 2>&1")])
        .status()
        .map(|s| s.success())
        .unwrap_or(false)
}

fn run_cmd(program: &str, args: &[&str], dry_run: bool) -> Result<(), String> {
    let preview = format!("{} {}", program, args.join(" "));
    if dry_run {
        println!("  [dry-run] {preview}");
        return Ok(());
    }
    println!("  -> {preview}");
    let status = Command::new(program)
        .args(args)
        .status()
        .map_err(|e| format!("No se pudo ejecutar '{program}': {e}"))?;
    if !status.success() {
        return Err(format!("El comando falló ({status}): {preview}"));
    }
    Ok(())
}

fn multilib_enabled() -> bool {
    match fs::read_to_string("/etc/pacman.conf") {
        Ok(content) => content
            .lines()
            .any(|line| line.trim() == "[multilib]"),
        Err(_) => false,
    }
}

fn repo_root() -> Result<PathBuf, String> {
    let cwd = env::current_dir().map_err(|e| format!("Error leyendo directorio actual: {e}"))?;
    if cwd.join("configs").is_dir() && cwd.join("wallpapers").is_dir() {
        return Ok(cwd);
    }
    if let Ok(exe) = env::current_exe() {
        if let Some(dir) = exe.parent() {
            if dir.join("configs").is_dir() && dir.join("wallpapers").is_dir() {
                return Ok(dir.to_path_buf());
            }
        }
    }
    Err("Ejecuta este instalador desde la raíz del repositorio Dotfiles (donde están configs/ y wallpapers/).".into())
}

fn backup_if_exists(dst: &Path, backup_root: &Path, home: &Path, dry_run: bool) -> Result<(), String> {
    if !dst.exists() && dst.symlink_metadata().is_err() {
        return Ok(());
    }
    let rel = dst.strip_prefix(home).unwrap_or(dst);
    let backup_dst = backup_root.join(rel);
    if dry_run {
        println!("  [dry-run] backup {} -> {}", dst.display(), backup_dst.display());
        return Ok(());
    }
    if let Some(parent) = backup_dst.parent() {
        fs::create_dir_all(parent)
            .map_err(|e| format!("Error creando directorio de backup {}: {e}", parent.display()))?;
    }
    fs::rename(dst, &backup_dst).or_else(|_| {
        // Fallback si está en otro filesystem o es directorio
        copy_recursive(dst, &backup_dst)?;
        if dst.is_dir() && !dst.is_symlink() {
            fs::remove_dir_all(dst)
        } else {
            fs::remove_file(dst)
        }
    }).map_err(|e| format!("Error respaldando {}: {e}", dst.display()))?;
    Ok(())
}

fn copy_recursive(src: &Path, dst: &Path) -> io::Result<()> {
    if src.is_dir() {
        fs::create_dir_all(dst)?;
        for entry in fs::read_dir(src)? {
            let entry = entry?;
            copy_recursive(&entry.path(), &dst.join(entry.file_name()))?;
        }
    } else {
        if let Some(parent) = dst.parent() {
            fs::create_dir_all(parent)?;
        }
        fs::copy(src, dst)?;
    }
    Ok(())
}

fn deploy_file(
    src: &Path,
    dst: &Path,
    backup_root: &Path,
    home: &Path,
    render_home: bool,
    executable: bool,
    dry_run: bool,
) -> Result<(), String> {
    if !src.exists() {
        return Err(format!("Archivo fuente faltante: {}", src.display()));
    }
    backup_if_exists(dst, backup_root, home, dry_run)?;
    if dry_run {
        println!("  [dry-run] instalar {} -> {}", src.display(), dst.display());
        return Ok(());
    }
    if let Some(parent) = dst.parent() {
        fs::create_dir_all(parent)
            .map_err(|e| format!("Error creando {}: {e}", parent.display()))?;
    }
    if render_home {
        let content = fs::read_to_string(src)
            .map_err(|e| format!("Error leyendo {}: {e}", src.display()))?;
        let rendered = content.replace("__HOME__", &home.to_string_lossy());
        fs::write(dst, rendered)
            .map_err(|e| format!("Error escribiendo {}: {e}", dst.display()))?;
    } else {
        fs::copy(src, dst)
            .map_err(|e| format!("Error copiando {} -> {}: {e}", src.display(), dst.display()))?;
    }
    if executable {
        let mut perms = fs::metadata(dst)
            .map_err(|e| format!("Error leyendo permisos de {}: {e}", dst.display()))?
            .permissions();
        perms.set_mode(0o755);
        fs::set_permissions(dst, perms)
            .map_err(|e| format!("Error aplicando +x a {}: {e}", dst.display()))?;
    }
    println!("  [ok] {}", dst.display());
    Ok(())
}

fn deploy_dir(
    src: &Path,
    dst: &Path,
    backup_root: &Path,
    home: &Path,
    dry_run: bool,
) -> Result<(), String> {
    if !src.is_dir() {
        return Err(format!("Directorio fuente faltante: {}", src.display()));
    }
    backup_if_exists(dst, backup_root, home, dry_run)?;
    if dry_run {
        println!("  [dry-run] copiar dir {} -> {}", src.display(), dst.display());
        return Ok(());
    }
    copy_recursive(src, dst)
        .map_err(|e| format!("Error copiando dir {} -> {}: {e}", src.display(), dst.display()))?;
    println!("  [ok] {}/", dst.display());
    Ok(())
}

// ── Fases de instalación ────────────────────────────────────────────────────

fn install_pacman_packages(opts: &Options) -> Result<(), String> {
    println!("\n==> [1/5] Instalando paquetes oficiales con pacman...");
    let mut pkgs: Vec<&str> = Vec::new();
    pkgs.extend_from_slice(PACMAN_DESKTOP);
    pkgs.extend_from_slice(PACMAN_SHELL_CLI);
    pkgs.extend_from_slice(PACMAN_DEV);
    pkgs.extend_from_slice(PACMAN_APPS);
    pkgs.extend_from_slice(PACMAN_SYSTEM);

    if !opts.no_nvidia {
        pkgs.extend_from_slice(PACMAN_NVIDIA);
    } else {
        println!("  [info] Omitiendo drivers NVIDIA (--no-nvidia).");
    }

    if !opts.no_steam {
        if multilib_enabled() || opts.dry_run {
            pkgs.extend_from_slice(PACMAN_STEAM_CLIENT);
        } else {
            println!("  [aviso] [multilib] no está habilitado en /etc/pacman.conf; omitiendo 'steam'.");
            println!("          Habilita [multilib] si deseas usar Steam Workshop con Skwd Wall v2.");
        }
    } else {
        println!("  [info] Omitiendo cliente Steam (--no-steam).");
    }

    let mut args = vec!["pacman", "-Syu", "--needed", "--noconfirm"];
    args.extend(pkgs);
    run_cmd("sudo", &args, opts.dry_run)
}

fn ensure_paru(opts: &Options) -> Result<(), String> {
    if command_exists("paru") {
        println!("  [ok] paru ya está instalado.");
        return Ok(());
    }
    println!("  [info] paru no encontrado; compilando paru-bin desde AUR...");
    let build_dir = "/tmp/paru-bin-bootstrap";
    run_cmd("rm", &["-rf", build_dir], opts.dry_run)?;
    run_cmd(
        "git",
        &["clone", "https://aur.archlinux.org/paru-bin.git", build_dir],
        opts.dry_run,
    )?;
    let cmd = format!("cd {build_dir} && makepkg -si --noconfirm");
    run_cmd("sh", &["-c", &cmd], opts.dry_run)?;
    run_cmd("rm", &["-rf", build_dir], opts.dry_run)?;
    Ok(())
}

fn install_aur_packages(opts: &Options) -> Result<(), String> {
    println!("\n==> [2/5] Instalando paquetes de AUR con paru...");
    ensure_paru(opts)?;

    let mut aur: Vec<&str> = AUR_PACKAGES.to_vec();
    if !opts.no_steam {
        aur.extend_from_slice(AUR_STEAMWORKS_WALLPAPER);
    }

    let mut args = vec!["-S", "--needed", "--noconfirm"];
    args.extend(aur);
    run_cmd("paru", &args, opts.dry_run)
}

fn install_cargo_binaries(home: &Path, opts: &Options) -> Result<(), String> {
    if opts.no_cargo {
        println!("\n==> [3/5] Omitiendo binarios de Cargo (--no-cargo).");
        return Ok(());
    }
    println!("\n==> [3/5] Instalando binarios de Cargo...");
    for (bin_name, crate_name) in CARGO_BINARIES {
        if command_exists(bin_name) || home.join(".cargo/bin").join(bin_name).exists() {
            println!("  [ok] {bin_name} ya está instalado.");
            continue;
        }
        run_cmd("cargo", &["install", crate_name], opts.dry_run)?;
    }
    Ok(())
}

fn deploy_configs(root: &Path, home: &Path, opts: &Options) -> Result<(), String> {
    println!("\n==> [4/5] Desplegando dotfiles, barra estilo Emaki, scripts y wallpapers...");
    let ts = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0);
    let backup_root = home.join(format!(".dotfiles-backup-{ts}"));
    let cfg = root.join("configs");
    let dst_cfg = home.join(".config");

    // Zsh
    deploy_file(
        &cfg.join("zsh/.zshrc"),
        &home.join(".zshrc"),
        &backup_root,
        home,
        false,
        false,
        opts.dry_run,
    )?;

    // Enlazar plugins de Zsh del sistema a ~/.zsh/ si aún no existen
    let zsh_dir = home.join(".zsh");
    for plugin in ["zsh-autosuggestions", "zsh-syntax-highlighting"] {
        let sys_path = PathBuf::from("/usr/share/zsh/plugins").join(plugin);
        let user_path = zsh_dir.join(plugin);
        if !user_path.exists() && (sys_path.exists() || opts.dry_run) {
            if opts.dry_run {
                println!(
                    "  [dry-run] symlink {} -> {}",
                    sys_path.display(),
                    user_path.display()
                );
            } else {
                fs::create_dir_all(&zsh_dir)
                    .map_err(|e| format!("Error creando ~/.zsh: {e}"))?;
                symlink(&sys_path, &user_path).map_err(|e| {
                    format!(
                        "Error creando symlink {} -> {}: {e}",
                        sys_path.display(),
                        user_path.display()
                    )
                })?;
                println!("  [ok] symlink {}", user_path.display());
            }
        }
    }

    // Configs de archivos individuales
    let file_mappings: &[(&str, PathBuf, bool, bool)] = &[
        ("niri/config.kdl", dst_cfg.join("niri/config.kdl"), false, false),
        ("waybar/config.jsonc", dst_cfg.join("waybar/config.jsonc"), false, false),
        ("waybar/style.css", dst_cfg.join("waybar/style.css"), false, false),
        ("fuzzel/fuzzel.ini", dst_cfg.join("fuzzel/fuzzel.ini"), false, false),
        ("mako/config", dst_cfg.join("mako/config"), false, false),
        ("hypr/hyprlock.conf", dst_cfg.join("hypr/hyprlock.conf"), false, false),
        ("kitty/kitty.conf", dst_cfg.join("kitty/kitty.conf"), false, false),
        ("wpaperd/config.toml", dst_cfg.join("wpaperd/config.toml"), true, false),
        ("qt6ct/qt6ct.conf", dst_cfg.join("qt6ct/qt6ct.conf"), true, false),
        ("qt6ct/colors/emaki.conf", dst_cfg.join("qt6ct/colors/emaki.conf"), false, false),
        ("nvim/init.lua", dst_cfg.join("nvim/init.lua"), false, false),
        ("nvim/lazy-lock.json", dst_cfg.join("nvim/lazy-lock.json"), false, false),
        ("zed/settings.json", dst_cfg.join("zed/settings.json"), false, false),
        ("code/settings.json", dst_cfg.join("Code/User/settings.json"), false, false),
        ("topgrade/topgrade.toml", dst_cfg.join("topgrade.toml"), false, false),
        ("fish/config.fish", dst_cfg.join("fish/config.fish"), false, false),
    ];

    for (rel_src, dst, render_home, exec) in file_mappings {
        deploy_file(
            &cfg.join(rel_src),
            dst,
            &backup_root,
            home,
            *render_home,
            *exec,
            opts.dry_run,
        )?;
    }

    // Skwd Wall v2 (config.json + plantillas matugen)
    deploy_dir(
        &cfg.join("skwd-wall-v2"),
        &dst_cfg.join("skwd-wall-v2"),
        &backup_root,
        home,
        opts.dry_run,
    )?;

    // Helper scripts (power menu + clipboard menu)
    for script in ["power-menu.sh", "clipboard-menu.sh"] {
        deploy_file(
            &root.join("scripts").join(script),
            &home.join(".local/bin").join(script),
            &backup_root,
            home,
            false,
            true,
            opts.dry_run,
        )?;
    }

    // Wallpapers
    let wall_dst = home.join("Pictures/Wallpapers");
    if opts.dry_run {
        println!("  [dry-run] instalar wallpapers/ -> {}/", wall_dst.display());
    } else {
        fs::create_dir_all(&wall_dst)
            .map_err(|e| format!("Error creando {}: {e}", wall_dst.display()))?;
        let entries = fs::read_dir(root.join("wallpapers"))
            .map_err(|e| format!("Error leyendo wallpapers/: {e}"))?;
        for entry in entries.flatten() {
            let src = entry.path();
            if src.is_file() {
                let target = wall_dst.join(entry.file_name());
                fs::copy(&src, &target)
                    .map_err(|e| format!("Error copiando wallpaper {}: {e}", src.display()))?;
                println!("  [ok] wallpaper {}", target.display());
            }
        }
    }

    if backup_root.exists() {
        println!("  [info] Respaldos previos guardados en: {}", backup_root.display());
    }
    Ok(())
}

fn configure_services_and_shell(opts: &Options) -> Result<(), String> {
    if opts.no_services {
        println!("\n==> [5/5] Omitiendo servicios systemd y shell (--no-services).");
        return Ok(());
    }
    println!("\n==> [5/5] Habilitando servicios systemd, grupos y Zsh por defecto...");

    for svc in SYSTEM_SERVICES {
        let check = Command::new("systemctl")
            .args(["cat", svc])
            .output()
            .map(|o| o.status.success())
            .unwrap_or(false);
        if check || opts.dry_run {
            let _ = run_cmd("sudo", &["systemctl", "enable", svc], opts.dry_run);
        } else {
            println!("  [skip] unidad no encontrada: {svc}");
        }
    }

    for usvc in USER_SERVICES {
        let check = Command::new("systemctl")
            .args(["--user", "cat", usvc])
            .output()
            .map(|o| o.status.success())
            .unwrap_or(false);
        if check || opts.dry_run {
            let _ = run_cmd("systemctl", &["--user", "enable", usvc], opts.dry_run);
        } else {
            println!("  [skip] unidad de usuario no encontrada: {usvc}");
        }
    }

    if let Ok(user) = env::var("USER") {
        for group in ["libvirt", "vboxusers"] {
            let group_exists = Command::new("getent")
                .args(["group", group])
                .output()
                .map(|o| o.status.success())
                .unwrap_or(false);
            if group_exists || opts.dry_run {
                let _ = run_cmd("sudo", &["usermod", "-aG", group, &user], opts.dry_run);
            }
        }
    }

    let current_shell = env::var("SHELL").unwrap_or_default();
    if !current_shell.ends_with("/zsh") && (Path::new("/usr/bin/zsh").exists() || opts.dry_run) {
        println!("  [info] Cambiando shell por defecto a /usr/bin/zsh...");
        let _ = run_cmd("chsh", &["-s", "/usr/bin/zsh"], opts.dry_run);
    }

    Ok(())
}

fn main() -> ExitCode {
    let opts = match parse_args() {
        Ok(o) => o,
        Err(e) => {
            eprintln!("Error: {e}\nUsa --help para ver las opciones disponibles.");
            return ExitCode::FAILURE;
        }
    };

    if opts.help {
        print_help();
        return ExitCode::SUCCESS;
    }

    if opts.list_only {
        print_inventory(&opts);
        return ExitCode::SUCCESS;
    }

    if is_root() && !opts.dry_run {
        eprintln!("Error: No ejecutes este instalador como root. Ejecútalo como tu usuario normal (usará sudo cuando haga falta).");
        return ExitCode::FAILURE;
    }

    let home = match env::var("HOME") {
        Ok(h) => PathBuf::from(h),
        Err(_) => {
            eprintln!("Error: No se pudo determinar $HOME.");
            return ExitCode::FAILURE;
        }
    };

    let root = match repo_root() {
        Ok(r) => r,
        Err(e) => {
            eprintln!("Error: {e}");
            return ExitCode::FAILURE;
        }
    };

    println!("==================================================================");
    println!("  Migración a Arch Linux Puro (Niri + Barra estilo Emaki)");
    if opts.dry_run {
        println!("  MODO SIMULACIÓN (--dry-run): no se realizarán cambios");
    }
    println!("==================================================================");

    let result = (|| -> Result<(), String> {
        if !opts.only_configs {
            install_pacman_packages(&opts)?;
            install_aur_packages(&opts)?;
            install_cargo_binaries(&home, &opts)?;
        }
        if !opts.only_packages {
            deploy_configs(&root, &home, &opts)?;
        }
        if !opts.only_configs {
            configure_services_and_shell(&opts)?;
        }
        Ok(())
    })();

    match result {
        Ok(()) => {
            println!("\n==> ¡Listo! Migración completada.");
            println!("    Siguientes pasos recomendados en Arch puro:");
            println!("    1. Configura /etc/greetd/config.toml para iniciar `niri-session` (o lanza `niri-session` desde TTY).");
            println!("    2. Reinicia sesión para activar Zsh, grupos (libvirt/vboxusers) y skwd-walld.service.");
            println!("    3. Si usas fondos de Wallpaper Engine en Skwd Wall v2, inicia sesión en Steam o copia tu respaldo de");
            println!("       ~/.local/share/Steam/steamapps/workshop/content/431960.");
            ExitCode::SUCCESS
        }
        Err(e) => {
            eprintln!("\n[ERROR] {e}");
            ExitCode::FAILURE
        }
    }
}
