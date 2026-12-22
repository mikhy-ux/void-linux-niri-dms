#!/usr/bin/env bash
# Auditoria SOMENTE LEITURA do notebook Void Linux.
# Não instala, remove nem altera nada. Gera um relatório em ~/auditoria-AAAAMMDD-HHMM.txt
# Uso: sudo bash auditoria-void.sh   (sudo só é usado para ler SMART, dmidecode e dmesg)

U="${SUDO_USER:-$USER}"
H="$(getent passwd "$U" | cut -d: -f6)"
H="${H:-$HOME}"
OUT="$H/auditoria-$(date +%Y%m%d-%H%M).txt"

sec() { printf '\n\n===== %s =====\n' "$1"; }
# Sem eval: argumentos vão direto pro comando (nada de interpolação virar código).
run() { printf '\n$ %s\n' "$*"; "$@" 2>&1 || true; }
# Comandos de sessão gráfica rodam como o usuário, com DISPLAY/XAUTHORITY/PATH dele,
# senão sob sudo eles falham calados ou dão AUSENTE.
run_user() {
  printf '\n$ %s\n' "$*"
  if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    sudo -u "$SUDO_USER" env \
      DISPLAY="${DISPLAY:-:0}" \
      XAUTHORITY="${XAUTHORITY:-$H/.Xauthority}" \
      PATH="$H/.local/bin:/usr/local/bin:/usr/bin:/bin" \
      "$@" 2>&1 || true
  else
    "$@" 2>&1 || true
  fi
}
have() { command -v "$1" >/dev/null 2>&1; }
# MAC mascarado: relatório é pra compartilhar, endereço de hardware não precisa ir junto.
mask_mac() { sed -E 's/([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}/xx:xx:xx:xx:xx:xx/g'; }

{
sec "SISTEMA"
run uname -a
run cat /etc/os-release
run xbps-query -V
run uptime

sec "MODELO / FIRMWARE"
run cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_name \
  /sys/class/dmi/id/product_version /sys/class/dmi/id/board_name \
  /sys/class/dmi/id/bios_version /sys/class/dmi/id/bios_date
if have dmidecode; then
  printf '\n$ dmidecode -t memory (filtrado)\n'
  dmidecode -t memory 2>/dev/null | grep -E "Size|Type:|Speed|Locator|Number Of Devices|Maximum Capacity" || true
fi

sec "CPU / RAM"
printf '\n$ lscpu | head -25\n'; lscpu 2>/dev/null | head -25 || true
run free -h
run swapon --show
run cat /proc/swaps /proc/sys/vm/swappiness /proc/sys/vm/vfs_cache_pressure \
  /proc/sys/vm/dirty_ratio /proc/sys/vm/dirty_background_ratio
printf '\n$ lsmod | grep -i zram\n'; lsmod 2>/dev/null | grep -i zram || true

sec "PCI / USB"
run lspci -nnk
run lsusb

sec "GPU / GRÁFICOS"
printf '\n$ glxinfo -B | head -20\n'; run_user glxinfo -B | head -20
printf '\n$ vulkaninfo --summary | head -30\n'; run_user vulkaninfo --summary | head -30
printf '\n$ xrandr --current | head -10\n'; run_user xrandr --current | head -10
printf '\n$ xbps-query -l | grep mesa/video\n'
xbps-query -l 2>/dev/null | grep -E "mesa|intel-video|xf86-video|vulkan|libva" || true

sec "TOUCHPAD / ENTRADA"
run_user xinput list
printf '\n$ grep touchpad /proc/bus/input/devices\n'
grep -A6 -iE "touchpad|synaptics|elan|alps" /proc/bus/input/devices 2>/dev/null || true
printf '\n$ dmesg | grep input | tail -40\n'
dmesg 2>/dev/null | grep -iE "input|synaptics|elantech|alps|psmouse|i2c_hid" | tail -40 || true
run ls -la /etc/X11/xorg.conf.d/ /usr/share/X11/xorg.conf.d/
for f in /etc/X11/xorg.conf.d/*.conf; do
  [ -e "$f" ] || continue
  printf '\n--- %s\n' "$f"; cat "$f" 2>/dev/null || true
done
printf '\n$ xbps-query -l | grep input\n'
xbps-query -l 2>/dev/null | grep -E "xf86-input|libinput|touchegg|fusuma|libinput-gestures" || true
run id -nG "$U"
TP="$(run_user xinput list --name-only 2>/dev/null | grep -iE "touchpad|synaptics|elan|alps" | head -1)"
[ -n "$TP" ] && run_user xinput list-props "$TP"

sec "ARMAZENAMENTO / SMART"
run lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,ROTA,MODEL
printf '\n$ scheduler por disco\n'
for d in /sys/block/*/queue/scheduler; do
  case "$d" in */loop*|*/ram*|*/zram*) continue ;; esac
  printf '%s: %s\n' "$d" "$(cat "$d" 2>/dev/null)"
done
run cat /etc/fstab
run df -h -x tmpfs -x devtmpfs
if have smartctl; then
  # Todos os discos físicos (sda, nvme0n1, ...), não só /dev/sda.
  lsblk -dnpo NAME,TYPE 2>/dev/null | awk '$2=="disk"{print $1}' | while read -r disk; do
    run smartctl -H -A -i "$disk"
  done
else
  echo "smartctl ausente (pacote smartmontools)"
fi

sec "REDE / WI-FI / BLUETOOTH"
printf '\n$ ip -br link; ip -br addr (MAC mascarado)\n'
{ ip -br link 2>/dev/null; ip -br addr 2>/dev/null; } | mask_mac || true
printf '\n$ iw dev (MAC mascarado)\n'
iw dev 2>/dev/null | mask_mac || true
run rfkill list
printf '\n$ dmesg | grep firmware/wifi | tail -30\n'
dmesg 2>/dev/null | grep -iE "firmware|iwl|ath|rtl|brcm|b43|bluetooth" | tail -30 || true

sec "ÁUDIO / WEBCAM"
run aplay -l
run arecord -l
printf '\n$ ls /dev/video*\n'; ls /dev/video* 2>/dev/null || true
printf '\n$ xbps-query -l | grep audio\n'
xbps-query -l 2>/dev/null | grep -E "pipewire|wireplumber|pulseaudio|alsa-utils" || true

sec "ENERGIA / BRILHO / SENSORES"
printf '\n$ backlight\n'
ls /sys/class/backlight/ 2>/dev/null || true
cat /sys/class/backlight/*/brightness /sys/class/backlight/*/max_brightness 2>/dev/null || true
printf '\n$ bateria\n'
cat /sys/class/power_supply/BAT*/status /sys/class/power_supply/BAT*/capacity \
  /sys/class/power_supply/BAT*/energy_full /sys/class/power_supply/BAT*/energy_full_design \
  /sys/class/power_supply/BAT*/charge_full /sys/class/power_supply/BAT*/charge_full_design 2>/dev/null || true
run cat /sys/power/state /sys/power/mem_sleep
have sensors && run sensors

sec "SERVIÇOS RUNIT"
run ls -l /var/service/
run ls /etc/sv/

sec "SESSÃO / LIGHTDM / XFCE"
printf '\n$ lightdm.conf (sem comentários)\n'
grep -vE "^#|^$" /etc/lightdm/lightdm.conf 2>/dev/null || true
run ls /usr/share/xsessions/ /usr/share/wayland-sessions/
run ls -la "$H/.config/autostart" "$H/.config/xfce4/xfconf/xfce-perchannel-xml"

sec "AMBIENTE DO USUÁRIO"
# Só PATH/BROWSER/EDITOR, e valor mascarado: export com token/chave não vai pro relatório.
printf '\n$ PATH/BROWSER/EDITOR nos arquivos de shell (valores mascarados)\n'
grep -hnE '^[[:space:]]*(export[[:space:]]+)?(PATH|BROWSER|EDITOR)=' \
  "$H/.bashrc" "$H/.bash_profile" "$H/.profile" 2>/dev/null \
  | sed -E 's/=.*/=<mascarado>/' || true
printf '\n$ ferramentas no PATH do usuário\n'
for c in git rg fd curl wget unzip btop fastfetch node npm gcc g++ make cmake meson ninja pkg-config firefox falkon claude opencode; do
  p="$(run_user sh -c 'command -v "$1"' _ "$c" 2>/dev/null | tail -1)"
  printf '%-12s %s\n' "$c" "${p:-AUSENTE}"
done

sec "USO DE RAM / DISCO EM REPOUSO"
printf '\n$ ps por RSS | head -15\n'
ps -eo pid,comm,rss --sort=-rss 2>/dev/null | head -15 || true
if have iotop; then
  printf '\n$ iotop | head -40\n'
  iotop -b -o -n 3 -d 2 2>/dev/null | head -40 || true
fi
} > "$OUT"

[ -n "${SUDO_USER:-}" ] && chown "$SUDO_USER:" "$OUT"
echo "Relatório salvo em: $OUT"
