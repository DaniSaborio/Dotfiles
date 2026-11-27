#START APPS--------------------------------------------
forgesh_fetch() {
	emulate -L zsh
	local rst=$'\e[0m' bold=$'\e[1m'
	local c_ora=$'\e[38;2;255;123;28m'
	local c_yel=$'\e[38;2;255;209;59m'
	local c_red=$'\e[38;2;255;77;109m'
	local c_cyn=$'\e[38;2;0;210;255m'
	local c_ind=$'\e[38;2;99;102;241m'
	local c_grn=$'\e[38;2;20;241;201m'
	local c_mag=$'\e[38;2;200;29;245m'
	local c_pur=$'\e[38;2;123;44;191m'
	local c_sec=$'\e[38;2;161;161;170m'
	local c_mut=$'\e[38;2;113;113;122m'
	local c_wht=$'\e[38;2;255;255;255m'

	# Emblema pixel art 12x12 de ForgeSH (llama + yunque en medios bloques Truecolor)
	local -a anvil=(
		$'    \e[38;2;255;123;28m▄\e[38;2;255;224;71m█\e[38;2;255;123;28m▄\e[0m \e[38;2;0;210;255m▀\e[0m   '
		$'   \e[38;2;255;77;109m█\e[38;2;255;123;28m█\e[38;2;255;224;71m██\e[38;2;255;123;28m█\e[38;2;255;77;109m▄\e[0m   '
		$' \e[38;2;0;210;255m▀\e[0m  \e[38;2;255;77;109m▀\e[38;2;255;123;28m▀▀\e[38;2;255;77;109m▀\e[0m    '
		$'\e[38;2;224;230;245m▄\e[38;2;224;230;245m\e[48;2;138;148;176m▀▀▀▀▀▀▀▀▀▀\e[0m\e[38;2;138;148;176m▄\e[0m'
		$'  \e[38;2;78;86;114m▀\e[38;2;138;148;176m▀████▀▀\e[38;2;78;86;114m▀\e[0m '
		$'  \e[38;2;78;86;114m▄\e[38;2;138;148;176m\e[48;2;78;86;114m▀▀▀▀▀▀\e[0m\e[38;2;78;86;114m▄\e[0m  '
	)

	# Logotipo pixel art FORGESH (FORGE fuego + SH cian/índigo)
	local -a wordmark=(
		$'\e[38;2;255;218;74m\e[48;2;255;168;44m▀\e[0m\e[38;2;255;218;74m▀▀\e[0m \e[38;2;255;218;74m\e[48;2;255;168;44m▀\e[0m\e[38;2;255;218;74m▀\e[38;2;255;218;74m\e[48;2;255;168;44m▀\e[0m \e[38;2;255;218;74m\e[48;2;255;168;44m▀\e[0m\e[38;2;255;218;74m▀\e[38;2;255;168;44m▄\e[0m \e[38;2;255;218;74m\e[48;2;255;168;44m▀\e[0m\e[38;2;255;218;74m▀▀▀\e[0m \e[38;2;255;218;74m\e[48;2;255;168;44m▀\e[0m\e[38;2;255;218;74m▀▀\e[0m \e[38;2;0;230;255m\e[48;2;0;210;255m▀\e[0m\e[38;2;0;230;255m▀▀\e[0m \e[38;2;0;230;255m\e[48;2;0;210;255m▀\e[0m \e[38;2;0;230;255m\e[48;2;0;210;255m▀\e[0m'
		$'\e[38;2;255;123;28m\e[48;2;255;96;62m▀\e[0m\e[38;2;255;123;28m▀\e[0m  \e[38;2;255;123;28m\e[48;2;255;96;62m▀\e[0m \e[38;2;255;123;28m\e[48;2;255;96;62m▀\e[0m \e[38;2;255;123;28m\e[48;2;255;96;62m▀\e[0m\e[38;2;255;123;28m▀\e[38;2;255;96;62m▄\e[0m \e[38;2;255;123;28m\e[48;2;255;96;62m▀\e[0m \e[38;2;255;123;28m▀\e[38;2;255;123;28m\e[48;2;255;96;62m▀\e[0m \e[38;2;255;123;28m\e[48;2;255;96;62m▀\e[0m\e[38;2;255;123;28m▀\e[0m  \e[38;2;56;176;252m▀▀\e[38;2;56;176;252m\e[48;2;99;132;246m▀\e[0m \e[38;2;56;176;252m\e[48;2;99;132;246m▀\e[0m\e[38;2;56;176;252m▀\e[38;2;56;176;252m\e[48;2;99;132;246m▀\e[0m'
		$'\e[38;2;255;77;109m▀\e[0m   \e[38;2;255;77;109m▀▀▀\e[0m \e[38;2;255;77;109m▀\e[0m \e[38;2;255;77;109m▀\e[0m \e[38;2;255;77;109m▀▀▀▀\e[0m \e[38;2;255;77;109m▀▀▀\e[0m \e[38;2;124;108;245m▀▀▀\e[0m \e[38;2;124;108;245m▀\e[0m \e[38;2;124;108;245m▀\e[0m'
	)

	# Datos del sistema en lectura rápida estilo fastfetch
	local os_name="Linux" line
	if [[ -r /etc/os-release ]]; then
		while IFS= read -r line; do
			if [[ "$line" == PRETTY_NAME=* ]]; then
				os_name="${line#PRETTY_NAME=}"
				os_name="${os_name//\"/}"
				break
			fi
		done < /etc/os-release
	fi

	local arch="$(uname -m)"
	local kernel="$(uname -r)"

	local host_model=""
	if [[ -r /sys/devices/virtual/dmi/id/product_name ]]; then
		host_model="${$(< /sys/devices/virtual/dmi/id/product_name)%%$'\n'*}"
	fi

	# Uptime
	local up_str="0m"
	if [[ -r /proc/uptime ]]; then
		local up_sec="${$(< /proc/uptime)%%.*}"
		local up_d=$(( up_sec / 86400 ))
		local up_h=$(( (up_sec % 86400) / 3600 ))
		local up_m=$(( (up_sec % 3600) / 60 ))
		if (( up_d > 0 )); then
			up_str="${up_d}d ${up_h}h ${up_m}m"
		elif (( up_h > 0 )); then
			up_str="${up_h}h ${up_m}m"
		else
			up_str="${up_m}m"
		fi
	fi

	# Paquetes instalados (pacman / flatpak)
	local pkg_str=""
	local -a _pac_pkgs=(/var/lib/pacman/local/*(N/))
	if (( $#_pac_pkgs > 0 )); then
		pkg_str="${#_pac_pkgs} (pacman)"
	fi
	local -a _flat_pkgs=(/var/lib/flatpak/app/*(N/) ~/.local/share/flatpak/app/*(N/))
	if (( $#_flat_pkgs > 0 )); then
		pkg_str="${pkg_str:+${pkg_str}, }${#_flat_pkgs} (flatpak)"
	fi

	# Terminal y entorno gráfico (DE / WM + sesión)
	local term_name="${TERM_PROGRAM:-${KITTY_WINDOW_ID:+kitty}}"
	[[ -z "$term_name" && -n "$ALACRITTY_WINDOW_ID" ]] && term_name="alacritty"
	[[ -z "$term_name" && -n "$GHOSTTY_RESOURCES_DIR" ]] && term_name="ghostty"
	[[ -z "$term_name" ]] && term_name="${TERM:-tty}"

	local de_wm="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-${HYPRLAND_INSTANCE_SIGNATURE:+Hyprland}}}"
	local sess_type="${XDG_SESSION_TYPE:-${WAYLAND_DISPLAY:+wayland}}"
	local desktop_str=""
	if [[ -n "$de_wm" ]]; then
		desktop_str="${de_wm}${sess_type:+ (${sess_type})}"
	elif [[ -n "$sess_type" ]]; then
		desktop_str="${sess_type}"
	fi

	# CPU (modelo, hilos y carga)
	local cpu_model="" cpu_cores=0
	if [[ -r /proc/cpuinfo ]]; then
		while IFS= read -r line; do
			case "$line" in
				processor*) (( cpu_cores++ )) ;;
				"model name"*)
					if [[ -z "$cpu_model" ]]; then
						cpu_model="${line#*: }"
						cpu_model="${cpu_model%% with *}"
						cpu_model="${cpu_model//\(R\)/}"
						cpu_model="${cpu_model//\(TM\)/}"
						cpu_model="${cpu_model//CPU /}"
					fi
					;;
			esac
		done < /proc/cpuinfo
	fi
	local load_1m=""
	if [[ -r /proc/loadavg ]]; then
		load_1m="${$(< /proc/loadavg)%% *}"
	fi
	local cpu_str="${cpu_model:-CPU}"
	(( cpu_cores > 0 )) && cpu_str+=" (${cpu_cores})"
	[[ -n "$load_1m" ]] && cpu_str+=" ${c_mut}·${rst} ${c_sec}load${rst} ${c_wht}${load_1m}"

	# GPU(s) vía lspci (extrayendo el nombre comercial entre corchetes si existe)
	local gpu_str=""
	if (( $+commands[lspci] )); then
		local -a gpus=()
		local gl gname
		while IFS= read -r gl; do
			gname="${gl#*: }"
			if [[ "$gname" == *\[*\]* ]]; then
				gname="${gname##*\[}"
				gname="${gname%%\]*}"
			else
				gname="${gname%% \(rev *}"
			fi
			[[ -n "$gname" ]] && gpus+=("$gname")
		done < <(lspci 2>/dev/null | grep -iE 'vga|3d|display')
		(( $#gpus > 0 )) && gpu_str="${(j: · :)gpus}"
	fi

	# Memoria RAM y Swap
	local mem_str="n/a" swap_str=""
	if [[ -r /proc/meminfo ]]; then
		local mem_total=0 mem_avail=0 swap_total=0 swap_free=0 key val _
		while read -r key val _; do
			case "$key" in
				MemTotal:) mem_total=$val ;;
				MemAvailable:) mem_avail=$val ;;
				SwapTotal:) swap_total=$val ;;
				SwapFree:) swap_free=$val ;;
			esac
		done < /proc/meminfo
		if (( mem_total > 0 )); then
			local used_kb=$(( mem_total - mem_avail ))
			local used_mb=$(( used_kb / 1024 ))
			local total_mb=$(( mem_total / 1024 ))
			local u10=$(( used_mb * 10 / 1024 ))
			local t10=$(( total_mb * 10 / 1024 ))
			local pct=$(( used_kb * 100 / mem_total ))
			mem_str="$(( u10 / 10 )).$(( u10 % 10 )) / $(( t10 / 10 )).$(( t10 % 10 )) GiB (${pct}%)"
		fi
		if (( swap_total > 0 )); then
			local su_mb=$(( (swap_total - swap_free) / 1024 ))
			local st_mb=$(( swap_total / 1024 ))
			local su10=$(( su_mb * 10 / 1024 ))
			local st10=$(( st_mb * 10 / 1024 ))
			swap_str="$(( su10 / 10 )).$(( su10 % 10 )) / $(( st10 / 10 )).$(( st10 % 10 )) GiB"
		fi
	fi

	# Disco raíz (/)
	local disk_str=""
	local _df_line
	_df_line=$(df -h / 2>/dev/null | tail -n 1)
	if [[ -n "$_df_line" ]]; then
		local -a _df=(${=_df_line})
		# Maneja líneas con o sin nombre de dispositivo en la primera columna
		if (( $#_df >= 6 )); then
			disk_str="${_df[3]} / ${_df[2]} (${_df[5]})"
		elif (( $#_df == 5 )); then
			disk_str="${_df[2]} / ${_df[1]} (${_df[4]})"
		fi
	fi

	# Batería (si es portátil)
	local bat_str=""
	local -a _bats=(/sys/class/power_supply/BAT*(N/))
	if (( $#_bats > 0 )); then
		local bdir="${_bats[1]}"
		if [[ -r "${bdir}/capacity" ]]; then
			local bcap="${$(< "${bdir}/capacity")%%$'\n'*}"
			local bstat=""
			[[ -r "${bdir}/status" ]] && bstat="${$(< "${bdir}/status")%%$'\n'*}"
			case "$bstat" in
				Charging) bstat="Cargando" ;;
				Discharging) bstat="Descargando" ;;
				Full) bstat="Completa" ;;
				"Not charging") bstat="AC" ;;
			esac
			bat_str="${bcap}%${bstat:+ (${bstat})}"
		fi
	fi

	# IP local (si hay red activa)
	local ip_str=""
	if (( $+commands[ip] )); then
		ip_str=$(ip -4 -o addr show scope global 2>/dev/null | awk 'NR==1 {sub(/\/.*/, "", $4); print $4}')
	fi

	local dir_disp="${PWD/#$HOME/~}"
	local palette="${c_ora}██${c_yel}██${c_red}██${c_mag}██${c_pur}██${c_ind}██${c_cyn}██${c_grn}██${rst}"

	# Lista dinámica de filas de información a la derecha del emblema
	local -a info=(
		"${wordmark[1]}"
		"${wordmark[2]}"
		"${wordmark[3]}"
		"${c_ora}━━━━━━━━━━━━${c_cyn}━━━━━━━━━━━━━━━━${rst}"
		"${bold}${c_wht}${USER}${c_mut}@${c_cyn}${HOST}${rst}"
		"${c_yel}OS         ${rst}${c_wht}${os_name} ${c_mut}(${arch})${rst}"
	)
	[[ -n "$host_model" ]] && info+=("${c_yel}Equipo     ${rst}${c_wht}${host_model}${rst}")
	info+=("${c_cyn}Kernel     ${rst}${c_wht}${kernel}${rst}")
	info+=("${c_cyn}Uptime     ${rst}${c_wht}${up_str}${rst}")
	[[ -n "$pkg_str" ]] && info+=("${c_grn}Paquetes   ${rst}${c_wht}${pkg_str}${rst}")
	info+=("${c_grn}Shell      ${rst}${c_wht}zsh ${ZSH_VERSION} ${c_mut}· ${c_sec}${term_name}${rst}")
	[[ -n "$desktop_str" ]] && info+=("${c_ind}Escritorio ${rst}${c_wht}${desktop_str}${rst}")
	info+=("${c_ora}CPU        ${rst}${c_wht}${cpu_str}${rst}")
	[[ -n "$gpu_str" ]] && info+=("${c_ora}GPU        ${rst}${c_wht}${gpu_str}${rst}")
	info+=("${c_red}Memoria    ${rst}${c_wht}${mem_str}${rst}${swap_str:+ ${c_mut}· swap ${swap_str}${rst}}")
	[[ -n "$disk_str" ]] && info+=("${c_red}Disco /    ${rst}${c_wht}${disk_str}${rst}")
	[[ -n "$bat_str" ]] && info+=("${c_mag}Batería    ${rst}${c_wht}${bat_str}${rst}")
	[[ -n "$ip_str" ]] && info+=("${c_pur}IP Local   ${rst}${c_wht}${ip_str}${rst}")
	info+=("${c_sec}Dir        ${rst}${c_cyn}${dir_disp}${rst}")
	info+=("${palette}")

	local total=$(( $#info > $#anvil ? $#info : $#anvil ))
	local idx left_col right_col
	print ""
	for (( idx = 1; idx <= total; idx++ )); do
		if (( idx <= $#anvil )); then
			left_col=" ${anvil[idx]}  "
		else
			left_col="               "
		fi
		right_col="${info[idx]:-}"
		print -r -- "${left_col}${right_col}"
	done
	print ""
}

alias fastfetch='forgesh_fetch'
if [[ -o interactive && -z "$FRAGUA_TERMINAL" ]]; then
	forgesh_fetch
fi

#PATH--------------------------------------------------
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.local/share/pnpm/bin:$PATH"

#ALIAS-------------------------------------------------
alias ls='eza'
alias cat='bat'
alias agy-auto='agy --dangerously-skip-permissions --mode auto'
alias skwd='skwd-wall-v2'
#BEEP--------------------------------------------------
setopt NO_BEEP              # Desactiva sonido al equivocarse en la linea de comandos
setopt NO_LIST_BEEP         # Desactiva sonido al pulsar Tab de forma ambigua o sin coincidencias
setopt NO_HIST_BEEP         # Desactiva sonido al buscar en el historial
#HISTORY-----------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt EXTENDED_HISTORY          # Guarda marcas de tiempo y duración del comando
setopt INC_APPEND_HISTORY        # Guarda cada comando inmediatamente al historial
setopt SHARE_HISTORY             # Comparte el historial entre todas las sesiones abiertas
setopt HIST_EXPIRE_DUPS_FIRST    # Si el historial se llena, expira duplicados primero
setopt HIST_IGNORE_DUPS          # No guarda comandos consecutivos idénticos
setopt HIST_IGNORE_ALL_DUPS      # Si un comando ya existe, elimina la ocurrencia anterior
setopt HIST_FIND_NO_DUPS         # No muestra duplicados al buscar en el historial
setopt HIST_IGNORE_SPACE         # No registra comandos que inicien con un espacio
setopt HIST_SAVE_NO_DUPS         # No guarda comandos duplicados en el archivo
setopt HIST_REDUCE_BLANKS        # Elimina espacios en blanco innecesarios
setopt HIST_VERIFY               # No ejecuta inmediatamente al usar expansiones de historial
#COMPLETION--------------------------------------------
autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select

#PLUGINS-----------------------------------------------
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
if [[ -f ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
	source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
elif [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
	source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# Predicciones case-insensitive (ignorar mayúsculas y minúsculas)
_zsh_autosuggest_strategy_history() {
	emulate -L zsh
	setopt EXTENDED_GLOB
	local prefix="${1//(#m)[\\*?[\]<>()|^~#]/\\$MATCH}"
	local pattern="((#i)$prefix*)"
	if [[ -n $ZSH_AUTOSUGGEST_HISTORY_IGNORE ]]; then
		pattern="($pattern)~($ZSH_AUTOSUGGEST_HISTORY_IGNORE)"
	fi
	typeset -g suggestion="${history[(r)$pattern]}"
}

_zsh_autosuggest_fetch_suggestion() {
	typeset -g suggestion
	local -a strategies
	local strategy
	strategies=(${=ZSH_AUTOSUGGEST_STRATEGY})

	for strategy in $strategies; do
		_zsh_autosuggest_strategy_$strategy "$1"
		setopt EXTENDED_GLOB
		[[ "$suggestion" != (#i)"$1"* ]] && unset suggestion
		[[ -n "$suggestion" ]] && break
	done
}

_zsh_autosuggest_suggest() {
	emulate -L zsh
	setopt EXTENDED_GLOB
	local suggestion="$1"

	if [[ -n "$suggestion" ]] && (( $#BUFFER )); then
		typeset -g _ZSH_AUTOSUGGEST_LAST_SUGGESTION="$suggestion"
		POSTDISPLAY="${suggestion#(#i)$BUFFER}"
	else
		unset _ZSH_AUTOSUGGEST_LAST_SUGGESTION
		POSTDISPLAY=
	fi
}

_zsh_autosuggest_accept() {
	local -i retval max_cursor_pos=$#BUFFER
	if [[ "$KEYMAP" = "vicmd" ]]; then
		max_cursor_pos=$((max_cursor_pos - 1))
	fi
	if (( $CURSOR != $max_cursor_pos || !$#POSTDISPLAY )); then
		_zsh_autosuggest_invoke_original_widget $@
		return
	fi
	setopt EXTENDED_GLOB
	if [[ -n "$_ZSH_AUTOSUGGEST_LAST_SUGGESTION" && "$_ZSH_AUTOSUGGEST_LAST_SUGGESTION" == (#i)"$BUFFER"* ]]; then
		BUFFER="$_ZSH_AUTOSUGGEST_LAST_SUGGESTION"
	else
		BUFFER="$BUFFER$POSTDISPLAY"
	fi
	POSTDISPLAY=
	_zsh_autosuggest_invoke_original_widget $@
	retval=$?
	CURSOR=$#BUFFER
	return $retval
}

_zsh_autosuggest_partial_accept() {
	local -i retval cursor_loc
	local original_buffer="$BUFFER"
	setopt EXTENDED_GLOB
	if [[ -n "$_ZSH_AUTOSUGGEST_LAST_SUGGESTION" && "$_ZSH_AUTOSUGGEST_LAST_SUGGESTION" == (#i)"$BUFFER"* ]]; then
		BUFFER="$_ZSH_AUTOSUGGEST_LAST_SUGGESTION"
	else
		BUFFER="$BUFFER$POSTDISPLAY"
	fi
	_zsh_autosuggest_invoke_original_widget $@
	retval=$?
	cursor_loc=$CURSOR
	if [[ "$KEYMAP" = "vicmd" ]]; then
		cursor_loc=$((cursor_loc + 1))
	fi
	if (( $cursor_loc > $#original_buffer )); then
		POSTDISPLAY="${BUFFER[$(($cursor_loc + 1)),$#BUFFER]}"
		BUFFER="${BUFFER[1,$cursor_loc]}"
	else
		BUFFER="$original_buffer"
	fi
	return $retval
}

_zsh_autosuggest_execute() {
	setopt EXTENDED_GLOB
	if [[ -n "$_ZSH_AUTOSUGGEST_LAST_SUGGESTION" && "$_ZSH_AUTOSUGGEST_LAST_SUGGESTION" == (#i)"$BUFFER"* ]]; then
		BUFFER="$_ZSH_AUTOSUGGEST_LAST_SUGGESTION"
	else
		BUFFER="$BUFFER$POSTDISPLAY"
	fi
	POSTDISPLAY=
	_zsh_autosuggest_invoke_original_widget "accept-line"
}

_zsh_autosuggest_clear() {
	POSTDISPLAY=
	unset _ZSH_AUTOSUGGEST_LAST_SUGGESTION
	_zsh_autosuggest_invoke_original_widget $@
}

if [[ -f ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
	source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
	source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
