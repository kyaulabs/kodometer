pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import plasma.applet.org.kyaulabs.kodometer as Private

QQC2.Frame {
    id: root
    required property var windowData
    property bool compact: false
    property color accentColor: Kirigami.Theme.highlightColor
    property int clockTick: 0
    property bool fillRemaining: true
    readonly property real remaining: Number(windowData.remainingPercent ?? NaN)
    readonly property real used: Math.max(0, Math.min(100, Number(windowData.usedPercent ?? (100
                                                                                             - remaining))))
    readonly property string resetText: {
        root.clockTick
        const value = Private.PresentationFormatter.resetLabel(String(windowData.resetAt || ""))
        return value ? qsTr("Resets %1").arg(value) : ""
    }
    padding: compact ? Kirigami.Units.largeSpacing : 0
    background: Rectangle {
        visible: root.compact
        color: Qt.alpha(Kirigami.Theme.textColor, 0.04)
        border.color: Qt.alpha(Kirigami.Theme.textColor, 0.15)
        radius: Kirigami.Units.cornerRadius
    }
    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing
            QQC2.Label {
                id: title
                Layout.fillWidth: true
                text: Private.PresentationFormatter.windowTitle(String(root.windowData.kind || ""),
                                                                String(root.windowData.label || ""))
                textFormat: Text.PlainText
                horizontalAlignment: root.compact ? Text.AlignHCenter : Text.AlignLeft
                wrapMode: Text.Wrap
                font.bold: true
            }
            QQC2.Label {
                Layout.fillWidth: true
                visible: !root.compact && !!text
                text: root.resetText
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.8
            }
            QQC2.Label {
                visible: !root.compact
                text: root.fillRemaining ? Private.PresentationFormatter.remainingLabel(
                                               root.windowData.remainingPercent) : Number.isFinite(
                                               root.used) ? qsTr("%1% used").arg(Math.round(
                                                                                     root.used
                                                                                     * 10) / 10) :
                                                            qsTr("Not reported")
                font.bold: true
            }
        }
        QuotaRing {
            objectName: "compactQuota-" + root.windowData.kind
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Kirigami.Units.gridUnit * 4
            Layout.preferredHeight: Layout.preferredWidth
            visible: root.compact
            quotaLabel: title.text
            remaining: root.remaining
            accentColor: root.accentColor
            showValue: false
            Column {
                anchors.centerIn: parent
                QQC2.Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Number.isFinite(root.remaining) ? qsTr("%1%").arg(Math.round(
                                                                                root.remaining
                                                                                * 10) / 10) : "—"
                    font.bold: true
                }
                QQC2.Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: qsTr("left")
                    visible: Number.isFinite(root.remaining)
                    font: Kirigami.Theme.smallFont
                }
            }
        }
        QQC2.Label {
            Layout.fillWidth: true
            visible: root.compact && !!text
            horizontalAlignment: Text.AlignHCenter
            text: root.resetText
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }
        UsageBar {
            objectName: "detailQuotaBar"
            visible: !root.compact
            Layout.fillWidth: true
            Layout.preferredHeight: 7
            percent: root.fillRemaining ? root.remaining : root.used
            accentColor: root.accentColor
        }
    }
}
