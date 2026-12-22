#!/usr/bin/env bash
# Junta as configurações do design (niri + DMS + temas + terminal) num tarball.
# Somente leitura: não altera nada, não coleta senhas, chaves SSH nem dados de navegador.
# Uso: bash coletar-configs.sh
set -euo pipefail
umask 077

OUT="$HOME/void-design.tar.gz"
CANDIDATOS=(
  .config/niri
  .config/DankMaterialShell
  .config/dms
  .config/quickshell
  .config/matugen
  .config/gtk-3.0
  .config/gtk-4.0
  .config/qt5ct
  .config/qt6ct
  .config/fontconfig
  .config/foot
  .config/alacritty
  .config/kitty
  .config/wezterm
  .config/ghostty
  .config/fastfetch
  .config/xfce4
)

EXISTEM=()
for d in "${CANDIDATOS[@]}"; do
  [ -e "$HOME/$d" ] && EXISTEM+=("$d")
done

if [ "${#EXISTEM[@]}" -eq 0 ]; then
  echo "Nenhuma configuração encontrada nos caminhos esperados." >&2
  exit 1
fi

echo "Coletando:"
printf '  %s\n' "${EXISTEM[@]}"
# -h segue symlinks (configs geridas por stow entram de verdade);
# excludes barram segredo que por acaso more dentro de uma pasta de config.
tar -chzf "$OUT" -C "$HOME" \
  --exclude='*token*' --exclude='*secret*' --exclude='*password*' \
  --exclude='*.key' --exclude='*.pem' --exclude='credentials*' \
  --exclude='.config/xfce4/*session*' \
  "${EXISTEM[@]}"
tar -tzf "$OUT" >/dev/null
chmod 600 "$OUT"
ls -lh "$OUT"
echo "Pronto: $OUT"
echo "Revise o conteúdo antes de compartilhar (tar -tzf \"$OUT\")."
echo "Junte também um print da tela e o arquivo do wallpaper."
