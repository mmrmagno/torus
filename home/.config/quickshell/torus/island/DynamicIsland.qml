import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs
import qs.components
import qs.services
import "../components/fileuri.mjs" as U

PanelWindow {
    id: root

    readonly property bool narrow: screen ? screen.width < 1400 : false
    readonly property bool focused: Store.focusedScreen === screen
    readonly property bool flashing: Island.state === "osd" || Island.state === "notification" || Island.state === "shot" || Island.state === "trash"
    function esc(s) {
        return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }

    readonly property string resting: Island.recording ? "recording" : Island.sharing ? "sharing" : Zoom.on ? "zoom" : (SteamLog.top || BrowserDownloads.top ? "progress" : (Timers.running ? "timer" : (Focus.running ? "focus" : (narrow ? "" : (Island.player && Feel.islandOn("music") ? "media" : "idle")))))
    readonly property bool faceOn: FaceScan.state !== "idle"
    readonly property string mode: faceOn && focused ? "face" : (flashing && focused ? Island.state : resting)
    readonly property int maxPill: 460
    readonly property bool lyricRow: mode === "media" && Lyrics.line !== ""
    readonly property int pillWidth: {
        switch (mode) {
        case "face": return Math.max(190, faceText.implicitWidth + 64)
        case "osd": return Math.min(maxPill, Math.max(300, osdRow.implicitWidth + 40))
        case "notification": return 440
        case "shot": return Math.max(460, shotRow.implicitWidth + 20)
        case "trash": return 400
        case "recording": return Math.max(170, recText.implicitWidth + 56)
        case "sharing": return Math.min(maxPill, Math.max(190, shareText.implicitWidth + 56))
        case "zoom": return zoomRow.implicitWidth + 48
        case "progress": return Math.min(maxPill, Math.max(220, progressRow.implicitWidth + 44))
        case "focus": return 150
        case "timer": return Math.min(maxPill, Math.max(150, timerText.implicitWidth + 56))
        case "media": return lyricRow ? 440 : 380
        case "idle": return Math.min(360, Math.max(170, idleText.implicitWidth + 64))
        default: return 0
        }
    }
    readonly property int pillHeight: mode === "notification" ? 56 : (mode === "shot" ? 92 : Store.barHeight)

    property var osdData: ({})
    property var noteData: ({})
    property var shotData: ({})
    Binding { target: root; property: "osdData"; value: Island.flashData; when: root.mode === "osd"; restoreMode: Binding.RestoreNone }
    Binding { target: root; property: "noteData"; value: Island.flashData; when: root.mode === "notification"; restoreMode: Binding.RestoreNone }
    Binding { target: root; property: "shotData"; value: Island.flashData; when: root.mode === "shot"; restoreMode: Binding.RestoreNone }
    Binding { target: Island; property: "dragUri"; value: shotDrag.uri; when: root.focused && root.mode === "shot"; restoreMode: Binding.RestoreNone }
    property var trashData: ({})
    Binding { target: root; property: "trashData"; value: Island.flashData; when: root.mode === "trash"; restoreMode: Binding.RestoreNone }

    readonly property string fit: {
        const r = ({ osd: osdRow, progress: progressRow, timer: timerRow, sharing: sharingRow })[mode]
        return r ? mode + ":" + Math.ceil(r.width) + "/" + pillWidth : ""
    }
    onFitChanged: Island.reportFit(screen.name, fit)
    readonly property int barHole: narrow || mode === "" ? 0 : pillWidth
    onBarHoleChanged: Island.setHole(screen.name, barHole)
    onModeChanged: Island.report(screen.name, mode === "" ? "hidden" : mode)
    Component.onDestruction: delete Store.musicSpots[spotOf]
    property string spotOf: ""
    Component.onCompleted: {
        spotOf = screen.name
        Store.musicSpots[screen.name] = () => root.visible && root.mode === "media" && Island.player && Island.player.identity === "torus music" ? Fly.box(diskSpot, diskSpot.width / 2) : null
        Island.report(screen.name, mode === "" ? "hidden" : mode)
        Island.setHole(screen.name, barHole)
    }

    anchors.top: true
    margins.top: narrow ? Store.barGap - 4 : (Store.barPreset === "compact" ? 3 : 4)
    implicitWidth: 560
    implicitHeight: 104
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: !Store.barHidden
    property bool maskFlip: false
    Region { id: maskA; item: pill }
    Region { id: maskB; item: pill }
    mask: maskFlip ? maskA : maskB
    onVisibleChanged: if (visible) Qt.callLater(() => { root.maskFlip = !root.maskFlip })
    WlrLayershell.namespace: "torus-island"
    WlrLayershell.layer: WlrLayer.Top

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        width: root.pillWidth
        height: root.pillHeight
        radius: Math.min(height / 2, 20)
        color: Qt.alpha(Theme.base, Theme.glassCard)
        border.width: 1
        border.color: root.mode === "face" ? (FaceScan.state === "fail" ? Qt.alpha(Theme.red, 0.8) : FaceScan.state === "ok" ? Qt.alpha(Theme.green, 0.8) : Qt.alpha(Theme.accent, 0.6)) : root.mode === "recording" ? Qt.alpha(Theme.red, 0.7) : root.mode === "sharing" ? Qt.alpha(Theme.peach, 0.7) : Qt.alpha(Theme.accent, 0.35)
        opacity: root.mode === "" ? 0 : 1
        clip: true
        Behavior on width { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
        Behavior on height { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

        Press { target: pill; down: pillArea.pressed && root.mode !== "shot" && root.mode !== "trash" }
        MouseArea {
            id: pillArea
            anchors.fill: parent
            anchors.margins: pressed ? -3 : 0
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            hoverEnabled: root.mode === "media"
            onEntered: if (Island.player && Island.player.identity === "torus music") Music.warm()
            onClicked: mouse => {
                if (root.mode === "focus" && mouse.button === Qt.RightButton)
                    Focus.stop()
                else if (root.mode === "timer")
                    mouse.button === Qt.RightButton ? Timers.stop() : Timers.togglePause()
                else if (root.mode === "notification")
                    Store.openFrom("center", pill)
                else if (root.mode === "recording")
                    Quickshell.execDetached(["torus-record", "toggle"])
                else if (root.mode === "zoom")
                    Zoom.reset()
                else if (root.mode === "media" && mouse.button === Qt.RightButton && Island.player)
                    Island.player.togglePlaying()
                else if (root.mode === "media" && Island.player && Island.player.identity === "torus music")
                    Store.toggleFrom("music", diskSpot)
                else
                    Store.toggleFrom("dashboard", pill)
            }
            onWheel: wheel => {
                if (root.mode !== "media" || !Island.player)
                    return
                const sideways = wheel.angleDelta.x !== 0 || (wheel.modifiers & Qt.ShiftModifier)
                const d = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x
                if (sideways)
                    d > 0 ? Island.player.next() : Island.player.previous()
                else
                    Island.nudgePlayerVolume(d > 0 ? 0.05 : -0.05)
            }
        }

        RowLayout {
            opacity: root.mode === "face" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "face" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "face" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp5
            FaceRing {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                phase: FaceScan.state
            }
            Text {
                id: faceText
                text: FaceScan.state === "ok" ? "Recognized" : FaceScan.state === "fail" ? (FaceScan.reason === "too dark" ? "Too dark" : "Not recognized") : "Looking for you"
                color: FaceScan.state === "fail" ? Theme.red : Theme.text
                font.family: Theme.fontUi
                font.pixelSize: Theme.fontSize
            }
        }

        RowLayout {
            opacity: root.mode === "idle" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "idle" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "idle" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp4
            readonly property var win: Island.win
            readonly property string appId: win && win.wayland && win.wayland.appId ? win.wayland.appId : ""
            IconImage {
                implicitSize: 16
                visible: parent.appId !== ""
                source: {
                    const e = DesktopEntries.applications.values.length >= 0 ? DesktopEntries.heuristicLookup(parent.appId) : null
                    return Quickshell.iconPath(e ? e.icon : "", "application-x-executable")
                }
            }
            Text {
                id: idleText
                text: Island.winTitle || "marc @ os"
                color: Theme.text
                font.family: Theme.fontUi
                font.pixelSize: Theme.fontSize
                elide: Text.ElideRight
                Layout.maximumWidth: 280
            }
        }

        RowLayout {
            opacity: root.mode === "media" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "media" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "media" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 14
            spacing: Theme.sp4

            Item {
                id: diskSpot
                opacity: Fly.moving && Fly.name === "music" && Fly.screenName === root.screen.name ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                Layout.preferredWidth: root.pillHeight - 6
                Layout.preferredHeight: root.pillHeight - 6

                ProgressRing {
                    id: songRing
                    visible: Island.songLength > 0
                    anchors.fill: parent
                    anchors.margins: -1
                    thickness: 1.5
                    value: sweep >= 0 ? sweep : Island.songPart
                    property real sweep: -1
                    SequentialAnimation {
                        id: firstSweep
                        NumberAnimation { target: songRing; property: "sweep"; from: 0; to: 1; duration: 700 * Theme.motion; easing.type: Easing.InOutCubic }
                        PauseAnimation { duration: 120 * Theme.motion }
                        PropertyAction { target: songRing; property: "sweep"; value: -1 }
                    }
                    NumberAnimation { id: firstDisk; target: diskSpot; property: "scale"; from: 0.5; to: 1; duration: 700 * Theme.motion; easing.type: Easing.OutBack }
                    Connections {
                        target: Island
                        function onFirstSong() {
                            if (Theme.motion === 0)
                                return
                            firstSweep.restart()
                            firstDisk.restart()
                        }
                    }
                }
                ClippingRectangle {
                    id: disk
                    anchors.fill: parent
                    anchors.margins: songRing.visible ? 3 : 0
                    radius: width / 2
                    color: Theme.crust
                    border.width: songRing.visible ? 0 : 1
                    border.color: Qt.alpha(Theme.accent, 0.5)

                    Text {
                        anchors.centerIn: parent
                        visible: art.status !== Image.Ready
                        text: "󰎆"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fsMd
                    }
                    Image {
                        id: art
                        anchors.fill: parent
                        anchors.margins: songRing.visible ? 0 : 1
                        source: Island.player ? Island.player.trackArtUrl : ""
                        sourceSize.width: 64
                        sourceSize.height: 64
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: 5
                        height: 5
                        radius: 2.5
                        color: Theme.base
                        border.width: 1
                        border.color: Qt.alpha(Theme.text, 0.4)
                    }
                    RotationAnimation on rotation {
                        running: root.mode === "media" && Theme.motion > 0
                        paused: running && !(Island.player && Island.player.isPlaying && root.focused)
                        from: 0
                        to: 360
                        duration: 6000
                        loops: Animation.Infinite
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: -1

                Text {
                    Layout.fillWidth: true
                    text: Island.player ? root.esc(Island.player.trackTitle) + (Island.player.trackArtist ? "<font color=\"" + Theme.subtext + "\">&nbsp; " + root.esc(Island.player.trackArtist) + "</font>" : "") : ""
                    textFormat: Text.StyledText
                    color: Theme.text
                    font.family: Theme.fontUi
                    font.pixelSize: root.lyricRow ? Theme.fontSize - 1 : Theme.fontSize
                    font.weight: root.lyricRow ? Font.DemiBold : Font.Normal
                    elide: Text.ElideRight
                }
                Text {
                    id: lyric
                    Layout.fillWidth: true
                    visible: root.lyricRow
                    text: Lyrics.line
                    color: Theme.accent
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fontSize - 2
                    font.italic: true
                    elide: Text.ElideRight
                    Behavior on text {
                        SequentialAnimation {
                            NumberAnimation { target: lyric; property: "opacity"; to: 0; duration: Theme.durFast }
                            PropertyAction {}
                            NumberAnimation { target: lyric; property: "opacity"; to: 1; duration: Theme.durMed }
                        }
                    }
                }
            }

            Bars { count: 8; maxHeight: 14; barWidth: 3; live: root.focused }
        }

        RowLayout {
            id: osdRow
            width: Math.min(implicitWidth, root.maxPill - 40)
            opacity: root.mode === "osd" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "osd" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "osd" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp5
            Text {
                text: root.osdData.icon || ""
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSize + 3
            }
            Rectangle {
                visible: root.osdData.value !== undefined && root.osdData.value >= 0
                Layout.preferredWidth: 150
                Layout.preferredHeight: 6
                radius: Theme.rXs
                color: Theme.surface1
                Rectangle {
                    width: parent.width * Math.min(1, Math.max(0, root.osdData.value || 0))
                    height: parent.height
                    radius: Theme.rXs
                    color: (root.osdData.value || 0) > 1 ? Theme.peach : Theme.accent
                    Behavior on width { NumberAnimation { duration: Theme.durFast } }
                }
            }
            Text {
                text: root.osdData.label || ""
                Layout.fillWidth: true
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSize
            }
        }

        RowLayout {
            opacity: root.mode === "notification" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "notification" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "notification" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 16
            spacing: Theme.sp5
            DoneRing {
                visible: root.noteData.done === true
                of: root.noteData
                on: root.mode === "notification" && visible
            }
            NotifIcon {
                visible: root.noteData.done !== true
                size: 28
                image: root.noteData.image || ""
                appIcon: root.noteData.icon || ""
                app: root.noteData.app || ""
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    Layout.fillWidth: true
                    text: root.noteData.summary || ""
                    color: Theme.text
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fontSize + 1
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: root.noteData.body || root.noteData.app || ""
                    color: Theme.subtext
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fontSize - 1
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
            }
        }

        RowLayout {
            id: shotRow
            opacity: root.mode === "shot" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "shot" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "shot" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.fill: parent
            anchors.margins: 10
            spacing: Theme.sp6
            readonly property string path: root.shotData.path || ""

            HoverHandler { onHoveredChanged: if (!shotDrag.dragging) Island.hold(hovered) }

            ClippingRectangle {
                id: shotThumb
                Layout.preferredWidth: 112
                Layout.preferredHeight: 63
                radius: Theme.radius
                color: Theme.crust
                Image {
                    anchors.fill: parent
                    source: U.uriOf(shotRow.path)
                    sourceSize.width: 256
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                }
                FileDrag {
                    id: shotDrag
                    anchors.fill: parent
                    path: shotRow.path
                    picture: shotThumb
                    onDraggingChanged: Island.hold(dragging)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.sp3
                Text {
                    text: "Screenshot copied"
                    color: Theme.text
                    font.family: Theme.fontUi
                    font.pixelSize: Theme.fontSize + 1
                    font.weight: Font.DemiBold
                }
                Row {
                    spacing: Theme.sp3
                    Repeater {
                        model: [["󰏫", "Edit"], ["󰊄", "Text"], ["󰐃", "Pin"], ["󰉋", "Folder"], ["󰆴", "Delete"]]
                        Rectangle {
                            id: shotBtn
                            required property var modelData
                            width: shotLabel.implicitWidth + 30
                            height: 26
                            radius: 13
                            color: shotHover.hovered ? (modelData[1] === "Delete" ? Theme.red : Theme.accent) : Theme.surface0
                            Behavior on color { ColorAnimation { duration: Theme.durFast } }
                            Row {
                                anchors.centerIn: parent
                                spacing: 5
                                Text { text: shotBtn.modelData[0]; color: shotHover.hovered ? Theme.crust : Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fsMd; anchors.verticalCenter: parent.verticalCenter }
                                Text { id: shotLabel; text: shotBtn.modelData[1]; color: shotHover.hovered ? Theme.crust : Theme.text; font.family: Theme.fontUi; font.pixelSize: Theme.fsSm; anchors.verticalCenter: parent.verticalCenter }
                            }
                            HoverHandler { id: shotHover; cursorShape: Qt.PointingHandCursor }
                            Tap { onTapped: Island.shotAct(shotBtn.modelData[1]) }
                        }
                    }
                }
            }
        }

        TrashFace {
            opacity: root.mode === "trash" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "trash" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "trash" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 8
            info: root.trashData
            onUndo: Island.trashUndo()
            HoverHandler { onHoveredChanged: Island.hold(hovered) }
        }

        RowLayout {
            opacity: root.mode === "focus" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "focus" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "focus" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp4
            Canvas {
                id: ring
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                property real p: Focus.progress
                onPChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    c.lineWidth = 2.5
                    c.strokeStyle = Theme.surface1
                    c.beginPath(); c.arc(8, 8, 6, 0, 2 * Math.PI); c.stroke()
                    c.strokeStyle = Theme.accent
                    c.beginPath(); c.arc(8, 8, 6, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * (1 - p)); c.stroke()
                }
            }
            Text {
                text: "Focus " + String(Math.floor(Focus.left / 60)).padStart(2, "0") + ":" + String(Focus.left % 60).padStart(2, "0")
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSize
            }
        }

        RowLayout {
            id: timerRow
            width: Math.min(implicitWidth, root.maxPill - 44)
            opacity: root.mode === "timer" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "timer" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "timer" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp4
            Canvas {
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                property real p: Timers.progress
                property bool sw: Timers.stopwatch
                onPChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    c.lineWidth = 2.5
                    c.strokeStyle = Theme.surface1
                    c.beginPath(); c.arc(8, 8, 6, 0, 2 * Math.PI); c.stroke()
                    c.strokeStyle = Timers.paused ? Theme.overlay : (sw ? Theme.teal : Theme.peach)
                    c.beginPath(); c.arc(8, 8, 6, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * (sw ? p : 1 - p)); c.stroke()
                }
            }
            Text {
                id: timerText
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: (Timers.stopwatch ? "󱎫 " : "󰔛 ") + Timers.text + (Timers.label ? "  " + Timers.label : "") + (Timers.paused ? "  paused" : "")
                color: Timers.paused ? Theme.overlay : Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSize
            }
        }

        RowLayout {
            id: sharingRow
            width: Math.min(implicitWidth, root.maxPill - 44)
            opacity: root.mode === "sharing" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "sharing" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "sharing" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp4
            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: Theme.peach
                SequentialAnimation on opacity {
                    running: root.mode === "sharing" && Theme.motion > 0
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.3; duration: 900 }
                    NumberAnimation { to: 1; duration: 900 }
                }
            }
            Text {
                id: shareText
                Layout.fillWidth: true
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.fontUi
                font.pixelSize: Theme.fontSize
                text: "Sharing " + Island.shareApps.join(", ")
            }
        }

        RowLayout {
            id: zoomRow
            opacity: root.mode === "zoom" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "zoom" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "zoom" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp4
            Text {
                text: "󰍉"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSize
            }
            Text {
                text: "Zoom " + (Math.round(Zoom.level * 10) / 10) + "x"
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSize
            }
            KeyHints {
                hints: [["SUPER+Ctrl+Z", "off"]]
            }
        }

        RowLayout {
            id: progressRow
            width: Math.min(implicitWidth, root.maxPill - 44)
            opacity: root.mode === "progress" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "progress" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "progress" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp4
            ProgressRing {
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                readonly property var job: SteamLog.top || BrowserDownloads.top
                value: job ? (job.pct < 0 ? -1 : job.pct / 100) : 0
                tint: job && job.kind !== "shader" ? Theme.sapphire : Theme.accent
            }
            Text {
                Layout.fillWidth: true
                readonly property var job: SteamLog.top || BrowserDownloads.top
                text: job ? job.name : ""
                elide: Text.ElideMiddle
                color: Theme.text
                font.family: Theme.fontUi
                font.pixelSize: Theme.fontSize
            }
            Text {
                color: Theme.text
                font.family: Theme.fontUi
                font.features: ({ "tnum": 1 })
                font.pixelSize: Theme.fontSize
                text: {
                    const j = SteamLog.top || BrowserDownloads.top
                    if (!j)
                        return ""
                    if (j.kind === "browser")
                        return j.size + (j.speed ? ", " + j.speed : "")
                    const what = j.kind === "download" ? (j.speed || "downloading") : "shaders"
                    const left = SteamLog.left(j.left)
                    return what + " " + j.pct + "%" + (left ? ", " + left : "")
                }
            }
        }

        RowLayout {
            opacity: root.mode === "recording" ? 1 : 0
            visible: opacity > 0
            transform: Translate { y: root.mode === "recording" ? 0 : -6; Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: root.mode === "recording" ? Theme.durMed : Theme.durFast; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            spacing: Theme.sp4
            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: Theme.red
                SequentialAnimation on opacity {
                    running: root.mode === "recording" && Theme.motion > 0
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.25; duration: 700 }
                    NumberAnimation { to: 1; duration: 700 }
                }
            }
            Text {
                id: recText
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSize
                text: "REC 00:00"
                Timer {
                    interval: 500
                    repeat: true
                    running: root.mode === "recording"
                    triggeredOnStart: true
                    onTriggered: {
                        const s = Math.max(0, Math.floor((Date.now() - Island.recordStart) / 1000))
                        recText.text = "REC " + String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0") + (Island.sharing ? "  sharing" : "")
                    }
                }
            }
        }
    }
}
