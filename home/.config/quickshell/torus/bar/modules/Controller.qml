import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.components
import qs.services

Chip {
    readonly property var pads: UPower.devices.values.filter(d => d.type === UPowerDeviceType.GamingInput && d.isPresent)
    readonly property var low: pads.length > 0 ? pads.reduce((a, b) => a.percentage <= b.percentage ? a : b) : null
    readonly property int pct: low ? Math.round(low.percentage * 100) : -1
    readonly property bool charging: pads.some(d => d.state === UPowerDeviceState.Charging)
    readonly property bool shown: pads.length > 0

    icon: "󰊴"
    iconColor: pct >= 0 && pct < 20 && !charging ? Theme.red : Theme.accent
    label: pct >= 0 ? (charging ? "󱐋" : "") + pct + "%" : ""
    widest: charging ? "󱐋100%" : "100%"
    tip: pads.map(d => (d.model || "Controller") + ": " + Math.round(d.percentage * 100) + "%" + (d.state === UPowerDeviceState.Charging ? ", charging" : d.state === UPowerDeviceState.FullyCharged ? ", full" : "")).join("\n") + (Pad.wireless.length ? "\nClick to turn off" : "")
    onClicked: Pad.offAll()
}
