import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    Plasmoid.icon: "input-gaming"
    preferredRepresentation: fullRepresentation

    property var rawGames: []
    property var gamesModel: []

    readonly property string scanCommand: "sh -c \"python3 $HOME/.local/share/plasma/plasmoids/com.atopion.gamedrawer/contents/scripts/scan.py\""

    // --- Launching games (fire-and-forget) ---
    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
    }

    function runCommand(cmd) {
        var detachedCmd = 'nohup ' + cmd + ' > /dev/null 2>&1 &'
        executable.connectSource('sh -c "' + detachedCmd + '"')
    }

    // --- Scanning Steam library (wait for result) ---
    Plasma5Support.DataSource {
        id: scanner
        engine: "executable"
        connectedSources: []

        onNewData: function(sourceName, data) {
            parseGamesData(data.stdout)
            disconnectSource(sourceName)
        }
    }

    function scanGames() {
        scanner.connectSource(scanCommand)
    }

    function matchesExcludePattern(name, patterns) {
        for (var i = 0; i < patterns.length; i++) {
            if (patterns[i].length === 0) continue
            if (name.toLowerCase().indexOf(patterns[i].toLowerCase()) !== -1) {
                return true
            }
        }
        return false
    }
    
    function applyFilters() {
        var patterns = Plasmoid.configuration.excludePatterns || []
        var filtered = []
    
        for (var i = 0; i < root.rawGames.length; i++) {
            var g = root.rawGames[i]
            if (!g.image) continue
            if (matchesExcludePattern(g.name, patterns)) continue
            filtered.push(g)
        }
    
        root.gamesModel = filtered
    }

    function parseGamesData(stdout) {
        try {
            root.rawGames = JSON.parse(stdout)
        } catch (e) {
            console.log("Failed to parse steam scan output:", e)
            return
        }
        applyFilters()
    }
    
    Connections {
        target: Plasmoid.configuration
        function onExcludePatternsChanged() {
            applyFilters()
        }
    }

    Component.onCompleted: {
        scanGames()
    }


    fullRepresentation: PlasmaComponents3.Button {
        icon.name: "input-gaming"
        Layout.minimumWidth: 64
        Layout.minimumHeight: 32
        Layout.preferredWidth: 64
        Layout.preferredHeight: 32

        onClicked: {
            if (drawerLoader.active && drawerLoader.item.visible) {
                drawerLoader.item.visible = false
            } else {
                drawerLoader.active = true
                drawerLoader.item.width = Screen.width
                drawerLoader.item.height = Screen.height * 0.2
                drawerLoader.item.x = Screen.virtualX
                drawerLoader.item.y = Screen.virtualY + Screen.height - drawerLoader.item.height
                drawerLoader.item.visible = true
            }
        }
    }

    Loader {
        id: drawerLoader
        active: false

        sourceComponent: PlasmaCore.Dialog {
            id: dialog

            backgroundHints: PlasmaCore.Dialog.NoBackground
            flags: Qt.WindowStaysOnTopHint
            hideOnWindowDeactivate: true

            mainItem: Rectangle {
                id: background
                width: dialog.width
                height: dialog.height
                color: "#1a1a1a"
                opacity: 0.85

                // The close "handle" — a circle with a chevron, centered at the top
                Rectangle {
                    id: closeButton
                    width: 50
                    height: 25
                    radius: height / 2
                    color: "transparent"
                    border.color: "white"
                    border.width: 2

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 8

                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -11
                        text: "\u2304"  // down-chevron character
                        color: "white"
                        font.pixelSize: 50
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: drawerLoader.item.visible = false
                    }
                }

                Rectangle {
                    id: reloadButton
                    width: 25
                    height: 25
                    radius: width / 2
                    color: "transparent"
                    border.color: "white"
                    border.width: 2
                
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: 8
                    anchors.rightMargin: 20
                
                    Text {
                        id: reloadIcon
                        anchors.centerIn: parent
                        text: "\u21ba"
                        color: "white"
                        font.pixelSize: 20
                    }
                
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            spinAnimation.start()
                            root.scanGames()
                        }
                    }
                
                    RotationAnimation {
                        id: spinAnimation
                        target: reloadIcon
                        from: 0
                        to: -360
                        duration: 500
                        easing.type: Easing.InOutQuad
                    }
                }

                // Row of games
                Flickable {
                    id: flickable
                    anchors.top: closeButton.bottom
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: 8

                    contentWidth: gameRow.width
                    contentHeight: height
                    flickableDirection: Flickable.HorizontalFlick
                    clip: true


                    Row {
                        id: gameRow
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 20
                        x: 20
                        spacing: 16

                        Repeater {
                            model: root.gamesModel

                            delegate: Item {
                                id: gameTile
                                property var game: modelData

                                height: background.height * 0.8
                                width: height * 2.1395

                                Rectangle {
                                    id: mask
                                    anchors.fill: parent
                                    radius: 10
                                    visible: false
                                }
                                
                                Image {
                                    id: image
                                    anchors.fill: parent
                                    source: game.image
                                    fillMode: Image.PreserveAspectCrop

                                    layer.enabled: true
                                    layer.effect: OpacityMask {
                                        maskSource: mask
                                    }
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 10
                                    color: "transparent"
                                    border.color: "white"
                                    border.width: 2
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        drawerLoader.item.visible = false
                                        root.runCommand(game.runcmd)
                                    }
                                }
                            }
                        }
                    }

                    // Allow mouse wheel scrolling.
                    MouseArea {
                        anchors.fill: parent
                        propagateComposedEvents: true
                        onWheel: function(wheel) {
                            var maxX = Math.max(0, flickable.contentWidth - flickable.width + 50)
                            var newX = flickable.contentX - wheel.angleDelta.y
                            flickable.contentX = Math.max(0, Math.min(newX, maxX))
                        }
                    }
                }
            }
        }
    }
}
