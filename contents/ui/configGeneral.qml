import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property var cfg_excludePatterns: []

    function addPattern() {
        var text = newPatternField.text.trim()
        if (text.length === 0) return
        cfg_excludePatterns = cfg_excludePatterns.concat([text])
        newPatternField.text = ""
    }

    function removePattern(index) {
        var updated = cfg_excludePatterns.slice()
        updated.splice(index, 1)
        cfg_excludePatterns = updated
    }

    Item {
        Kirigami.FormData.isSection: false // Optional, but ensures it's treated as a row
        implicitHeight: Kirigami.Units.largeSpacing * 2 // Adjust height as needed
    }

    QQC2.Label {
        Kirigami.FormData.label: "Excluded name patterns:"
        text: "Games whose name contains any of these (case-insensitive) will be hidden from the drawer."
        wrapMode: Text.WordWrap
        bottomPadding: 15
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
            model: page.cfg_excludePatterns

            delegate: RowLayout {
                Layout.fillWidth: true

                QQC2.Label {
                    text: modelData
                    Layout.fillWidth: true
                }

                QQC2.ToolButton {
                    icon.name: "edit-delete"
                    onClicked: page.removePattern(index)
                }
            }
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Add pattern:"

        QQC2.TextField {
            id: newPatternField
            placeholderText: "e.g. Proton"
            Layout.fillWidth: true
            onAccepted: page.addPattern()
        }

        QQC2.Button {
            text: "Add"
            onClicked: page.addPattern()
        }
    }
}
