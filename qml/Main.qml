import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: root
    visible: true
    visibility: Window.Maximized
    minimumWidth: 900
    minimumHeight: 600
    title: "Vesper"
    color: "#10151d"

    property bool launcherOpen: false
    property string searchText: ""
    property string launchMessage: ""
    property string currentTime: Qt.formatDateTime(new Date(), "ddd, d MMM  •  hh:mm")

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = Qt.formatDateTime(new Date(), "ddd, d MMM  •  hh:mm")
    }

    Shortcut {
        sequence: "Meta"
        onActivated: root.launcherOpen = !root.launcherOpen
    }
    Shortcut {
        sequence: "Escape"
        onActivated: root.launcherOpen = false
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#182331" }
            GradientStop { position: 0.52; color: "#111923" }
            GradientStop { position: 1.0; color: "#0c1119" }
        }
    }

    // Top system panel
    Rectangle {
        id: panel
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 58
        color: "#d916202b"
        border.color: "#263545"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 22
            anchors.rightMargin: 22
            spacing: 18

            ToolButton {
                text: "◈  VESPER"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                palette.buttonText: "#e4edf7"
                onClicked: root.launcherOpen = !root.launcherOpen
                background: Rectangle {
                    radius: 9
                    color: parent.down ? "#34465a" : (parent.hovered ? "#29394b" : "transparent")
                }
            }

            Rectangle {
                Layout.fillHeight: true
                Layout.topMargin: 16
                Layout.bottomMargin: 16
                width: 1
                color: "#405064"
            }

            Label {
                text: "WORKSPACE  01"
                color: "#91a3b8"
                font.pixelSize: 11
                font.letterSpacing: 1.4
            }

            Item { Layout.fillWidth: true }

            Label {
                text: root.currentTime
                color: "#c3d0df"
                font.pixelSize: 12
            }

            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: "#77c7a2"
            }
            Label {
                text: "SYSTEM READY"
                color: "#9bb5aa"
                font.pixelSize: 10
                font.letterSpacing: 1
            }
        }
    }

    // Main workspace
    ColumnLayout {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -14
        spacing: 12

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "VESPER"
            color: "#e5edf6"
            font.pixelSize: 42
            font.weight: Font.Light
            font.letterSpacing: 8
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "A calmer place to work."
            color: "#8fa1b5"
            font.pixelSize: 14
        }
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 22
            width: 420
            height: 1
            color: "#354455"
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 12
            text: "YOUR DESKTOP. YOUR WORKFLOW."
            color: "#708398"
            font.pixelSize: 10
            font.letterSpacing: 2
        }
        Button {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 18
            text: "Open app launcher"
            onClicked: root.launcherOpen = true
            contentItem: Text {
                text: parent.text
                color: "#e8f0f8"
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                implicitWidth: 190
                implicitHeight: 42
                radius: 9
                color: parent.hovered ? "#344a60" : "#293b4e"
                border.color: "#49617a"
            }
        }
    }

    // Bottom dock
    Rectangle {
        id: dock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 22
        width: dockRow.implicitWidth + 24
        height: 66
        radius: 16
        color: "#e51b2633"
        border.color: "#3a4b5e"
        border.width: 1

        Row {
            id: dockRow
            anchors.centerIn: parent
            spacing: 8

            Repeater {
                model: [
                    { label: "Files", glyph: "▤", app: "files" },
                    { label: "Browser", glyph: "◎", app: "browser" },
                    { label: "Terminal", glyph: ">_", app: "terminal" },
                    { label: "Editor", glyph: "⌘", app: "editor" },
                    { label: "Settings", glyph: "⚙", app: "settings" }
                ]
                delegate: ToolButton {
                    width: 48
                    height: 48
                    text: modelData.glyph
                    font.pixelSize: 21
                    palette.buttonText: "#dce7f3"
                    ToolTip.visible: hovered
                    ToolTip.text: modelData.label
                    onClicked: {
                        if (!vesper.launchApp(modelData.app))
                            root.launchMessage = modelData.label + " is not installed or could not be started."
                        else
                            root.launchMessage = ""
                    }
                    background: Rectangle {
                        radius: 11
                        color: parent.down ? "#43566b" : (parent.hovered ? "#34475b" : "transparent")
                    }
                }
            }
        }
    }

    // Launcher overlay
    Rectangle {
        id: launcher
        visible: root.launcherOpen
        z: 10
        anchors.left: parent.left
        anchors.top: panel.bottom
        anchors.leftMargin: 18
        anchors.topMargin: 12
        width: 370
        height: 430
        radius: 16
        color: "#f01a2532"
        border.color: "#45586d"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            Label {
                text: "Applications"
                color: "#e5edf6"
                font.pixelSize: 20
                font.weight: Font.Medium
            }
            TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: "Search applications..."
                color: "#e6edf5"
                placeholderTextColor: "#7f91a5"
                onTextChanged: root.searchText = text.toLowerCase()
                background: Rectangle {
                    radius: 8
                    color: "#222f3e"
                    border.color: "#405368"
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 10
                columnSpacing: 10

                Repeater {
                    model: [
                        { label: "Files", glyph: "▤", app: "files" },
                        { label: "Web browser", glyph: "◎", app: "browser" },
                        { label: "Terminal", glyph: ">_", app: "terminal" },
                        { label: "Code editor", glyph: "⌘", app: "editor" },
                        { label: "System settings", glyph: "⚙", app: "settings" }
                    ]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 82
                        radius: 10
                        color: appMouse.containsMouse ? "#34485d" : "#253342"
                        border.color: "#3b4e62"
                        visible: modelData.label.toLowerCase().includes(root.searchText)

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 12
                            Label {
                                text: modelData.glyph
                                color: "#dce8f4"
                                font.pixelSize: 23
                            }
                            Label {
                                Layout.fillWidth: true
                                text: modelData.label
                                color: "#dce5ef"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                        MouseArea {
                            id: appMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (!vesper.launchApp(modelData.app))
                                    root.launchMessage = modelData.label + " is not installed or could not be started."
                                else {
                                    root.launchMessage = ""
                                    root.launcherOpen = false
                                }
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }
            Label {
                Layout.fillWidth: true
                text: root.launchMessage.length ? root.launchMessage : "Apps open in your existing Linux session."
                color: root.launchMessage.length ? "#e6b78d" : "#8497ab"
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }
    }

    Label {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 18
        anchors.bottomMargin: 8
        text: "VESPER 0.1.0  •  PREVIEW"
        color: "#64768a"
        font.pixelSize: 9
        font.letterSpacing: 1
    }
}
