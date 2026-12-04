import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: root
    visible: true
    width: 1280
    height: 800
    minimumWidth: 900
    minimumHeight: 600
    title: "Vesper"
    color: "#0d131c"

    property bool launcherOpen: false
    property string searchText: ""
    property string accentColor: "#8eb5d8"
    property string currentTime: Qt.formatDateTime(new Date(), "hh:mm")
    property string currentDate: Qt.formatDateTime(new Date(), "ddd, d MMM yyyy")
    property int windowStack: 1

    property var appCatalog: [
        { id: "files", title: "Files", glyph: "▤", subtitle: "Your Vesper folders" },
        { id: "notes", title: "Notes", glyph: "✎", subtitle: "A simple private notepad" },
        { id: "settings", title: "Settings", glyph: "⚙", subtitle: "Make Vesper yours" },
        { id: "about", title: "About Vesper", glyph: "◈", subtitle: "System information" }
    ]

    ListModel { id: windowsModel }

    function openApp(id) {
        for (var i = 0; i < windowsModel.count; ++i) {
            if (windowsModel.get(i).appId === id) {
                windowsModel.setProperty(i, "stackOrder", ++windowStack)
                return
            }
        }
        var appInfo = appCatalog.find(function (entry) { return entry.id === id })
        if (!appInfo)
            return
        var offset = (windowsModel.count % 5) * 28
        windowsModel.append({
            appId: id,
            appTitle: appInfo.title,
            windowX: 190 + offset,
            windowY: 112 + offset,
            stackOrder: ++windowStack
        })
        launcherOpen = false
        searchText = ""
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.currentTime = Qt.formatDateTime(new Date(), "hh:mm")
            root.currentDate = Qt.formatDateTime(new Date(), "ddd, d MMM yyyy")
        }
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
            GradientStop { position: 0.0; color: "#1a2939" }
            GradientStop { position: 0.48; color: "#111b27" }
            GradientStop { position: 1.0; color: "#0b1119" }
        }
    }

    // Quiet desktop lighting.
    Rectangle {
        width: 540
        height: 540
        radius: 270
        x: parent.width * 0.56
        y: parent.height * 0.18
        color: "#102c4050"
        opacity: 0.28
    }

    // Top panel
    Rectangle {
        id: panel
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 54
        color: "#e6121b26"
        border.color: "#29394a"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            spacing: 16

            ToolButton {
                text: "◈  VESPER"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                palette.buttonText: "#e6edf5"
                onClicked: root.launcherOpen = !root.launcherOpen
                background: Rectangle {
                    radius: 8
                    color: parent.down ? "#35495e" : (parent.hovered ? "#293b4e" : "transparent")
                }
            }

            Rectangle {
                width: 1
                Layout.fillHeight: true
                Layout.topMargin: 15
                Layout.bottomMargin: 15
                color: "#394a5d"
            }

            Label {
                text: "PERSONAL WORKSPACE"
                color: "#8094a9"
                font.pixelSize: 10
                font.letterSpacing: 1.5
            }

            Item { Layout.fillWidth: true }

            Label {
                text: root.currentDate
                color: "#91a2b5"
                font.pixelSize: 11
            }
            Label {
                text: root.currentTime
                color: "#e0e8f1"
                font.pixelSize: 13
                font.weight: Font.Medium
            }
            Rectangle {
                width: 7
                height: 7
                radius: 4
                color: "#83c5a4"
            }
        }
    }

    // Desktop welcome area
    ColumnLayout {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -24
        spacing: 10
        visible: windowsModel.count === 0

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "VESPER"
            color: "#e7eef6"
            font.pixelSize: 48
            font.weight: Font.Light
            font.letterSpacing: 10
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "A calmer place to work."
            color: "#91a4b8"
            font.pixelSize: 15
        }
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 18
            width: 280
            height: 1
            color: "#35495d"
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 8
            text: "YOUR SPACE. YOUR FLOW."
            color: "#6f8499"
            font.pixelSize: 10
            font.letterSpacing: 2.2
        }
        Button {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 18
            text: "Open Vesper"
            onClicked: root.launcherOpen = true
            contentItem: Text {
                text: parent.text
                color: "#edf4fb"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                implicitWidth: 150
                implicitHeight: 40
                radius: 9
                color: parent.hovered ? "#3a536c" : "#2b4055"
                border.color: "#4a6681"
            }
        }
    }

    // App windows are native Vesper UI, not host desktop windows.
    Repeater {
        model: windowsModel
        delegate: Rectangle {
            id: frame
            x: windowX
            y: windowY
            width: appId === "notes" ? 610 : 540
            height: appId === "notes" ? 470 : 390
            z: stackOrder
            radius: 13
            color: "#f018232f"
            border.color: "#43576b"
            border.width: 1
            clip: true

            MouseArea {
                anchors.fill: parent
                onPressed: windowsModel.setProperty(index, "stackOrder", ++root.windowStack)
                acceptedButtons: Qt.LeftButton
                propagateComposedEvents: true
            }

            Rectangle {
                id: titleBar
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 48
                color: "#202d3b"
                radius: 13

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 10
                    spacing: 10
                    Label {
                        text: root.appCatalog.find(function (entry) { return entry.id === appId }).glyph
                        color: root.accentColor
                        font.pixelSize: 17
                    }
                    Label {
                        Layout.fillWidth: true
                        text: appTitle
                        color: "#e5edf5"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                    ToolButton {
                        text: "×"
                        font.pixelSize: 19
                        palette.buttonText: "#aebdcb"
                        onClicked: windowsModel.remove(index)
                        background: Rectangle {
                            radius: 7
                            color: parent.hovered ? "#75434a" : "transparent"
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.rightMargin: 48
                    property point pressOffset
                    onPressed: {
                        pressOffset = Qt.point(mouse.x, mouse.y)
                        windowsModel.setProperty(index, "stackOrder", ++root.windowStack)
                    }
                    onPositionChanged: {
                        if (pressed) {
                            frame.x = Math.max(0, Math.min(root.width - 120, frame.x + mouse.x - pressOffset.x))
                            frame.y = Math.max(panel.height, Math.min(root.height - 100, frame.y + mouse.y - pressOffset.y))
                            pressOffset = Qt.point(mouse.x, mouse.y)
                        }
                    }
                }
            }

            Loader {
                id: appContent
                anchors.top: titleBar.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 1
                sourceComponent: appId === "files" ? filesComponent
                               : appId === "notes" ? notesComponent
                               : appId === "settings" ? settingsComponent
                               : aboutComponent
            }

            Rectangle {
                width: 18
                height: 18
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                color: "transparent"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.SizeFDiagCursor
                    property real startWidth
                    property real startHeight
                    onPressed: {
                        startWidth = frame.width
                        startHeight = frame.height
                    }
                    onPositionChanged: {
                        if (pressed) {
                            frame.width = Math.max(380, startWidth + mouse.x)
                            frame.height = Math.max(280, startHeight + mouse.y)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: filesComponent
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12
            Label {
                text: "Your Vesper space"
                color: "#e5edf5"
                font.pixelSize: 19
                font.weight: Font.Medium
            }
            Label {
                text: "These folders belong to Vesper and are stored separately from your desktop files."
                color: "#91a2b5"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
            Rectangle {
                Layout.fillWidth: true
                height: 38
                radius: 7
                color: "#202d3b"
                border.color: "#34495e"
                Label {
                    anchors.centerIn: parent
                    text: vesper.dataDirectory
                    color: "#9fb2c6"
                    font.pixelSize: 10
                    elide: Text.ElideMiddle
                    width: parent.width - 20
                    horizontalAlignment: Text.AlignHCenter
                }
            }
            Repeater {
                model: vesper.folders()
                delegate: Rectangle {
                    Layout.fillWidth: true
                    height: 48
                    radius: 8
                    color: "#202d3b"
                    border.color: "#34485c"
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        Label { text: "▰"; color: root.accentColor; font.pixelSize: 16 }
                        Label {
                            Layout.fillWidth: true
                            text: modelData
                            color: "#dce6f0"
                            font.pixelSize: 12
                        }
                        Label { text: "Vesper folder"; color: "#71869b"; font.pixelSize: 10 }
                    }
                }
            }
            Item { Layout.fillHeight: true }
            Label {
                text: "Files app foundation · folder browsing is being expanded."
                color: "#6f8499"
                font.pixelSize: 10
            }
        }
    }

    Component {
        id: notesComponent
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10
            property string statusText: "Notes are saved in your Vesper app data."

            Label {
                text: "Quick notes"
                color: "#e5edf5"
                font.pixelSize: 18
                font.weight: Font.Medium
            }
            TextArea {
                id: notesInput
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: vesper.loadNotes()
                placeholderText: "Write something..."
                color: "#e1eaf3"
                placeholderTextColor: "#72869b"
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                background: Rectangle {
                    radius: 8
                    color: "#111a24"
                    border.color: "#34495d"
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: parent.parent.statusText
                    color: "#8297ab"
                    font.pixelSize: 10
                }
                Button {
                    text: "Save notes"
                    onClicked: {
                        parent.parent.statusText = vesper.saveNotes(notesInput.text)
                            ? "Saved to Vesper."
                            : "Could not save notes."
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "#edf4fb"
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 7
                        color: parent.hovered ? "#3a536c" : "#2b4055"
                        border.color: "#4a6681"
                    }
                }
            }
        }
    }

    Component {
        id: settingsComponent
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14
            Label {
                text: "Appearance"
                color: "#e5edf5"
                font.pixelSize: 19
                font.weight: Font.Medium
            }
            Label {
                text: "Choose the accent used across the Vesper interface."
                color: "#91a2b5"
                font.pixelSize: 11
            }
            Repeater {
                model: [
                    { name: "Glacier", color: "#8eb5d8" },
                    { name: "Sage", color: "#91c2a5" },
                    { name: "Lavender", color: "#b2a4dc" }
                ]
                delegate: Button {
                    Layout.fillWidth: true
                    text: modelData.name
                    onClicked: root.accentColor = modelData.color
                    contentItem: RowLayout {
                        Label { text: "●"; color: modelData.color; font.pixelSize: 18 }
                        Label {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: "#dce6f0"
                            font.pixelSize: 12
                        }
                        Label {
                            text: root.accentColor === modelData.color ? "SELECTED" : ""
                            color: "#8ea2b7"
                            font.pixelSize: 9
                        }
                    }
                    background: Rectangle {
                        radius: 8
                        color: parent.hovered ? "#2b3b4c" : "#202d3b"
                        border.color: "#34495d"
                    }
                }
            }
            Item { Layout.fillHeight: true }
            Label {
                text: "More system settings will be added as Vesper grows."
                color: "#6f8499"
                font.pixelSize: 10
            }
        }
    }

    Component {
        id: aboutComponent
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 12
            Label {
                text: "◈  VESPER"
                color: "#e5edf5"
                font.pixelSize: 24
                font.weight: Font.Light
                font.letterSpacing: 3
            }
            Label {
                text: "Version 0.2.0 · Application preview"
                color: root.accentColor
                font.pixelSize: 11
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: "#34485c" }
            Label {
                Layout.fillWidth: true
                text: "Vesper is a self-contained desktop environment experience running as a native Linux application. Its built-in apps and data live inside Vesper; it does not replace your current desktop session."
                color: "#a7b7c8"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
            Item { Layout.fillHeight: true }
            Label {
                text: "YOUR SPACE. YOUR FLOW."
                color: "#6f8499"
                font.pixelSize: 9
                font.letterSpacing: 1.8
            }
        }
    }

    // Bottom dock
    Rectangle {
        id: dock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        width: dockRow.implicitWidth + 24
        height: 62
        radius: 15
        color: "#e51a2532"
        border.color: "#3b4e62"
        border.width: 1

        Row {
            id: dockRow
            anchors.centerIn: parent
            spacing: 6
            Repeater {
                model: root.appCatalog
                delegate: ToolButton {
                    width: 48
                    height: 46
                    text: modelData.glyph
                    font.pixelSize: 20
                    palette.buttonText: root.accentColor
                    ToolTip.visible: hovered
                    ToolTip.text: modelData.title
                    onClicked: root.openApp(modelData.id)
                    background: Rectangle {
                        radius: 10
                        color: parent.down ? "#43566b" : (parent.hovered ? "#34475b" : "transparent")
                    }
                }
            }
        }
    }

    // Application launcher
    Rectangle {
        id: launcher
        visible: root.launcherOpen
        z: 10000
        anchors.left: parent.left
        anchors.top: panel.bottom
        anchors.leftMargin: 16
        anchors.topMargin: 10
        width: 360
        height: 420
        radius: 14
        color: "#f01a2532"
        border.color: "#45596e"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12
            Label {
                text: "Applications"
                color: "#e5edf5"
                font.pixelSize: 19
                font.weight: Font.Medium
            }
            TextField {
                Layout.fillWidth: true
                placeholderText: "Find an app..."
                color: "#e5edf5"
                placeholderTextColor: "#7f92a6"
                onTextChanged: root.searchText = text.toLowerCase()
                background: Rectangle {
                    radius: 8
                    color: "#202d3b"
                    border.color: "#3a4e62"
                }
            }
            Repeater {
                model: root.appCatalog
                delegate: Rectangle {
                    Layout.fillWidth: true
                    height: 64
                    radius: 9
                    visible: modelData.title.toLowerCase().includes(root.searchText)
                    color: launcherMouse.containsMouse ? "#304459" : "#202d3b"
                    border.color: "#34495d"
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12
                        Label {
                            text: modelData.glyph
                            color: root.accentColor
                            font.pixelSize: 21
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Label {
                                text: modelData.title
                                color: "#e0e9f2"
                                font.pixelSize: 12
                            }
                            Label {
                                text: modelData.subtitle
                                color: "#8195aa"
                                font.pixelSize: 10
                            }
                        }
                        Label { text: "›"; color: "#8195aa"; font.pixelSize: 18 }
                    }
                    MouseArea {
                        id: launcherMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.openApp(modelData.id)
                    }
                }
            }
            Item { Layout.fillHeight: true }
            Label {
                text: "Built-in Vesper applications"
                color: "#71869b"
                font.pixelSize: 10
            }
        }
    }

    Label {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 16
        anchors.bottomMargin: 7
        text: "VESPER 0.2.0  ·  APP PREVIEW"
        color: "#64788d"
        font.pixelSize: 9
        font.letterSpacing: 1
    }
}
