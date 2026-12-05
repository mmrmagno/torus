//@ pragma Env QT_QPA_PLATFORMTHEME=qt6ct
import QtQuick
import Quickshell
import qs.bar
import qs.services
import qs.notifications
import qs.island
import qs.lock
import qs.widgets
import qs.clip
import qs.ai
import qs.polkit
import qs.corners
import qs.session
import qs.studio
import qs.capture
import qs.background
import qs.dashboard
import qs.overview
import qs.switcher
import qs.cheatsheet
import qs.games
import qs.music
import qs.palette
import qs.network
import qs.updates
import qs.ocr
import qs.ruler
import qs.draw
import qs.pin
import qs.processes
import qs.spire
import qs.fly

ShellRoot {
    Component.onCompleted: {
        DeviceBattery.startedAt = Date.now()
        GpuWatch.last
        Pad.any
    }

    Variants {
        model: Quickshell.screens
        Scope {
            id: scope
            required property var modelData
            Background { screen: scope.modelData }
            DonutLayer { screen: scope.modelData }
            Widgets { screen: scope.modelData }
            Corners { screen: scope.modelData }
        }
    }

    Variants {
        model: Quickshell.screens
        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: Quickshell.screens
        DynamicIsland {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: Pins.list
        PinWindow {}
    }

    Popups {}
    Center {}
    Logout {}
    SessionPanel {}
    OcrPanel {}
    Ruler {}
    Draw {}
    ProcPanel {}
    ThemeStudio {}
    CaptureStudio {}
    Dashboard {}
    Overview {}
    AltTab {}
    CheatSheet {}
    ClipPanel {}
    CommandPanel {}
    GameHub {}
    MusicPanel {}
    SpireHub {}
    NetPanel {}
    UpdatesPanel {}
    AiPanel {}
    Fly {}
    Polkit {}
    Lock {}
    Ipc {}

    Connections {
        target: Quickshell
        function onReloadCompleted() {
            Quickshell.inhibitReloadPopup()
        }
    }
}
