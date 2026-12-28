pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

PaginatedPage {
    id: root

    property var providers: []
    property bool showIdleWindows: false
    property bool fillRemaining: true
    property bool compact: false

    signal providerSelected(string providerId)

    contentItem: ColumnLayout {
        id: overview
        objectName: "pageContent"

        parent: root.contentHost
        width: root.width
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            Layout.margins: Kirigami.Units.smallSpacing
            QQC2.Label {
                Layout.fillWidth: true
                text: root.compact ? qsTr("Remaining") : qsTr("Overview")
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.35
                font.bold: true
            }
            QQC2.Label {
                visible: !root.compact && root.providers.some(p => p.windows?.length)
                text: root.fillRemaining ? qsTr("Remaining") : qsTr("Used")
                opacity: 0.75
                font: Kirigami.Theme.smallFont
            }
        }

        Repeater {
            model: root.providers

            delegate: ProviderSummary {
                required property var modelData
                objectName: "overview-provider-" + modelData.id

                Layout.fillWidth: true
                provider: modelData
                compact: root.compact
                showIdleWindows: root.showIdleWindows
                fillRemaining: root.fillRemaining
                onClicked: root.providerSelected(modelData.id)
            }
        }
    }
}
