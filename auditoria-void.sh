#!/usr/bin/env bash
# Auditoria SOMENTE LEITURA do notebook Void Linux.
# Não instala, remove nem altera nada. Gera um relatório em ~/auditoria-AAAAMMDD-HHMM.txt
# Uso: sudo bash auditoria-void.sh   (sudo só é usado para ler SMART, dmidecode e dmesg)

OUT="${SUDO_USER:+/home/$SUDO_USER}"; OUT="${OUT:-$HOME}/auditoria-$(date +%Y%m%d-%H%M).txt"
sec() { printf '\n\n===== %s =====\n' "$1"; }
run() { printf '\n$ %s\n' "$*"; eval "$@" 2>&1 || true; }
have() { command -v "$1" >/dev/null 2>&1; }

{
sec "SISTEMA"
run 'uname -a'
run 'cat /etc/os-release'
run 'xbps-query -V 2>/dev/null; xbps-install -V 2>/dev/null | head -1'
run 'uptime'

sec "MODELO / FIRMWARE"
run 'cat /sys/class/dmi/id/{sys_vendor,product_name,product_version,board_name,bios_version,bios_date} 2>/dev/null'
have dmidecode && run 'dmidecode -t memory | grep -E "Size|Type:|Speed|Locator|Number Of Devices|Maximum Capacity"'

sec "CPU / RAM"
run 'lscpu | head -25'
run 'free -h'
run 'swapon --show; cat /proc/swaps'
run 'cat /proc/sys/vm/swappiness /proc/sys/vm/vfs_cache_pressure /proc/sys/vm/dirty_ratio /proc/sys/vm/dirty_background_ratio'
run 'lsmod | grep -i zram'

sec "PCI / USB"
run 'lspci -nnk'
run 'lsusb'

sec "GPU / GRÁFICOS"
run 'glxinfo -B 2>/dev/null | head -20'
run 'vulkaninfo --summary 2>/dev/null | head -30'
run 'xrandr --current 2>/dev/null | head -10'
run 'xbps-query -l | grep -E "mesa|intel-video|xf86-video|vulkan|libva" '

sec "TOUCHPAD / ENTRADA"
run 'xinput list'
run 'grep -A6 -iE "touchpad|synaptics|elan|alps" /proc/bus/input/devices'
run 'dmesg | grep -iE "input|synaptics|elantech|alps|psmouse|i2c_hid" | tail -40'
run 'ls -la /etc/X11/xorg.conf.d/ /usr/share/X11/xorg.conf.d/ 2>/dev/null'
run 'for f in /etc/X11/xorg.conf.d/*.conf; do echo "--- $f"; cat "$f"; done'
run 'xbps-query -l | grep -E "xf86-input|libinput|touchegg|fusuma|libinput-gestures"'
run 'id -nG "${SUDO_USER:-$USER}"'
TP=$(xinput list --name-only 2>/dev/null | grep -iE "touchpad|synaptics|elan|alps" | head -1)
[ -n "$TP" ] && run "xinput list-props \"$TP\""

sec "ARMAZENAMENTO / SMART"
run 'lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,ROTA,MODEL'
run 'for d in /sys/block/sd*/queue/scheduler; do echo "$d: $(cat $d)"; done'
run 'cat /etc/fstab'
run 'df -h -x tmpfs -x devtmpfs'
have smartctl && run 'smartctl -H -A -i /dev/sda' || echo "smartctl ausente (pacote smartmontools)"

sec "REDE / WI-FI / BLUETOOTH"
run 'ip -br link; ip -br addr'
run 'iw dev 2>/dev/null'
run 'rfkill list 2>/dev/null'
run 'dmesg | grep -iE "firmware|iwl|ath|rtl|brcm|b43|bluetooth" | tail -30'

sec "ÁUDIO / WEBCAM"
run 'aplay -l; arecord -l'
run 'ls /dev/video* 2>/dev/null'
run 'xbps-query -l | grep -E "pipewire|wireplumber|pulseaudio|alsa-utils"'

sec "ENERGIA / BRILHO / SENSORES"
run 'ls /sys/class/backlight/ && cat /sys/class/backlight/*/{brightness,max_brightness}'
run 'cat /sys/class/power_supply/BAT*/{status,capacity,energy_full,energy_full_design,charge_full,charge_full_design} 2>/dev/null'
run 'cat /sys/power/state /sys/power/mem_sleep'
have sensors && run 'sensors'

sec "SERVIÇOS RUNIT"
run 'ls -l /var/service/'
run 'ls /etc/sv/'

sec "SESSÃO / LIGHTDM / XFCE"
run 'grep -vE "^#|^$" /etc/lightdm/lightdm.conf'
run 'ls /usr/share/xsessions/ /usr/share/wayland-sessions/ 2>/dev/null'
U="${SUDO_USER:-$USER}"; H=$(getent passwd "$U" | cut -d: -f6)
run "ls -la $H/.config/autostart $H/.config/xfce4/xfconf/xfce-perchannel-xml 2>/dev/null"

sec "AMBIENTE DO USUÁRIO"
run "grep -nE 'PATH|BROWSER|export' $H/.bashrc $H/.bash_profile $H/.profile 2>/dev/null"
for c in git rg fd curl wget unzip btop fastfetch node npm gcc g++ make cmake meson ninja pkg-config firefox falkon claude opencode; do
  printf '%-12s %s\n' "$c" "$(command -v $c || echo AUSENTE)"
done

sec "USO DE RAM / DISCO EM REPOUSO"
run 'ps -eo pid,comm,rss --sort=-rss | head -15'
have iotop && run 'iotop -b -o -n 3 -d 2 | head -40'
} > "$OUT"

[ -n "$SUDO_USER" ] && chown "$SUDO_USER" "$OUT"
echo "Relatório salvo em: $OUT"