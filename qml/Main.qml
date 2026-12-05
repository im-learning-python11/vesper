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
    property string accentColor: vesper.accentColor
    property string currentTime: Qt.formatDateTime(new Date(), "hh:mm")
    property string currentDate: Qt.formatDateTime(new Date(), "ddd, d MMM yyyy")
    property int windowStack: 1

    property var appCatalog: [
        { id: "files", title: "Files", glyph: "▤", subtitle: "Your Vesper folders" },
        { id: "notes", title: "Notes", glyph: "✎", subtitle: "A simple private notepad" },
        { id: "settings", title: "Settings", glyph: "⚙", subtitle: "Make Vesper yours" },
        { id: "about", title: "About Vesper", glyph: "◈", subtitle: "About this workspace" },
        { id: "system", title: "System", glyph: "⌘", subtitle: "Your Linux host and runtime" },
        { id: "arcade", title: "Arcade", glyph: "▣", subtitle: "Small games made for Vesper" }
    ]

    ListModel { id: windowsModel }

    function openApp(id) {
        for (var i = 0; i < windowsModel.count; ++i) {
            if (windowsModel.get(i).appId === id) {
                windowsModel.setProperty(i, "minimized", false)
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
            windowWidth: id === "notes" ? 610 : 540,
            windowHeight: id === "notes" ? 470 : 390,
            restoreX: 190 + offset,
            restoreY: 112 + offset,
            restoreWidth: id === "notes" ? 610 : 540,
            restoreHeight: id === "notes" ? 470 : 390,
            minimized: false,
            maximized: false,
            stackOrder: ++windowStack
        })
        launcherOpen = false
        searchText = ""
    }

    function minimizeWindow(itemIndex) {
        windowsModel.setProperty(itemIndex, "minimized", true)
    }

    function toggleMaximize(itemIndex) {
        var item = windowsModel.get(itemIndex)
        if (!item.maximized) {
            windowsModel.setProperty(itemIndex, "restoreX", item.windowX)
            windowsModel.setProperty(itemIndex, "restoreY", item.windowY)
            windowsModel.setProperty(itemIndex, "restoreWidth", item.windowWidth)
            windowsModel.setProperty(itemIndex, "restoreHeight", item.windowHeight)
            windowsModel.setProperty(itemIndex, "windowX", 0)
            windowsModel.setProperty(itemIndex, "windowY", panel.height)
            windowsModel.setProperty(itemIndex, "windowWidth", root.width)
            windowsModel.setProperty(itemIndex, "windowHeight", root.height - panel.height - 90)
            windowsModel.setProperty(itemIndex, "maximized", true)
        } else {
            windowsModel.setProperty(itemIndex, "windowX", item.restoreX)
            windowsModel.setProperty(itemIndex, "windowY", item.restoreY)
            windowsModel.setProperty(itemIndex, "windowWidth", item.restoreWidth)
            windowsModel.setProperty(itemIndex, "windowHeight", item.restoreHeight)
            windowsModel.setProperty(itemIndex, "maximized", false)
        }
        windowsModel.setProperty(itemIndex, "stackOrder", ++windowStack)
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
        visible: windowsModel.count === 0 && !root.launcherOpen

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
            width: windowWidth
            height: windowHeight
            visible: !minimized
            z: stackOrder
            radius: 13
            color: "#f018232f"
            border.color: "#43576b"
            border.width: 1
            clip: true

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
                        text: "—"
                        font.pixelSize: 16
                        palette.buttonText: "#aebdcb"
                        ToolTip.visible: hovered
                        ToolTip.text: "Minimize"
                        onClicked: root.minimizeWindow(index)
                        background: Rectangle {
                            radius: 7
                            color: parent.hovered ? "#34495d" : "transparent"
                        }
                    }
                    ToolButton {
                        text: maximized ? "❐" : "□"
                        font.pixelSize: 13
                        palette.buttonText: "#aebdcb"
                        ToolTip.visible: hovered
                        ToolTip.text: maximized ? "Restore" : "Maximize"
                        onClicked: root.toggleMaximize(index)
                        background: Rectangle {
                            radius: 7
                            color: parent.hovered ? "#34495d" : "transparent"
                        }
                    }
                    ToolButton {
                        text: "×"
                        font.pixelSize: 19
                        palette.buttonText: "#aebdcb"
                        ToolTip.visible: hovered
                        ToolTip.text: "Close"
                        onClicked: windowsModel.remove(index)
                        background: Rectangle {
                            radius: 7
                            color: parent.hovered ? "#75434a" : "transparent"
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.rightMargin: 132
                    property point pressOffset
                    onPressed: {
                        pressOffset = Qt.point(mouse.x, mouse.y)
                        windowsModel.setProperty(index, "stackOrder", ++root.windowStack)
                    }
                    onPositionChanged: {
                        if (pressed) {
                            if (maximized) {
                                root.toggleMaximize(index)
                                pressOffset = Qt.point(mouse.x, mouse.y)
                            }
                            var nextX = Math.max(0, Math.min(root.width - 120, frame.x + mouse.x - pressOffset.x))
                            var nextY = Math.max(panel.height, Math.min(root.height - 100, frame.y + mouse.y - pressOffset.y))
                            windowsModel.setProperty(index, "windowX", nextX)
                            windowsModel.setProperty(index, "windowY", nextY)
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
                               : appId === "arcade" ? arcadeComponent
                               : appId === "system" ? systemComponent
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
                            var nextWidth = Math.max(380, startWidth + mouse.x)
                            var nextHeight = Math.max(280, startHeight + mouse.y)
                            windowsModel.setProperty(index, "windowWidth", nextWidth)
                            windowsModel.setProperty(index, "windowHeight", nextHeight)
                            windowsModel.setProperty(index, "restoreWidth", nextWidth)
                            windowsModel.setProperty(index, "restoreHeight", nextHeight)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: filesComponent
        ColumnLayout {
            id: filesView
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10
            property string currentPath: vesper.dataDirectory
            property string selectedPath: ""
            property string selectedName: ""
            property string message: "Your files stay inside Vesper's private data folder."
            property int refreshToken: 0
            property bool confirmDelete: false
            property var entries: {
                refreshToken
                return vesper.listDirectory(currentPath)
            }

            Label {
                text: "Files"
                color: "#e5edf5"
                font.pixelSize: 19
                font.weight: Font.Medium
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Button {
                    text: "‹ Up"
                    enabled: filesView.currentPath !== vesper.dataDirectory
                    onClicked: {
                        filesView.currentPath = vesper.parentDirectory(filesView.currentPath)
                        filesView.selectedPath = ""
                        filesView.selectedName = ""
                        filesView.refreshToken++
                    }
                }
                Label {
                    Layout.fillWidth: true
                    text: filesView.currentPath
                    color: "#91a6bb"
                    font.pixelSize: 10
                    elide: Text.ElideMiddle
                }
            }
            RowLayout {
                Layout.fillWidth: true
                TextField {
                    id: fileNameField
                    Layout.fillWidth: true
                    placeholderText: "Folder name / new name"
                    color: "#e5edf5"
                    placeholderTextColor: "#7f92a6"
                    background: Rectangle {
                        radius: 7
                        color: "#111a24"
                        border.color: "#34495d"
                    }
                }
                Button {
                    text: "New folder"
                    enabled: fileNameField.text.trim().length > 0
                    onClicked: {
                        if (vesper.createFolder(filesView.currentPath, fileNameField.text)) {
                            filesView.message = "Folder created."
                            fileNameField.clear()
                            filesView.refreshToken++
                        } else {
                            filesView.message = "Couldn't create folder. Check the name or permissions."
                        }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Button {
                    text: "Rename"
                    enabled: filesView.selectedPath.length > 0 && fileNameField.text.trim().length > 0
                    onClicked: {
                        if (vesper.renamePath(filesView.selectedPath, fileNameField.text)) {
                            filesView.message = "Renamed successfully."
                            filesView.selectedPath = ""
                            filesView.selectedName = ""
                            fileNameField.clear()
                            filesView.refreshToken++
                        } else {
                            filesView.message = "Rename failed. The name may already exist."
                        }
                    }
                }
                Button {
                    text: filesView.confirmDelete ? "Cancel" : "Delete"
                    enabled: filesView.selectedPath.length > 0
                    onClicked: filesView.confirmDelete = !filesView.confirmDelete
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: filesView.selectedName.length ? filesView.selectedName : "Nothing selected"
                    color: "#8297ab"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 9
                color: "#111a24"
                border.color: "#2e4053"
                clip: true
                ListView {
                    id: fileList
                    anchors.fill: parent
                    anchors.margins: 5
                    model: filesView.entries
                    spacing: 3
                    clip: true
                    delegate: Rectangle {
                        width: fileList.width
                        height: 48
                        radius: 7
                        color: filesView.selectedPath === modelData.path ? "#344b61" : (fileMouse.containsMouse ? "#26384a" : "transparent")
                        border.color: filesView.selectedPath === modelData.path ? "#59758f" : "transparent"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10
                            Label {
                                text: modelData.isDir ? "▰" : "▤"
                                color: root.accentColor
                                font.pixelSize: 17
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Label {
                                    text: modelData.name
                                    color: "#e0e9f2"
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Label {
                                    text: modelData.isDir ? "Folder" : (modelData.size + " bytes")
                                    color: "#788da2"
                                    font.pixelSize: 9
                                }
                            }
                            Label {
                                text: modelData.modified
                                color: "#71869b"
                                font.pixelSize: 9
                            }
                        }
                        MouseArea {
                            id: fileMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                filesView.selectedPath = modelData.path
                                filesView.selectedName = modelData.name
                                fileNameField.text = modelData.name
                            }
                            onDoubleClicked: {
                                if (modelData.isDir) {
                                    filesView.currentPath = modelData.path
                                    filesView.selectedPath = ""
                                    filesView.selectedName = ""
                                    fileNameField.clear()
                                    filesView.refreshToken++
                                }
                            }
                        }
                    }
                    Label {
                        anchors.centerIn: parent
                        visible: fileList.count === 0
                        text: "This folder is empty"
                        color: "#71869b"
                        font.pixelSize: 11
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: filesView.message
                    color: "#8297ab"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Button {
                    visible: filesView.confirmDelete
                    text: "Confirm delete"
                    enabled: filesView.selectedPath.length > 0
                    onClicked: {
                        if (vesper.removePath(filesView.selectedPath)) {
                            filesView.message = "Item deleted."
                            filesView.selectedPath = ""
                            filesView.selectedName = ""
                            filesView.confirmDelete = false
                            filesView.refreshToken++
                        } else {
                            filesView.message = "Delete failed. Folders must be empty."
                            filesView.confirmDelete = false
                        }
                    }
                }
            }
        }
    }

    Component {
        id: notesComponent
        ColumnLayout {
            id: notesView
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10
            property string statusText: "Autosave is on · notes stay on this device."
            property bool hasUnsavedChanges: false

            Timer {
                id: notesSaveTimer
                interval: 700
                repeat: false
                onTriggered: {
                    const saved = vesper.saveNotes(notesInput.text)
                    notesView.hasUnsavedChanges = !saved
                    notesView.statusText = saved ? "All changes saved." : "Couldn't save · check Vesper's data folder permissions."
                }
            }

            Component.onDestruction: {
                if (hasUnsavedChanges)
                    vesper.saveNotes(notesInput.text)
            }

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
                onTextChanged: {
                    notesView.hasUnsavedChanges = true
                    notesView.statusText = "Unsaved changes · saving shortly…"
                    notesSaveTimer.restart()
                }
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
                        notesSaveTimer.stop()
                        const saved = vesper.saveNotes(notesInput.text)
                        notesView.hasUnsavedChanges = !saved
                        notesView.statusText = saved ? "All changes saved." : "Couldn't save notes."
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
                text: "Your choice is saved automatically and restored next time Vesper opens."
                color: "#91a2b5"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
            Repeater {
                model: [
                    { name: "Glacier", color: "#8eb5d8" },
                    { name: "Sage", color: "#91c2a5" },
                    { name: "Lavender", color: "#b2a4dc" }
                ]
                delegate: Button {
                    Layout.fillWidth: true
                    onClicked: vesper.setAccentColor(modelData.color)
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
                        border.color: root.accentColor === modelData.color ? modelData.color : "#34495d"
                    }
                }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: "#34485c" }
            Label {
                text: "Vesper data"
                color: "#e5edf5"
                font.pixelSize: 13
                font.weight: Font.Medium
            }
            Label {
                Layout.fillWidth: true
                text: "Files and notes are stored separately from your host desktop files."
                color: "#91a2b5"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }
            Label {
                Layout.fillWidth: true
                text: vesper.dataDirectory
                color: "#71869b"
                font.pixelSize: 10
                wrapMode: Text.WrapAnywhere
            }
            Item { Layout.fillHeight: true }
            Label {
                text: "Theme preference is stored in Vesper's config directory."
                color: "#6f8499"
                font.pixelSize: 10
            }
        }
    }


    Component {
        id: arcadeComponent
        Item {
            id: arcadeView
            anchors.fill: parent
            property int selectedGame: 0
            Rectangle { anchors.fill: parent; color: "#101a24" }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "VESPER ARCADE"; color: "#e5edf5"; font.pixelSize: 17; font.weight: Font.DemiBold; font.letterSpacing: 1 }
                    Item { Layout.fillWidth: true }
                    Label { text: "THREE WORLDS · ONE APP"; color: "#8297ab"; font.pixelSize: 9 }
                }
                RowLayout {
                    Layout.fillWidth: true; spacing: 6
                    Repeater {
                        model: ["Rune Grove", "Vesper Siege", "Vesper Wilds"]
                        delegate: Button {
                            Layout.fillWidth: true; text: modelData
                            onClicked: arcadeView.selectedGame = index
                            background: Rectangle { radius: 7; color: arcadeView.selectedGame === index ? "#344b61" : "#1b2936"; border.color: arcadeView.selectedGame === index ? root.accentColor : "#34495d" }
                            contentItem: Text { text: parent.text; color: "#e5edf5"; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        }
                    }
                }
                Item {
                    id: runeGame
                    Layout.fillWidth: true; Layout.fillHeight: true; visible: arcadeView.selectedGame === 0
                    property int wood: 0; property int ore: 0; property int fish: 0; property int xp: 0
                    property string status: "Pick a resource to start."
                    Rectangle { anchors.fill: parent; radius: 9; color: "#142330"; border.color: "#34495d" }
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 16; spacing: 10
                        Label { text: "RUNE GROVE"; color: "#e5edf5"; font.pixelSize: 21; font.letterSpacing: 2 }
                        Label { text: "Gather resources, earn XP and build your stockpile."; color: "#91a6bb"; font.pixelSize: 10 }
                        Label { text: "Level " + (Math.floor(runeGame.xp / 25) + 1) + "   ·   " + runeGame.xp + " XP"; color: root.accentColor; font.pixelSize: 12 }
                        GridLayout {
                            Layout.fillWidth: true; columns: 3; columnSpacing: 8
                            Repeater {
                                model: ["Wood", "Ore", "Fish"]
                                delegate: Button {
                                    Layout.fillWidth: true; Layout.preferredHeight: 80; text: modelData + "\nGather"
                                    onClicked: { if (index === 0) runeGame.wood++; else if (index === 1) runeGame.ore++; else runeGame.fish++; runeGame.xp += 5; runeGame.status = "Collected " + modelData + ". +5 XP"; }
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true; radius: 8; color: "#101b26"; border.color: "#2e4356"
                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 12
                                Label { text: "YOUR PACK"; color: "#8297ab"; font.pixelSize: 9; font.letterSpacing: 1 }
                                Label { text: "Wood: " + runeGame.wood + "   Ore: " + runeGame.ore + "   Fish: " + runeGame.fish; color: "#e0e9f2"; font.pixelSize: 12 }
                                Label { text: runeGame.status; color: root.accentColor; font.pixelSize: 10 }
                            }
                        }
                    }
                }
                Item {
                    id: siegeGame
                    Layout.fillWidth: true; Layout.fillHeight: true; visible: arcadeView.selectedGame === 1
                    property string side: "Attackers"; property int round: 1; property int attackerScore: 0; property int defenderScore: 0; property int energy: 3
                    property string objective: "Neutral"; property string log: "Choose a role, then secure or protect the data objective."
                    Rectangle { anchors.fill: parent; radius: 9; color: "#142330"; border.color: "#34495d" }
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 14; spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            ColumnLayout {
                                Label { text: "VESPER SIEGE"; color: "#e5edf5"; font.pixelSize: 20; font.letterSpacing: 1.5 }
                                Label { text: "Round-based tactical objective game"; color: "#91a6bb"; font.pixelSize: 10 }
                            }
                            Item { Layout.fillWidth: true }
                            ColumnLayout {
                                Label { text: "ROUND " + siegeGame.round + " / 5"; color: root.accentColor; font.pixelSize: 11 }
                                Label { text: siegeGame.attackerScore + " — " + siegeGame.defenderScore; color: "#e5edf5"; font.pixelSize: 16 }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Button { Layout.fillWidth: true; text: "Attackers"; onClicked: { siegeGame.side = "Attackers"; siegeGame.log = "Attacking role selected. Secure the data node."; } }
                            Button { Layout.fillWidth: true; text: "Defenders"; onClicked: { siegeGame.side = "Defenders"; siegeGame.log = "Defending role selected. Protect the data node."; } }
                        }
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true; radius: 8; color: "#101b26"; border.color: "#2e4356"
                            ColumnLayout {
                                anchors.centerIn: parent; spacing: 8
                                Label { Layout.alignment: Qt.AlignHCenter; text: "◇  DATA CORE  ◇"; color: root.accentColor; font.pixelSize: 21; font.weight: Font.DemiBold; font.letterSpacing: 2 }
                                Label { Layout.alignment: Qt.AlignHCenter; text: "Objective: " + siegeGame.objective; color: "#e0e9f2"; font.pixelSize: 12 }
                                Label { Layout.alignment: Qt.AlignHCenter; text: siegeGame.side + "  ·  Ability energy: " + siegeGame.energy; color: "#91a6bb"; font.pixelSize: 10 }
                                RowLayout {
                                    Layout.alignment: Qt.AlignHCenter
                                    Button { text: "Scan"; enabled: siegeGame.energy > 0; onClicked: { siegeGame.energy--; siegeGame.log = "Scan pulse reveals the data node."; } }
                                    Button { text: "Deploy shield"; enabled: siegeGame.energy > 0 && siegeGame.side === "Defenders"; onClicked: { siegeGame.energy--; siegeGame.objective = "Shielded"; siegeGame.log = "The data core is protected this round."; } }
                                    Button { text: "Secure core"; enabled: siegeGame.side === "Attackers" && siegeGame.objective !== "Secured"; onClicked: { siegeGame.objective = "Secured"; siegeGame.log = "Objective captured. Attackers win the round."; } }
                                }
                                Button {
                                    text: "Resolve round"
                                    onClicked: {
                                        if (siegeGame.objective === "Secured" && siegeGame.side === "Attackers") siegeGame.attackerScore++
                                        else siegeGame.defenderScore++
                                        if (siegeGame.round < 5) { siegeGame.round++; siegeGame.energy = 3; siegeGame.objective = "Neutral"; siegeGame.log = "New round. Choose a role and play the objective."; }
                                        else siegeGame.log = siegeGame.attackerScore === siegeGame.defenderScore ? "Match tied. Restart to play again." : (siegeGame.attackerScore > siegeGame.defenderScore ? "Attackers win the match!" : "Defenders win the match!")
                                    }
                                }
                            }
                        }
                        Label { Layout.fillWidth: true; text: siegeGame.log; color: root.accentColor; font.pixelSize: 10; wrapMode: Text.WordWrap }
                        RowLayout {
                            Layout.fillWidth: true
                            Item { Layout.fillWidth: true }
                            Button { text: "Restart match"; onClicked: { siegeGame.round = 1; siegeGame.attackerScore = 0; siegeGame.defenderScore = 0; siegeGame.energy = 3; siegeGame.objective = "Neutral"; siegeGame.log = "Fresh match. Choose your side."; } }
                        }
                    }
                }
                Item {
                    id: wildsGame
                    Layout.fillWidth: true; Layout.fillHeight: true; visible: arcadeView.selectedGame === 2
                    property int wood: 0; property int ore: 0; property int hide: 0; property int coins: 0; property int crafted: 0
                    property string status: "Explore the wilds and gather materials."
                    Rectangle { anchors.fill: parent; radius: 9; color: "#142330"; border.color: "#34495d" }
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 14; spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            ColumnLayout {
                                Label { text: "VESPER WILDS"; color: "#e5edf5"; font.pixelSize: 20; font.letterSpacing: 1.5 }
                                Label { text: "Fantasy sandbox: gather, craft and trade."; color: "#91a6bb"; font.pixelSize: 10 }
                            }
                            Item { Layout.fillWidth: true }
                            Label { text: "◈ " + wildsGame.coins + " coins"; color: root.accentColor; font.pixelSize: 12 }
                        }
                        GridLayout {
                            Layout.fillWidth: true; columns: 3; columnSpacing: 7
                            Repeater {
                                model: ["Gather wood", "Mine ore", "Collect hide"]
                                delegate: Button {
                                    Layout.fillWidth: true; text: modelData
                                    onClicked: { if (index === 0) wildsGame.wood += 2; else if (index === 1) wildsGame.ore += 2; else wildsGame.hide += 2; wildsGame.status = modelData + ": +2 materials"; }
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true; Layout.preferredHeight: 70; radius: 8; color: "#101b26"; border.color: "#2e4356"
                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 10
                                Label { text: "INVENTORY"; color: "#8297ab"; font.pixelSize: 9; font.letterSpacing: 1 }
                                Label { text: "Wood " + wildsGame.wood + "  ·  Ore " + wildsGame.ore + "  ·  Hide " + wildsGame.hide + "  ·  Gear " + wildsGame.crafted; color: "#e0e9f2"; font.pixelSize: 11 }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Button { Layout.fillWidth: true; text: "Craft gear (2 wood + 2 ore)"; enabled: wildsGame.wood >= 2 && wildsGame.ore >= 2; onClicked: { wildsGame.wood -= 2; wildsGame.ore -= 2; wildsGame.crafted++; wildsGame.status = "Crafted traveller gear."; } }
                            Button { Layout.fillWidth: true; text: "Sell 2 hide (+8 coins)"; enabled: wildsGame.hide >= 2; onClicked: { wildsGame.hide -= 2; wildsGame.coins += 8; wildsGame.status = "Sold materials at the market."; } }
                        }
                        Rectangle {
                            Layout.fillWidth: true; Layout.fillHeight: true; radius: 8; color: "#101b26"; border.color: "#2e4356"
                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 12
                                Label { text: "THE FRONTIER"; color: root.accentColor; font.pixelSize: 12; font.weight: Font.DemiBold }
                                Label { Layout.fillWidth: true; text: "Your camp is growing. Gather materials, craft gear and build your coin pouch. Progress currently lasts for this session."; color: "#c0cedb"; font.pixelSize: 11; wrapMode: Text.WordWrap }
                                Label { text: wildsGame.status; color: root.accentColor; font.pixelSize: 10 }
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: systemComponent
        Flickable {
            anchors.fill: parent
            contentHeight: systemColumn.implicitHeight + 32
            clip: true
            ColumnLayout {
                id: systemColumn
                width: parent.width - 32
                x: 16
                y: 16
                spacing: 12
                Label { text: "Linux host"; color: "#e5edf5"; font.pixelSize: 20; font.weight: Font.Medium }
                Label { text: "Vesper runs as a normal application on top of your existing Linux installation."; color: "#91a2b5"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Repeater {
                    model: [
                        { label: "Distribution", value: vesper.hostProduct },
                        { label: "Kernel", value: vesper.hostKernel },
                        { label: "Architecture", value: vesper.hostArchitecture },
                        { label: "Host name", value: vesper.hostName },
                        { label: "Vesper data", value: vesper.dataDirectory }
                    ]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 58
                        radius: 8
                        color: "#172330"
                        border.color: "#304457"
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 3
                            Label { text: modelData.label.toUpperCase(); color: "#71879c"; font.pixelSize: 9; font.letterSpacing: 1 }
                            Label { text: modelData.value; color: "#e0e9f2"; font.pixelSize: 11; elide: Text.ElideMiddle; Layout.fillWidth: true }
                        }
                    }
                }
                Label { text: "Host-managed"; color: root.accentColor; font.pixelSize: 11; font.weight: Font.DemiBold }
                Label { text: "Your Linux desktop, drivers, networking, packages and system services remain managed by your host OS. Vesper does not replace or interfere with them."; color: "#91a2b5"; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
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
                text: "Version 0.6.1 · Application preview"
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
            Rectangle {
                visible: windowsModel.count > 0
                width: windowsModel.count > 0 ? 1 : 0
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                color: "#465a6e"
            }
            Repeater {
                model: windowsModel
                delegate: ToolButton {
                    width: Math.max(76, Math.min(112, implicitWidth + 18))
                    height: 42
                    text: appTitle
                    font.pixelSize: 10
                    palette.buttonText: root.accentColor
                    ToolTip.visible: hovered
                    ToolTip.text: minimized ? appTitle + " (minimized)" : appTitle
                    onClicked: {
                        windowsModel.setProperty(index, "minimized", false)
                        windowsModel.setProperty(index, "stackOrder", ++root.windowStack)
                    }
                    background: Rectangle {
                        radius: 9
                        color: parent.down ? "#43566b" : (parent.hovered ? "#34475b" : (minimized ? "transparent" : "#26384a"))
                        border.color: minimized ? "transparent" : "#435b72"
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
        text: "VESPER 0.7.0  ·  LINUX WORKSPACE"
        color: "#64788d"
        font.pixelSize: 9
        font.letterSpacing: 1
    }
}
