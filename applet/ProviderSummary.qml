pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import plasma.applet.org.kyaulabs.kodometer as Private

QQC2.ItemDelegate {
    id: root

    required property var provider
    property bool compact: false
    property bool fillRemaining: true
    property bool showIdleWindows: false
    property string badgeText
    readonly property color accentColor: provider.display?.accentColor
                                         || Kirigami.Theme.highlightColor
    readonly property string errorText: typeof provider.error === "string" ? provider.error :
                                                                             provider.error
                                                                             ?.message || ""
    readonly property var windows: (provider.windows || []).filter(w => showIdleWindows || !w.idle)
    readonly property var limitingWindow: windows.reduce((lowest, w) => {
        const value = w.remainingPercent
        return Number.isFinite(value) && value >= 0 && value <= 100 && (!lowest || value
                                                                        < lowest.remainingPercent)
                ? w : lowest
    }, null)
    readonly property var cost: provider.cost || ({})
    readonly property var balance: cost.balance ?? cost.balanceUSD
    readonly property var spend: provider.api?.cost?.monthToDateUSD
    readonly property string amountText: {
        if (Number.isFinite(balance))
            return Private.PresentationFormatter.creditsLabel(balance, String(cost.currencyCode
                                                                              || "USD"))
        if (!windows.length && Number.isFinite(spend))
            return qsTr("API this month · %1").arg(Private.PresentationFormatter.usdLabel(spend))
        return ""
    }
    readonly property string title: provider.name || provider.label || provider.id || ""
    readonly property string subtitle: {
        if (errorText || provider.status?.label)
            return errorText || provider.status.label
        if (compact && limitingWindow && !amountText)
            return windowTitle(limitingWindow)
        if (provider.pendingSelection)
            return qsTr("Waiting for refresh…")
        return ""
    }

    function windowTitle(w) {
        return Private.PresentationFormatter.windowTitle(String(w.kind || ""), String(w.label
                                                                                      || ""))
    }
    function percent(value) {
        return Number.isFinite(value) ? qsTr("%1%").arg(Math.round(Math.max(0, Math.min(100,
                                                                                        value)) * 10)
                                                        / 10) : qsTr("Not reported")
    }

    padding: Kirigami.Units.largeSpacing
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             content.implicitHeight + topPadding + bottomPadding)
    Accessible.name: title
    Accessible.description: [subtitle, amountText, ...windows.map(w => windowTitle(w) + ": "
                                                                       + Private.PresentationFormatter.remainingLabel(
                                                                           w.remainingPercent))].filter(
        Boolean).join("; ")

    contentItem: RowLayout {
        id: content
        spacing: Kirigami.Units.largeSpacing
        ProviderIcon {
            Layout.alignment: root.compact ? Qt.AlignVCenter : Qt.AlignTop
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                                   + Kirigami.Units.smallSpacing
            Layout.preferredHeight: Layout.preferredWidth
            providerId: root.provider.id || ""
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    QQC2.Label {
                        Layout.fillWidth: true
                        text: root.title
                        textFormat: Text.PlainText
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    QQC2.Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.subtitle
                        textFormat: Text.PlainText
                        color: root.errorText ? Kirigami.Theme.negativeTextColor :
                                                Kirigami.Theme.textColor
                        font: Kirigami.Theme.smallFont
                        wrapMode: Text.Wrap
                    }
                }
                UsageBar {
                    visible: root.compact && !!root.limitingWindow && !root.amountText
                    Layout.preferredWidth: root.width * 0.24
                    Layout.minimumWidth: 0
                    Layout.preferredHeight: 6
                    percent: root.limitingWindow?.remainingPercent ?? NaN
                    accentColor: root.accentColor
                }
                QQC2.Label {
                    visible: text.length > 0
                    text: root.amountText || (root.compact && root.limitingWindow ? root.percent(
                                                                                        root.limitingWindow.remainingPercent) :
                                                                                    root.badgeText)
                    font.bold: true
                    textFormat: Text.PlainText
                    Layout.maximumWidth: root.width * 0.52
                    wrapMode: Text.Wrap
                }
                Kirigami.Icon {
                    source: "go-next-symbolic"
                    implicitWidth: Kirigami.Units.iconSizes.small
                    implicitHeight: width
                    opacity: 0.75
                }
            }
            QQC2.Label {
                objectName: "bankedResets"
                Layout.fillWidth: true
                visible: Number(root.provider.bankedResets || 0) >= 1
                text: qsTr("Banked resets: %1").arg(root.provider.bankedResets || 0)
                font: Kirigami.Theme.smallFont
            }
            GridLayout {
                Layout.fillWidth: true
                visible: !root.compact && root.windows.length > 0
                columns: root.windows.length > 1 && root.width >= Kirigami.Units.gridUnit * 18 ? 2 :
                                                                                                 1
                columnSpacing: Kirigami.Units.largeSpacing * 1.5
                Repeater {
                    model: root.compact ? [] : root.windows
                    delegate: ColumnLayout {
                        id: usage
                        required property var modelData
                        readonly property real value: root.fillRemaining ? Number(
                                                                               modelData.remainingPercent
                                                                               ?? NaN) : Number(
                                                                               modelData.usedPercent
                                                                               ?? (100 - Number(
                                                                                       modelData.remainingPercent
                                                                                       ?? NaN)))
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        spacing: 3
                        RowLayout {
                            Layout.fillWidth: true
                            QQC2.Label {
                                Layout.fillWidth: true
                                text: root.windowTitle(usage.modelData)
                                textFormat: Text.PlainText
                                font: Kirigami.Theme.smallFont
                                opacity: 0.8
                                wrapMode: Text.Wrap
                            }
                            QQC2.Label {
                                text: root.percent(usage.value)
                                font: Kirigami.Theme.smallFont
                            }
                        }
                        UsageBar {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 6
                            objectName: "summaryQuotaBar"
                            percent: usage.value
                            accentColor: root.accentColor
                        }
                    }
                }
            }
        }
    }
}
