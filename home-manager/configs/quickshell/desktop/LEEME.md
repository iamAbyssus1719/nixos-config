# Quickshell Gruvbox (One UI) — 3 monitores

Fondo: `wave.png` (horizontal) y `wave-vertical-1080x1920.png` (monitor vertical).

## Reparto
| Monitor | Widgets |
|---|---|
| HDMI-A-1 (centro) | Clima, Frase, Hora, Calendario, Música |
| DP-2 (vertical) | Sistema, Procesos, Cielo |
| eDP-1 (laptop) | GitHub, Tareas, Mundo (reloj mundial) |
| Solo un monitor | Clima, GitHub, Frase, Hora, Sistema, Música |

Si falta un monitor secundario, sus widgets pasan al otro secundario.

## Ajustes (Theme.qml)
- `u`: escala general (1.1; antes 1.25).
- `centerPrefix` / `verticalPrefix` / `laptopPrefix`: prefijos de los nombres de monitor.
- `barLeft` (52) y `dockBottom` (90): espacio reservado por tu barra y tu dock.
- `worldClocks`: ciudades del widget Mundo.
- `tareas.txt`: tus tareas (`[ ] pendiente`, `[x] hecha`).
