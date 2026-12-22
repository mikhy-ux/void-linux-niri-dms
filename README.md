# Void Linux + niri + DMS

Registro e visualização de um setup Void Linux enxuto, montado num notebook reaproveitado e editado até ficar do jeito que eu queria.

> **Transparência:** este repositório guarda o que foi registrado desse setup e uma recriação interativa dele. As dotfiles originais, o wallpaper e um print da tela final ainda não estão aqui — quando forem coletados da máquina, entram neste repo e a recriação vira cópia fiel.

## O setup

- **Sistema:** [Void Linux](https://voidlinux.org/) (runit, xbps)
- **Compositor:** [niri](https://github.com/YaLTeR/niri) — tiling rolável, colunas que deslizam na horizontal
- **Shell:** [DMS — DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell) — barra, workspaces, relógio e controles
- **Fallback:** XFCE mantido instalado, selecionável na tela de login (LightDM)
- **Consumo:** **600–800 MB de RAM** em idle, logo após o boot, com a interface do niri/DMS no ar
- **Design baseado no [end4](https://github.com/end-4/dots-hyprland)** (end-4/illogical-impulse): a linguagem visual Material You do end4, refeita e editada na mão sobre niri + DMS — não era o end4/Hyprland instalado como veio

## O que tem aqui

| Arquivo | O que é |
|---|---|
| `index.html` | Recriação interativa do desktop no design baseado no end4: barra flutuante em pílula, sidebar de ajustes rápidos, dock, cor dinâmica estilo matugen, colunas roláveis do niri, terminal com fastfetch e alternância para o XFCE fallback. É só abrir no navegador. |
| `auditoria-void.sh` | Script de auditoria somente leitura usado na máquina: gera um relatório de sistema, armazenamento, entrada, energia, serviços runit, sessão e consumo. Não instala nem altera nada. |
| `coletar-configs.sh` | Junta as configurações do design (niri, DMS, temas, terminal) num tarball, para trazer as dotfiles originais para cá. Não coleta senhas, chaves nem dados de navegador. |

## O que falta

- [ ] Dotfiles originais (`~/.config/niri`, `~/.config/DankMaterialShell`, temas)
- [ ] Wallpaper e print da tela final
- [ ] Relatório gerado pelo `auditoria-void.sh` na máquina
- [ ] Specs do notebook

## Como coletar da máquina original

```bash
bash coletar-configs.sh
# gera ~/void-design.tar.gz com as configs que existirem
sudo bash auditoria-void.sh
# gera ~/auditoria-AAAAMMDD-HHMM.txt (sudo só para ler SMART/dmidecode/dmesg)
```

Junto do tarball, vale guardar um print da tela e o arquivo do wallpaper: se a cor do tema vinha do wallpaper, é ele que define o design final.
