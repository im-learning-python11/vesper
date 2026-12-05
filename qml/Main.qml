import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick3D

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
        { id: "rune-grove", title: "Rune Grove", glyph: "♧", subtitle: "A 3D gathering world" },
        { id: "siege", title: "Vesper Siege", glyph: "⬡", subtitle: "A 3D tactical arena" },
        { id: "wilds", title: "Vesper Wilds", glyph: "◇", subtitle: "A 3D fantasy world" }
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
            windowWidth: ["rune-grove", "siege", "wilds"].includes(id) ? 900 : (id === "notes" ? 610 : 540),
            windowHeight: ["rune-grove", "siege", "wilds"].includes(id) ? 650 : (id === "notes" ? 470 : 390),
            restoreX: 190 + offset,
            restoreY: 112 + offset,
            restoreWidth: ["rune-grove", "siege", "wilds"].includes(id) ? 900 : (id === "notes" ? 610 : 540),
            restoreHeight: ["rune-grove", "siege", "wilds"].includes(id) ? 650 : (id === "notes" ? 470 : 390),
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
                               : ["rune-grove", "siege", "wilds"].includes(appId) ? gameComponent
                               : appId === "system" ? systemComponent
                               : aboutComponent
                onLoaded: {
                    if (item && ["rune-grove", "siege", "wilds"].includes(appId))
                        item.gameId = appId
                }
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
        id: gameComponent
        Item {
            id: gameRoot
            anchors.fill: parent
            property string gameId: ""
            property int wood: 0
            property int crystals: 0
            property int score: 0
            property string statusText: "Welcome. Explore the world."
            Rectangle { anchors.fill: parent; color: "#0d1721" }

            View3D {
                id: gameWorld
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: gameHud.top
                environment: SceneEnvironment {
                    backgroundMode: SceneEnvironment.Color
                    clearColor: gameRoot.gameId === "siege" ? "#101820" : (gameRoot.gameId === "wilds" ? "#18202a" : "#14251f")
                }
                camera: PerspectiveCamera {
                    position: Qt.vector3d(0, 430, 920)
                    eulerRotation.x: -24
                    clipFar: 5000
                }
                DirectionalLight {
                    eulerRotation: Qt.vector3d(-42, -28, 0)
                    brightness: 1.35
                }
                PointLight {
                    position: Qt.vector3d(0, 260, 0)
                    color: gameRoot.gameId === "siege" ? "#83b8e8" : (gameRoot.gameId === "wilds" ? "#bd9bdf" : "#9bd7a8")
                    brightness: 35
                    quadraticFade: 0.0008
                }

                Node {
                    id: worldRotation
                    NumberAnimation on eulerRotation.y {
                        from: -3
                        to: 3
                        duration: 12000
                        loops: Animation.Infinite
                        easing.type: Easing.InOutSine
                    }

                    // Rune Grove: a green gathering valley.
                    Model {
                        visible: gameRoot.gameId === "rune-grove"
                        source: "#Cube"; position: Qt.vector3d(0, -55, 0); scale: Qt.vector3d(18, 0.5, 15)
                        materials: PrincipledMaterial { baseColor: "#315d45"; roughness: 1 }
                    }
                    Model {
                        visible: gameRoot.gameId === "rune-grove"
                        source: "#Cylinder"; position: Qt.vector3d(-240, 30, -80); scale: Qt.vector3d(0.65, 2.2, 0.65)
                        materials: PrincipledMaterial { baseColor: "#79543b" }
                    }
                    Model {
                        visible: gameRoot.gameId === "rune-grove"
                        source: "#Cone"; position: Qt.vector3d(-240, 165, -80); scale: Qt.vector3d(2.4, 2.8, 2.4)
                        materials: PrincipledMaterial { baseColor: "#4e9866"; roughness: 0.9 }
                    }
                    Model {
                        visible: gameRoot.gameId === "rune-grove"
                        source: "#Cylinder"; position: Qt.vector3d(220, 25, -150); scale: Qt.vector3d(0.7, 2.0, 0.7)
                        materials: PrincipledMaterial { baseColor: "#76543b" }
                    }
                    Model {
                        visible: gameRoot.gameId === "rune-grove"
                        source: "#Cone"; position: Qt.vector3d(220, 150, -150); scale: Qt.vector3d(2.2, 2.6, 2.2)
                        materials: PrincipledMaterial { baseColor: "#397f58" }
                    }
                    Model {
                        visible: gameRoot.gameId === "rune-grove"
                        source: "#Sphere"; position: Qt.vector3d(30, 10, -210); scale: Qt.vector3d(1.1, 0.7, 1.0)
                        materials: PrincipledMaterial { baseColor: "#76a9b7"; metalness: 0.35 }
                    }

                    // Vesper Siege: a clean, abstract objective arena.
                    Model {
                        visible: gameRoot.gameId === "siege"
                        source: "#Cube"; position: Qt.vector3d(0, -55, 0); scale: Qt.vector3d(18, 0.5, 15)
                        materials: PrincipledMaterial { baseColor: "#394653"; roughness: 0.9 }
                    }
                    Model {
                        visible: gameRoot.gameId === "siege"
                        source: "#Cube"; position: Qt.vector3d(-260, 30, -150); scale: Qt.vector3d(2.4, 2.2, 2.4)
                        materials: PrincipledMaterial { baseColor: "#627b91"; metalness: 0.3 }
                    }
                    Model {
                        visible: gameRoot.gameId === "siege"
                        source: "#Cube"; position: Qt.vector3d(260, 30, -150); scale: Qt.vector3d(2.4, 2.2, 2.4)
                        materials: PrincipledMaterial { baseColor: "#627b91"; metalness: 0.3 }
                    }
                    Model {
                        visible: gameRoot.gameId === "siege"
                        source: "#Cube"; position: Qt.vector3d(0, 35, -260); scale: Qt.vector3d(8, 1.8, 1.2)
                        materials: PrincipledMaterial { baseColor: "#536b80" }
                    }
                    Model {
                        visible: gameRoot.gameId === "siege"
                        source: "#Cylinder"; position: Qt.vector3d(0, 22, -20); scale: Qt.vector3d(1.5, 0.25, 1.5)
                        materials: PrincipledMaterial { baseColor: "#6fb9e7"; emissiveFactor: Qt.vector3d(0.25, 0.55, 0.8) }
                    }

                    // Vesper Wilds: a rocky fantasy plateau with crystal formations.
                    Model {
                        visible: gameRoot.gameId === "wilds"
                        source: "#Cube"; position: Qt.vector3d(0, -55, 0); scale: Qt.vector3d(18, 0.5, 15)
                        materials: PrincipledMaterial { baseColor: "#514a43"; roughness: 1 }
                    }
                    Model {
                        visible: gameRoot.gameId === "wilds"
                        source: "#Cone"; position: Qt.vector3d(-240, 95, -130); scale: Qt.vector3d(3.5, 2.4, 3.5)
                        materials: PrincipledMaterial { baseColor: "#77736f"; roughness: 1 }
                    }
                    Model {
                        visible: gameRoot.gameId === "wilds"
                        source: "#Cone"; position: Qt.vector3d(230, 115, -180); scale: Qt.vector3d(3.8, 2.8, 3.8)
                        materials: PrincipledMaterial { baseColor: "#696c78"; roughness: 1 }
                    }
                    Model {
                        visible: gameRoot.gameId === "wilds"
                        source: "#Cone"; position: Qt.vector3d(10, 90, -230); scale: Qt.vector3d(1.1, 2.5, 1.1)
                        materials: PrincipledMaterial { baseColor: "#9b83d5"; metalness: 0.35; emissiveFactor: Qt.vector3d(0.12, 0.06, 0.2) }
                    }
                    Model {
                        visible: gameRoot.gameId === "wilds"
                        source: "#Cone"; position: Qt.vector3d(70, 65, -200); scale: Qt.vector3d(0.7, 1.8, 0.7)
                        materials: PrincipledMaterial { baseColor: "#77b5d6"; metalness: 0.4 }
                    }
                }
            }

            Rectangle {
                id: gameHud
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 142
                color: "#f0121d28"
                border.color: "#34495d"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 7
                    RowLayout {
                        Layout.fillWidth: true
                        Label {
                            text: gameRoot.gameId === "rune-grove" ? "RUNE GROVE" : (gameRoot.gameId === "siege" ? "VESPER SIEGE" : "VESPER WILDS")
                            color: "#e5edf5"; font.pixelSize: 16; font.weight: Font.DemiBold; font.letterSpacing: 1.2
                        }
                        Item { Layout.fillWidth: true }
                        Label { text: "3D WORLD  ·  " + gameRoot.score + " XP"; color: root.accentColor; font.pixelSize: 10 }
                    }
                    Label { Layout.fillWidth: true; text: gameRoot.statusText; color: "#9aafc2"; font.pixelSize: 10; elide: Text.ElideRight }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Button {
                            Layout.fillWidth: true
                            text: gameRoot.gameId === "rune-grove" ? "Gather wood" : (gameRoot.gameId === "siege" ? "Secure relay" : "Harvest")
                            onClicked: {
                                if (gameRoot.gameId === "rune-grove") {
                                    gameRoot.wood++
                                    gameRoot.score += 10
                                    gameRoot.statusText = "You gathered timber from the grove."
                                } else if (gameRoot.gameId === "siege") {
                                    gameRoot.score += 15
                                    gameRoot.statusText = "Relay secured. Your team gains control."
                                } else {
                                    gameRoot.wood++
                                    gameRoot.score += 10
                                    gameRoot.statusText = "You harvested materials from the plateau."
                                }
                            }
                        }
                        Button {
                            Layout.fillWidth: true
                            text: gameRoot.gameId === "rune-grove" ? "Find crystal" : (gameRoot.gameId === "siege" ? "Scan arena" : "Mine crystal")
                            onClicked: {
                                gameRoot.crystals++
                                gameRoot.score += 8
                                gameRoot.statusText = gameRoot.gameId === "siege" ? "Arena scan complete. Objective data updated." : "A crystal has been added to your pack."
                            }
                        }
                        Button {
                            Layout.fillWidth: true
                            text: gameRoot.gameId === "wilds" ? "Craft gear" : (gameRoot.gameId === "siege" ? "Deploy cover" : "Explore")
                            enabled: gameRoot.gameId !== "wilds" || (gameRoot.wood > 0 && gameRoot.crystals > 0)
                            onClicked: {
                                if (gameRoot.gameId === "wilds") {
                                    gameRoot.wood--
                                    gameRoot.crystals--
                                    gameRoot.statusText = "You crafted a piece of field gear."
                                } else if (gameRoot.gameId === "siege") {
                                    gameRoot.statusText = "Cover deployed. Your objective is protected."
                                } else {
                                    gameRoot.statusText = "You discovered a quiet path through the grove."
                                }
                                gameRoot.score += 5
                            }
                        }
                        Label {
                            text: "Wood " + gameRoot.wood + "  ·  Crystal " + gameRoot.crystals
                            color: "#d4e0eb"; font.pixelSize: 10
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
                text: "Version 0.7.0 · Linux workspace"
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
