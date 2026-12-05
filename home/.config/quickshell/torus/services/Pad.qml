pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs

Singleton {
    id: root

    property var pads: ({})
    property string last: ""
    readonly property bool any: Object.keys(pads).length > 0
    readonly property var wireless: Object.keys(pads).filter(m => pads[m].link === "bt" && m !== "-")
    readonly property string accent: Theme.accent.toString()
    readonly property int offAfter: Feel.padOff
    readonly property bool lit: Feel.padLight
    signal nav(string what)

    onAccentChanged: paint()
    onLitChanged: paint()

    Connections {
        target: Store
        function onGamemodeChanged() {
            root.touchAll()
        }
    }

    function nameOf(mac) {
        const d = UPower.devices.values.find(d => d.type === UPowerDeviceType.GamingInput && (d.serial || "").toLowerCase() === mac)
        return d && d.model ? d.model.replace(/ Wireless Controller$/, "") : "Controller"
    }

    function paint() {
        if (lit && any)
            Quickshell.execDetached(["torus-pad", "light", accent])
    }

    function touchAll() {
        const p = Object.assign({}, pads)
        for (const m in p)
            p[m] = Object.assign({}, p[m], { last: Date.now() })
        pads = p
    }

    function off(mac) {
        if (!pads[mac] || pads[mac].link !== "bt")
            return false
        last = "off:" + mac
        Quickshell.execDetached(["torus-pad", "off", mac])
        Island.flash("osd", { icon: "󰊴", label: nameOf(mac) + " off", value: 0, cat: "devices" }, 2000)
        return true
    }

    function offAll() {
        wireless.forEach(m => off(m))
    }

    function idle() {
        if (offAfter <= 0 || Store.gamemode)
            return
        const now = Date.now()
        wireless.forEach(m => {
            if (now - pads[m].last >= offAfter * 1000)
                off(m)
        })
    }

    function press(what) {
        if (what === "ps") {
            if (Store.gamemode && !Store.isOpen("games"))
                return
            Store.toggle("games")
        } else if (Store.isOpen("games")) {
            nav(what)
        }
    }

    function handle(line) {
        const w = line.trim().split(" ")
        if (w.length < 2)
            return
        const mac = w[1]
        const p = Object.assign({}, pads)
        if (w[0] === "pad") {
            p[mac] = { link: w[2] || "usb", last: Date.now() }
            pads = p
            paint()
        } else if (w[0] === "gone") {
            delete p[mac]
            pads = p
        } else {
            if (p[mac]) {
                p[mac] = Object.assign({}, p[mac], { last: Date.now() })
                pads = p
            }
            if (w[0] !== "active")
                press(w[0])
        }
    }

    Process {
        id: watch
        running: true
        command: ["torus-pad", "watch"]
        stdout: SplitParser {
            onRead: line => root.handle(line)
        }
        onExited: {
            root.pads = {}
            restart.start()
        }
    }

    Timer {
        id: restart
        interval: 5000
        onTriggered: watch.running = true
    }

    Timer {
        interval: Math.min(30000, Math.max(500, root.offAfter * 250))
        running: root.offAfter > 0 && root.wireless.length > 0
        repeat: true
        onTriggered: root.idle()
    }
}
