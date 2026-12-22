# Void Linux + niri + DMS, design do end4pC

Registro e visualização de um setup Void Linux enxuto num notebook reaproveitado, com o design baseado no [end4pC](https://github.com/pctrade/end4pC).

> **Transparência:** este repositório guarda o que foi registrado desse setup e uma recriação interativa dele, feita a partir do histórico da configuração e do print real do end4pC. As dotfiles originais e um print da tela final ainda não estão aqui — quando forem coletados da máquina, entram neste repo e a recriação vira cópia fiel.

## A máquina

- Samsung NP550XCJ-KO1BR, Celeron 5205U (2 núcleos), **3,6 GB de RAM**, HD mecânico Toshiba de 500 GB, Intel UHD, touchpad ELAN I2C

## O setup

- **Sistema:** [Void Linux](https://voidlinux.org/) glibc (runit, xbps), LightDM
- **Base/fallback:** XFCE com tema Arc-Dark, ícones Papirus, menu Whisker e dock inferior que se esconde sozinha — mantido instalado e selecionável na tela de login
- **Compositor:** [niri](https://github.com/YaLTeR/niri) — tiling rolável, colunas que deslizam na horizontal (repositório oficial do Void)
- **Design alvo:** [end4pC++](https://github.com/pctrade/end4pC) — shell Material 3 com barra em seis estilos (Panel, Float, Island, Hug, Notch, Split hug), widgets de desktop, cor gerada do wallpaper via matugen. O plano original era Hyprland + end4pC; o Hyprland não está no repositório oficial do Void, então o compositor escolhido foi o niri
- **O que rodou:** a compilação do end4pC travou por falta de RAM nos 3,6 GB. No lugar entrou o [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell) 2.1.2 pré-compilado, com o mesmo visual Material, sobre Quickshell 0.3.2 — atalhos Mod+Espaço (busca), Mod+V (área de transferência) e Mod+L (bloqueio)
- **Consumo:** **600–800 MB de RAM** em idle com a interface no ar
- **Sistema:** touchpad ELAN no libinput (toque para clicar, rolagem com dois dedos, gestos de três dedos), zram de 1,8 GB, earlyoom, agendador bfq para o HD, PipeWire, NetworkManager, Bluetooth, Firefox

## O que tem aqui

| Arquivo | O que é |
|---|---|
| `index.html` | Recriação interativa do desktop no design do print do end4pC: barra fina escura com workspaces em numerais chineses, relógio gigante, card de mídia com letra, coluna de clima/calendário/recursos, seletor dos seis estilos de barra, colunas roláveis do niri e alternância para o XFCE. O wallpaper usado era de anime; enquanto a imagem não entra no repo, a prévia usa a referência visual do print do projeto. É só abrir no navegador. |
| `auditoria-void.sh` | Script de auditoria somente leitura usado na máquina: gera um relatório de sistema, armazenamento, entrada, energia, serviços runit, sessão e consumo. Não instala nem altera nada. |
| `coletar-configs.sh` | Junta as configurações do design (niri, DMS, temas, terminal) num tarball, para trazer as dotfiles originais para cá. Não coleta senhas, chaves nem dados de navegador. |

## O que falta

- [ ] Dotfiles originais (`~/.config/niri`, `~/.config/DankMaterialShell`, temas)
- [ ] Print da tela final e o estilo de barra escolhido entre os seis do end4pC
- [ ] Imagem do wallpaper de anime que era usado (diferente do padrão do end4pC; a paleta final vinha dele)

## Como coletar da máquina original

```bash
bash coletar-configs.sh
# gera ~/void-design.tar.gz com as configs que existirem
sudo bash auditoria-void.sh
# gera ~/auditoria-AAAAMMDD-HHMM.txt (sudo só para ler SMART/dmidecode/dmesg)
```
