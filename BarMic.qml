import QtQuick
import qs.sdk

BarFace {
    id: root

    readonly property string status: plugin.main ? plugin.main.status : "idle"
    readonly property bool recording: status === "recording"
    readonly property bool transcribing: status === "transcribing"

    // Takes no room on the bar while there is nothing to show.
    readonly property bool hidden: !isPreview && plugin.setting("whileActive", false) && !recording && !transcribing
    property bool isFaceVisible: !hidden
    implicitWidth: hidden ? 0 : (isVertical ? barHeight : span + padding * 2)
    implicitHeight: hidden ? 0 : (isVertical ? side + padding * 2 : barHeight)

    property real phase: 0

    readonly property int bars: plugin.setting("bars", 12)
    readonly property real side: root.s(isCompact ? 22 : 28)
    // As wide as the bars while they show. A vertical bar has no room to grow.
    readonly property real span: (recording || transcribing) && !isVertical
        ? Math.max(side, bars * root.s(3) + (bars - 1) * root.s(2)) : side

    NumberAnimation on phase {
        running: root.transcribing
        from: 0
        to: 2 * Math.PI
        duration: 900
        loops: Animation.Infinite
    }

    padding: s(5)
    tooltip: recording ? plugin.t("tip_recording", "Recording")
        : transcribing ? plugin.t("tip_transcribing", "Transcribing")
        : status === "denied" ? plugin.t("tip_no_permission", "Not allowed to run programs")
        : status === "offline" ? plugin.t("tip_offline", "Hex isn't running")
        : plugin.t("tip_idle", "Click to start or stop dictation\nRight-click to paste the last one")
    onClicked: if (!isPreview && plugin.main) plugin.main.run(["dictation", "toggle"])
    onRightClicked: if (!isPreview && plugin.main) plugin.main.run(["paste-last"])

    Item {
        width: root.span
        height: root.side

        PluginIcon {
            anchors.centerIn: parent
            visible: !root.recording && !root.transcribing
            text: root.status === "offline" || root.status === "denied" ? "󰍭" : "󰍬"
            font.pixelSize: root.s(15)
        }

        // The voice while recording, then a slow ripple while transcribing.
        Row {
            anchors.centerIn: parent
            visible: root.recording || root.transcribing
            spacing: root.s(2)

            Repeater {
                model: root.isVertical ? 5 : root.bars

                Rectangle {
                    required property int index
                    readonly property real level: root.recording
                        ? (plugin.main ? plugin.main.levels[index] || 0 : 0)
                        : 0.25 + 0.25 * Math.sin(root.phase - index * 0.9)

                    anchors.verticalCenter: parent.verticalCenter
                    width: root.s(3)
                    height: width + level * (root.s(18) - width)
                    radius: width / 2
                    color: root.plugin.theme.blue

                    Behavior on height { NumberAnimation { duration: 60 } }
                }
            }
        }
    }
}
