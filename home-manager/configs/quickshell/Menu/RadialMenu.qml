import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Menú radial para Quickshell (se abre alrededor del cursor)
// Uso:  quickshell -c Menu ipc call radial toggle
// Lista TODAS las apps instaladas (.desktop), agrupadas por categoría.
// Rueda del mouse (o flechas izq/der) para cambiar de página dentro de una categoría.
// Requiere Hyprland para leer el cursor (hyprctl cursorpos). Si falla, se abre centrado.
Scope {
    id: root

    property bool open: false
    property bool pending: false
    property real cx: 0
    property real cy: 0
    property int cat: -1      // sector seleccionado
    property int app: -1      // app resaltada (índice dentro de la página actual)
    property int page: 0
    property bool shown: false   // la ventana sigue visible mientras corre la animación de salida
    property var targetScreen: Quickshell.screens[0]

    onCatChanged: page = 0

    // ── Geometría ─────────────────────────────────────────────
    readonly property real innerR: 50
    readonly property real outerR: 116
    readonly property real fanR: 225     // primera fila de apps
    readonly property real fanR2: 335    // segunda fila de apps
    readonly property real margin: 400   // distancia mínima del centro al borde de pantalla
    readonly property real shapeC: outerR + 14
    readonly property int pageSize: 7    // 3 en la primera fila + 4 en la segunda

    // ── Paleta Gruvbox ────────────────────────────────────────
    readonly property color cFg:     "#ebdbb2"
    readonly property color cFg3:    "#bdae93"
    readonly property color cGray:   "#928374"
    readonly property color cAccent: "#fbf1c7"   // blanco de Gruvbox (fg0)
    readonly property color cDark:   "#1d2021"
    readonly property string fontFamily: "Nunito"   // cambia por la fuente de tus widgets si es otra

    // Fondos estilo tarjeta One UI (formato #AARRGGBB). Baja los dos primeros dígitos para más transparencia.
    readonly property color cGlass:    "#f2282828"   // tarjeta
    readonly property color cGlassHot: "#f2423e3a"   // tarjeta resaltada
    readonly property color cGlassSel: "#fffbf1c7"   // seleccionado (como el día actual del calendario)
    readonly property color cLabelBg:  "#f23c3836"   // chip / pastilla
    readonly property color cBorder:   "#2effffff"   // borde sutil de las tarjetas
    readonly property color cShadow:   "#59000000"   // sombra suave
    readonly property real  cardRadius: 22

    // ── Iconos SVG de los sectores (trazos estilo Tabler, 24x24) ──
    readonly property var iconPaths: ({
        world: "M 3.0,12.0 A 9.0,9.0 0.0 1,0 21.0,12.0 A 9.0,9.0 0.0 0,0 3.0,12.0 M 3.5999999999999996,9.0 L 20.400000000000006,9.0 M 3.5999999999999996,15.0 L 20.400000000000006,15.0 M 11.5,3.0 A 17.0,17.0 0.0 0,0 11.5,21.0 M 12.5,3.0 A 17.0,17.0 0.0 0,1 12.5,21.0",
        code: "M 7.0,8.0 L 3.0,12.0 L 7.0,16.0 M 17.0,8.0 L 21.0,12.0 L 17.0,16.0 M 14.0,4.0 L 10.0,20.0",
        gamepad: "M 6.6,7.5 L 17.4,7.5 A 3.6,3.6 0.0 0,1 21.0,11.1 L 21.0,12.9 A 3.6,3.6 0.0 0,1 17.4,16.5 L 16.05,16.5 L 14.25,14.7 L 9.75,14.7 L 7.95,16.5 L 6.6,16.5 A 3.6,3.6 0.0 0,1 3.0,12.9 L 3.0,11.1 A 3.6,3.6 0.0 0,1 6.6,7.5 M 7.5,10.2 L 7.5,12.9 M 6.1499999999999995,11.55 L 8.85,11.55 M 15.6,10.65 L 15.6,10.658999999999999 M 17.4,12.45 L 17.4,12.459",
        settings: "M 10.325000000000001,4.317000000000002 C 10.751000000000001,2.5610000000000017 13.249,2.5610000000000017 13.675,4.317000000000002 A 1.724,1.724 0.0 0,0 16.247999999999998,5.383000000000002 C 17.790999999999997,4.443000000000001 19.558,6.209000000000002 18.618000000000002,7.753000000000002 A 1.724,1.724 0.0 0,0 19.683,10.325000000000001 C 21.439,10.751000000000001 21.439,13.249 19.683,13.675 A 1.724,1.724 0.0 0,0 18.617000000000004,16.247999999999998 C 19.557000000000002,17.790999999999997 17.791000000000004,19.558 16.247,18.618000000000002 A 1.724,1.724 0.0 0,0 13.675000000000002,19.683 C 13.249000000000002,21.439 10.751000000000003,21.439 10.325000000000003,19.683 A 1.724,1.724 0.0 0,0 7.7520000000000024,18.617000000000004 C 6.209000000000002,19.557000000000002 4.442000000000002,17.791000000000004 5.382000000000002,16.247 A 1.724,1.724 0.0 0,0 4.317000000000002,13.675000000000002 C 2.5610000000000017,13.249000000000002 2.5610000000000017,10.751000000000003 4.317000000000002,10.325000000000003 A 1.724,1.724 0.0 0,0 5.383000000000002,7.7520000000000024 C 4.443000000000001,6.209000000000002 6.209000000000002,4.442000000000002 7.753000000000002,5.382000000000002 C 8.753000000000002,5.990000000000002 10.049000000000001,5.452000000000003 10.325000000000001,4.317000000000002 M 9.000000000000002,12.000000000000002 A 3.0,3.0 0.0 1,0 15.000000000000002,12.000000000000002 A 3.0,3.0 0.0 0,0 9.000000000000002,12.000000000000002",
        music: "M 4.0,17.0 A 3.0,3.0 0.0 1,0 10.0,17.0 A 3.0,3.0 0.0 0,0 4.0,17.0 M 14.0,17.0 A 3.0,3.0 0.0 1,0 20.0,17.0 A 3.0,3.0 0.0 0,0 14.0,17.0 M 10.0,17.0 L 10.0,4.0 L 20.0,4.0 L 20.0,17.0 M 10.0,8.0 L 20.0,8.0",
        folder: "M 5.0,4.5 L 9.0,4.5 L 12.0,7.5 L 19.0,7.5 A 2.0,2.0 0.0 0,1 21.0,9.5 L 21.0,17.5 A 2.0,2.0 0.0 0,1 19.0,19.5 L 5.0,19.5 A 2.0,2.0 0.0 0,1 3.0,17.5 L 3.0,6.5 A 2.0,2.0 0.0 0,1 5.0,4.5",
        apps: "M 5.0,4.0 L 9.0,4.0 A 1.0,1.0 0.0 0,1 10.0,5.0 L 10.0,9.0 A 1.0,1.0 0.0 0,1 9.0,10.0 L 5.0,10.0 A 1.0,1.0 0.0 0,1 4.0,9.0 L 4.0,5.0 A 1.0,1.0 0.0 0,1 5.0,4.0 M 15.0,4.0 L 19.0,4.0 A 1.0,1.0 0.0 0,1 20.0,5.0 L 20.0,9.0 A 1.0,1.0 0.0 0,1 19.0,10.0 L 15.0,10.0 A 1.0,1.0 0.0 0,1 14.0,9.0 L 14.0,5.0 A 1.0,1.0 0.0 0,1 15.0,4.0 M 5.0,14.0 L 9.0,14.0 A 1.0,1.0 0.0 0,1 10.0,15.0 L 10.0,19.0 A 1.0,1.0 0.0 0,1 9.0,20.0 L 5.0,20.0 A 1.0,1.0 0.0 0,1 4.0,19.0 L 4.0,15.0 A 1.0,1.0 0.0 0,1 5.0,14.0 M 15.0,14.0 L 19.0,14.0 A 1.0,1.0 0.0 0,1 20.0,15.0 L 20.0,19.0 A 1.0,1.0 0.0 0,1 19.0,20.0 L 15.0,20.0 A 1.0,1.0 0.0 0,1 14.0,19.0 L 14.0,15.0 A 1.0,1.0 0.0 0,1 15.0,14.0",
    })

    // ── Sectores (el orden es el orden alrededor del anillo) ──
    // match = categorías de los .desktop que caen en ese sector
    readonly property var sectors: [
        { name: "Internet",   icon: "world",    color: "#83a598", match: ["Network", "WebBrowser", "Email", "InstantMessaging", "Chat", "P2P"] },
        { name: "Desarrollo", icon: "code",     color: "#8ec07c", match: ["Development", "IDE", "TextEditor"] },
        { name: "Juegos",     icon: "gamepad",  color: "#d3869b", match: ["Game"] },
        { name: "Sistema",    icon: "settings", color: "#fb4934", match: ["System", "Settings", "TerminalEmulator", "Monitor"] },
        { name: "Medios",     icon: "music",    color: "#fabd2f", match: ["AudioVideo", "Audio", "Video", "Graphics"] },
        { name: "Archivos",   icon: "folder",   color: "#b8bb26", match: ["FileManager", "FileTools"] },
        { name: "Otros",      icon: "apps",     color: "#a89984", match: [] }
    ]

    // Orden en que se revisan las categorías (por ejemplo, Steam trae "Network" y "Game":
    // gana Juegos porque se revisa antes). Los números son índices de "sectors".
    readonly property var priority: [2, 1, 5, 0, 4, 3]

    // Apps que salen primero dentro de su sector (texto que contenga el id o el nombre)
    readonly property var pinned: ["firefox", "discord", "code", "wezterm", "steam", "osu", "obs", "spotify", "thunar"]

    function sectorOf(a) {
        const cats = Array.from(a.categories || []);
        for (const idx of priority) {
            if (sectors[idx].match.some(m => cats.includes(m))) return idx;
        }
        return sectors.length - 1;
    }

    function pinRank(a) {
        const id = (a.id || "").toLowerCase();
        const nm = (a.name || "").toLowerCase();
        for (let i = 0; i < pinned.length; i++) {
            if (id.includes(pinned[i]) || nm.includes(pinned[i])) return i;
        }
        return 1000;
    }

    // Todas las apps agrupadas por sector
    readonly property var appsBySector: {
        const out = sectors.map(() => []);
        for (const a of Array.from(DesktopEntries.applications.values)) {
            if (a.noDisplay) continue;
            out[sectorOf(a)].push(a);
        }
        for (const list of out) {
            list.sort((x, y) => {
                const rx = pinRank(x), ry = pinRank(y);
                if (rx !== ry) return rx - ry;
                return x.name.localeCompare(y.name);
            });
        }
        return out;
    }

    readonly property var curApps: cat >= 0 ? (sectors[cat].actions || appsBySector[cat]) : []
    readonly property int pages: Math.max(1, Math.ceil(curApps.length / pageSize))
    readonly property var pageApps: curApps.slice(page * pageSize, (page + 1) * pageSize)

    readonly property real catStep: 360 / sectors.length

    function catAngle(i) { return -90 + i * catStep }

    function polar(r, deg) {
        const a = deg * Math.PI / 180;
        return Qt.point(r * Math.cos(a), r * Math.sin(a));
    }

    // Posición de la app i de una página con m apps: 3 en la primera fila, el resto en la segunda
    function slotPos(m, i, ci) {
        const base = catAngle(ci);
        const n1 = Math.min(m, 3);
        if (i < n1) return { r: fanR, ang: base + (i - (n1 - 1) / 2) * 25 };
        const n2 = m - n1;
        const j = i - n1;
        return { r: fanR2, ang: base + (j - (n2 - 1) / 2) * 17 };
    }

    function setPage(p) {
        page = Math.max(0, Math.min(pages - 1, p));
        app = -1;
    }

    // ── Icono dibujado con datos de path SVG ──────────────────
    component PathIcon: Item {
        id: pi
        property string d: ""
        property color color: "white"
        property real size: 26

        width: size
        height: size
        Behavior on color { ColorAnimation { duration: 140 } }

        Shape {
            width: 24
            height: 24
            scale: pi.size / 24
            transformOrigin: Item.TopLeft
            // Render a 3x y con antialias: bordes lisos al escalar
            layer.enabled: true
            layer.smooth: true
            layer.samples: 4
            layer.textureSize: Qt.size(pi.size * 3, pi.size * 3)

            ShapePath {
                strokeColor: pi.color
                strokeWidth: 2.2
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg { path: pi.d }
            }
        }
    }

    // ── Lógica de selección según la posición del cursor ──────
    function updateSelection(mx, my) {
        const dx = mx - cx, dy = my - cy;
        const d = Math.hypot(dx, dy);
        const deg = Math.atan2(dy, dx) * 180 / Math.PI;

        if (d < 38) { cat = -1; app = -1; return; }

        if (d <= outerR + 10) {
            const a = (((deg + 90) % 360) + 360) % 360;
            cat = Math.round(a / catStep) % sectors.length;
            app = -1;
            return;
        }

        if (cat < 0) return;
        const list = pageApps;
        let best = -1, bestD = 36;
        for (let i = 0; i < list.length; i++) {
            const s = slotPos(list.length, i, cat);
            const p = polar(s.r, s.ang);
            const dd = Math.hypot(dx - p.x, dy - p.y);
            if (dd < bestD) { bestD = dd; best = i; }
        }
        app = best;
    }

    function launch(entry) {
        if (entry) entry.execute();
        close();
    }

    function close() {
        open = false;
        pending = false;
    }

    function gotCursor(text) {
        if (!pending) return;
        pending = false;
        fallback.stop();

        let px = -1, py = -1;
        const m = /(-?\d+)\D+(-?\d+)/.exec(text || "");
        if (m) { px = parseInt(m[1]); py = parseInt(m[2]); }

        let scr = Quickshell.screens[0];
        if (m) {
            for (const s of Quickshell.screens) {
                if (px >= s.x && px < s.x + s.width && py >= s.y && py < s.y + s.height) scr = s;
            }
        }

        let lx = m ? px - scr.x : scr.width / 2;
        let ly = m ? py - scr.y : scr.height / 2;

        if (scr.width > 2 * margin) lx = Math.max(margin, Math.min(scr.width - margin, lx));
        if (scr.height > 2 * margin) ly = Math.max(margin, Math.min(scr.height - margin, ly));

        targetScreen = scr;
        cx = lx;
        cy = ly;
        cat = -1;
        app = -1;
        page = 0;
        open = true;
    }

    function show() {
        pending = true;
        cursorProc.running = true;
        fallback.restart();
    }

    Process {
        id: cursorProc
        command: ["hyprctl", "cursorpos"]
        stdout: StdioCollector {
            onStreamFinished: root.gotCursor(text)
        }
    }

    // Si hyprctl no existe o falla, abre centrado
    Timer {
        id: fallback
        interval: 200
        onTriggered: root.gotCursor("")
    }

    IpcHandler {
        target: "radial"
        function toggle(): void { root.open ? root.close() : root.show() }
        function show(): void { root.show() }
        function hide(): void { root.close() }
    }

    PanelWindow {
        id: win
        visible: root.shown
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "radial"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: if (visible) keys.forceActiveFocus()

        Connections {
            target: root
            function onOpenChanged() {
                if (root.open) {
                    fadeOut.stop();
                    root.shown = true;
                    appear.restart();
                } else {
                    fadeOut.restart();
                }
            }
        }

        Item {
            id: keys
            focus: true
            Keys.onEscapePressed: root.close()
            Keys.onLeftPressed: root.setPage(root.page - 1)
            Keys.onRightPressed: root.setPage(root.page + 1)
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPositionChanged: mouse => root.updateSelection(mouse.x, mouse.y)
            onWheel: wheel => {
                if (root.cat < 0) return;
                root.setPage(root.page + (wheel.angleDelta.y < 0 ? 1 : -1));
                root.updateSelection(wheel.x, wheel.y);
            }
            onClicked: {
                if (root.cat >= 0 && root.app >= 0)
                    root.launch(root.pageApps[root.app]);
                else
                    root.close();
            }
        }

        // Entrada: fundido + ligero zoom (los sectores hacen su propia explosión)
        ParallelAnimation {
            id: appear
            NumberAnimation { target: menu; property: "opacity"; from: 0; to: 1; duration: 100 }
            NumberAnimation { target: menu; property: "scale"; from: 0.9; to: 1; duration: 220; easing.type: Easing.OutCubic }
        }

        // Salida: se encoge y se desvanece
        ParallelAnimation {
            id: fadeOut
            NumberAnimation { target: menu; property: "opacity"; to: 0; duration: 110; easing.type: Easing.OutQuad }
            NumberAnimation { target: menu; property: "scale"; to: 0.96; duration: 110; easing.type: Easing.OutQuad }
            onStopped: if (!root.open) root.shown = false
        }

        // Origen (0,0) = posición del cursor al abrir
        Item {
            id: menu
            x: root.cx
            y: root.cy
            width: 0
            height: 0
            opacity: 0

            // ── Sectores del anillo ───────────────────────────
            Repeater {
                model: root.sectors

                delegate: Item {
                    id: sec
                    required property var modelData
                    required property int index

                    readonly property bool sel: root.cat === index
                    readonly property real a0: root.catAngle(index) - root.catStep / 2 + 1.5
                    readonly property real span: root.catStep - 3
                    readonly property point s0: root.polar(root.outerR, a0)
                    readonly property point e1: root.polar(root.innerR, a0 + span)
                    readonly property point dir: root.polar(1, root.catAngle(index))

                    // prog: animación de entrada (0 → 1), pop: salto al seleccionar
                    property real prog: 0
                    property real pop: sel ? 1 : 0
                    Behavior on pop { NumberAnimation { duration: 170; easing.type: Easing.OutBack; easing.overshoot: 2 } }

                    x: dir.x * 9 * pop
                    y: dir.y * 9 * pop
                    scale: (0.55 + 0.45 * prog) * (1 + 0.04 * pop)
                    rotation: (1 - prog) * -35
                    opacity: Math.min(1, prog * 2)

                    SequentialAnimation {
                        id: sAnim
                        ScriptAction { script: sec.prog = 0 }
                        PauseAnimation { duration: sec.index * 35 }
                        NumberAnimation { target: sec; property: "prog"; from: 0; to: 1; duration: 380; easing.type: Easing.OutBack; easing.overshoot: 1.4 }
                    }

                    Connections {
                        target: root
                        function onOpenChanged() { if (root.open) sAnim.restart() }
                    }

                    // Forma del sector calculada punto a punto (sin PathArc, así no hay puntas).
                    readonly property real rd: 7                          // radio de las esquinas
                    readonly property real ro: root.outerR - rd           // centro de los filetes exteriores
                    readonly property real ri: root.innerR + rd           // centro de los filetes interiores
                    readonly property real dOa: Math.asin(rd / ro) * 180 / Math.PI
                    readonly property real dIa: Math.asin(rd / ri) * 180 / Math.PI
                    readonly property real a1: a0 + span
                    readonly property color fillC: sel ? root.cGlassSel : root.cGlass

                    // punto a distancia rr del centro (cx, cy), en grados
                    function at(cx, cy, rr, deg) {
                        const t = deg * Math.PI / 180;
                        return Qt.point(cx + rr * Math.cos(t), cy + rr * Math.sin(t));
                    }
                    // puntos de un arco de a a b (grados), por el camino corto
                    function arc(cx, cy, rr, a, b, n) {
                        const d = ((b - a) % 360 + 540) % 360 - 180;
                        const out = [];
                        for (let i = 0; i <= n; i++)
                            out.push(at(cx, cy, rr, a + d * i / n));
                        return out;
                    }

                    readonly property real cs: root.shapeC
                    readonly property var pts: {
                        const cOs = at(cs, cs, ro, a0 + dOa);
                        const cOe = at(cs, cs, ro, a1 - dOa);
                        const cIe = at(cs, cs, ri, a1 - dIa);
                        const cIs = at(cs, cs, ri, a0 + dIa);
                        const n = 10;
                        return [].concat(
                            arc(cOs.x, cOs.y, rd, a0 - 90, a0 + dOa, n),          // esquina exterior inicial
                            arc(cs, cs, root.outerR, a0 + dOa, a1 - dOa, n * 3),  // arco exterior
                            arc(cOe.x, cOe.y, rd, a1 - dOa, a1 + 90, n),          // esquina exterior final
                            arc(cIe.x, cIe.y, rd, a1 + 90, a1 + 180 - dIa, n),    // esquina interior final
                            arc(cs, cs, root.innerR, a1 - dIa, a0 + dIa, n * 3),  // arco interior
                            arc(cIs.x, cIs.y, rd, a0 + dIa + 180, a0 - 90, n)     // esquina interior inicial
                        );
                    }

                    Shape {
                        x: -root.shapeC
                        y: -root.shapeC
                        width: root.shapeC * 2
                        height: root.shapeC * 2
                        layer.enabled: true
                        layer.samples: 4

                        ShapePath {
                            fillColor: sec.fillC
                            strokeColor: "transparent"
                            strokeWidth: -1
                            Behavior on fillColor { ColorAnimation { duration: 140 } }

                            PathPolyline { path: sec.pts }
                        }
                    }

                    Column {
                        readonly property point p: root.polar(83, root.catAngle(sec.index))
                        x: p.x - width / 2
                        y: p.y - height / 2
                        spacing: 4

                        // Insignia circular teñida (como el icono del encabezado de cada widget)
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 32; height: 32; radius: 16
                            color: sec.sel ? Qt.alpha(root.cDark, 0.12) : Qt.alpha(sec.modelData.color, 0.22)
                            Behavior on color { ColorAnimation { duration: 140 } }

                            PathIcon {
                                anchors.centerIn: parent
                                size: 18
                                d: root.iconPaths[sec.modelData.icon]
                                color: sec.sel ? root.cDark : sec.modelData.color
                            }
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: sec.modelData.name
                            color: sec.sel ? root.cDark : root.cFg
                            font.family: root.fontFamily
                            font.pixelSize: 11
                            font.weight: sec.sel ? Font.ExtraBold : Font.DemiBold
                        }
                    }
                }
            }

            // ── Centro ────────────────────────────────────────
            Item {
                id: hub
                x: -44; y: -44
                width: 88; height: 88

                // pequeño latido cada vez que cambia la categoría
                SequentialAnimation {
                    id: hubPulse
                    NumberAnimation { target: hub; property: "scale"; to: 1.12; duration: 70; easing.type: Easing.OutCubic }
                    NumberAnimation { target: hub; property: "scale"; to: 1; duration: 160; easing.type: Easing.OutBack; easing.overshoot: 2.5 }
                }
                Connections {
                    target: root
                    function onCatChanged() { hubPulse.restart() }
                }

                // sombra suave
                Rectangle {
                    y: 4
                    width: parent.width; height: parent.height; radius: width / 2
                    color: root.cShadow
                }
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: root.cGlass
                    border.width: 1
                    border.color: root.cBorder
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.cat >= 0 ? root.sectors[root.cat].name : "Menú"
                        color: root.cat >= 0 ? root.cAccent : root.cGray
                        font.family: root.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.ExtraBold
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.cat >= 0
                        width: cnt.width + 14
                        height: 18
                        radius: 9
                        color: root.cLabelBg

                        Text {
                            id: cnt
                            anchors.centerIn: parent
                            text: root.curApps.length + " apps" + (root.pages > 1 ? " · " + (root.page + 1) + "/" + root.pages : "")
                            color: root.cFg3
                            font.family: root.fontFamily
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }
                    }
                }
            }

            // ── Apps del sector (salen disparadas desde el anillo) ──
            Repeater {
                model: root.pageApps

                delegate: Item {
                    id: bub
                    required property var modelData
                    required property int index

                    readonly property bool hot: root.app === index
                    readonly property var slot: root.slotPos(root.pageApps.length, index, root.cat)

                    property real prog: 0
                    readonly property point p: root.polar(106 + (slot.r - 106) * prog, slot.ang)

                    x: p.x
                    y: p.y
                    scale: (0.4 + 0.6 * prog) * (hot ? 1.12 : 1)
                    opacity: Math.min(1, prog * 2)
                    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }

                    SequentialAnimation {
                        id: bubAnim
                        PauseAnimation { duration: bub.index * 40 }
                        NumberAnimation { target: bub; property: "prog"; from: 0; to: 1; duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.7 }
                    }
                    Component.onCompleted: bubAnim.start()

                    // sombra suave
                    Rectangle {
                        x: -30; y: -26
                        width: 60; height: 60; radius: root.cardRadius
                        color: root.cShadow
                    }
                    // tarjeta de la app
                    Rectangle {
                        x: -30; y: -30
                        width: 60; height: 60; radius: root.cardRadius
                        color: bub.hot ? root.cGlassHot : root.cGlass
                        border.width: bub.hot ? 2 : 1
                        border.color: bub.hot ? root.cAccent : root.cBorder
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Behavior on border.color { ColorAnimation { duration: 120 } }

                        PathIcon {
                            anchors.centerIn: parent
                            visible: !!bub.modelData.script
                            size: 30
                            d: root.iconPaths[bub.modelData.icon] || ""
                            color: bub.hot ? root.cDark : root.cAccent
                        }

                        Image {
                            anchors.centerIn: parent
                            visible: !bub.modelData.script
                            width: 34; height: 34
                            sourceSize: Qt.size(68, 68)
                            smooth: true
                            source: Quickshell.iconPath(bub.modelData.icon, "application-x-executable")
                        }
                    }

                    Rectangle {
                        x: -width / 2
                        y: 37
                        width: lbl.width + 18
                        height: 22
                        radius: 11
                        color: bub.hot ? root.cAccent : root.cLabelBg
                        border.width: bub.hot ? 0 : 1
                        border.color: root.cBorder
                        opacity: Math.max(0, (bub.prog - 0.5) * 2)

                        Text {
                            id: lbl
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, 80)
                            elide: Text.ElideRight
                            horizontalAlignment: Text.AlignHCenter
                            text: bub.modelData.name
                            color: bub.hot ? root.cDark : root.cFg
                            font.weight: bub.hot ? Font.ExtraBold : Font.DemiBold
                            font.family: root.fontFamily
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
