pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import plasma.applet.org.kyaulabs.kodometer as Private

PaginatedPage {
    id: root

    required property var provider
    readonly property string providerId: String(provider.id || "")
    onProviderIdChanged: currentPage = 0
    property int clockTick: 0
    property bool showIdleWindows: false
    property bool fillRemaining: true
    property bool openaiTabbed: true
    property bool compact: false
    property bool showName: true
    property int openaiSection: 0
    readonly property bool isOpenAI: providerId === "openai"
    readonly property bool apiOnly: isOpenAI && !!provider.apiOnly
    readonly property bool serviceTabs: isOpenAI && openaiTabbed && !apiOnly && !!apiData.configured
    readonly property bool planVisible: !apiOnly && (!serviceTabs || openaiSection === 0)
    readonly property bool apiVisible: isOpenAI && !!apiData.configured && (!serviceTabs
                                                                            || openaiSection === 1)
    readonly property string updatedAt: (planVisible ? provider.updatedAt : apiData.updatedAt) || ""
    onOpenaiSectionChanged: currentPage = 0
    readonly property var apiData: provider.api || ({})
    readonly property var apiCost: apiData.cost || ({})
    property var quotaHistory: null
    readonly property var historySeries: {
        if (!quotaHistory)
            return []
        quotaHistory.revision
        return quotaHistory.view(String(provider.id || ""))
    }
    property var switching: null
    property bool loading: false
    readonly property color accentColor: provider.display && provider.display.accentColor
                                         ? provider.display.accentColor :
                                           Kirigami.Theme.highlightColor
    readonly property var windows: planVisible && provider.windows ? provider.windows.filter(
                                                                         windowData
                                                                         => root.showIdleWindows ||
                                                                            !windowData.idle) : []
    readonly property var identity: planVisible ? provider.identity || ({}) : ({})
    readonly property string profileText: planVisible ? [provider.profileName, identity.plan,
                                                         identity.accountEmail].filter(Boolean).join(
                                                            " · ") : ""
    readonly property var statusData: planVisible ? provider.status || ({}) : ({})
    readonly property var credits: planVisible ? provider.credits || ({}) : ({})
    readonly property var cost: planVisible ? provider.cost || ({}) : ({})
    readonly property var detailSections: planVisible ? provider.details || [] : []
    readonly property var accounts: planVisible ? provider.accounts || [] : []
    readonly property string errorText: typeof provider.error === "string" ? provider.error : (
                                                                                 provider.error
                                                                                 && provider.error.message
                                                                                 || "")
    readonly property bool hasCredits: credits.remaining !== undefined && credits.remaining !== null
    readonly property bool hasBalance: cost.balance !== undefined || cost.balanceUSD !== undefined
    readonly property real balance: Number(cost.balance !== undefined ? cost.balance :
                                                                        cost.balanceUSD)
    readonly property string balanceCurrency: String(cost.currencyCode || "USD")
    readonly property bool hasBalanceBreakdown: cost.toppedUpBalance !== undefined
                                                || cost.grantedBalance !== undefined
    readonly property bool hasCost: root.hasBalance || cost.todayUSD !== undefined
                                    || cost.last30DaysUSD !== undefined || cost.usedUSD
                                    !== undefined

    contentItem: ColumnLayout {
        id: details
        objectName: "pageContent"

        parent: root.contentHost
        width: root.width
        spacing: Kirigami.Units.largeSpacing

        RowLayout {
            Layout.fillWidth: true

            visible: root.showName || root.serviceTabs || !!root.statusData.label || root.apiOnly
            QQC2.Label {
                Layout.fillWidth: true
                text: root.apiOnly ? qsTr("OpenAI API") : root.showName ? root.provider.name
                                                                          || root.providerId :
                                                                          root.profileText
                textFormat: Text.PlainText
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * (root.showName
                                                                        || root.apiOnly ? 1.35 : 1)
                font.bold: root.showName || root.apiOnly
                elide: Text.ElideRight
            }
            QQC2.TabBar {
                objectName: "openaiServiceTabs"
                Layout.preferredWidth: Kirigami.Units.gridUnit * 9.5
                Layout.maximumWidth: root.width
                visible: root.serviceTabs
                currentIndex: root.openaiSection
                onCurrentIndexChanged: {
                    if (currentIndex >= 0)
                        root.openaiSection = currentIndex
                }
                QQC2.TabButton {
                    text: qsTr("Plan")
                }
                QQC2.TabButton {
                    text: qsTr("API")
                }
            }

            Rectangle {
                visible: Boolean(root.statusData.label)
                radius: height / 2
                color: root.statusData.level === "critical"
                       ? Kirigami.Theme.negativeBackgroundColor :
                         Kirigami.Theme.neutralBackgroundColor
                implicitWidth: statusLabel.implicitWidth + Kirigami.Units.largeSpacing
                implicitHeight: statusLabel.implicitHeight + Kirigami.Units.smallSpacing

                QQC2.Label {
                    id: statusLabel
                    anchors.centerIn: parent
                    text: root.statusData.label || ""
                    font: Kirigami.Theme.smallFont
                }
            }
        }

        QQC2.Label {
            objectName: "pendingAccountUsage"
            Layout.fillWidth: true
            visible: Boolean(root.provider.pendingSelection)
            text: root.loading ? qsTr("Loading usage for this selection…") : qsTr(
                                     "No usage for this selection. Refresh or choose another account.")
            wrapMode: Text.WordWrap
        }

        QQC2.Label {
            objectName: "selectedOAuthProfile"
            Layout.fillWidth: true
            visible: text.length > 0 && (root.showName || (!root.serviceTabs &&
                                                           !root.statusData.label))
            text: root.profileText
            opacity: 0.8
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
        }

        QQC2.Label {
            objectName: "selectedWalletAccount"
            Layout.fillWidth: true
            visible: Boolean(root.provider.accountName)
            text: qsTr("Account: %1").arg(root.provider.accountName || "")
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
        }

        QQC2.Label {
            objectName: "bankedResets"
            Layout.fillWidth: true
            visible: root.planVisible && Number(root.provider.bankedResets || 0) >= 1
            text: qsTr("Banked resets: %1").arg(root.provider.bankedResets || 0)
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
        }

        GridLayout {
            Layout.fillWidth: true
            visible: root.windows.length > 0
            columns: root.compact && root.windows.length > 1 && root.width
                     >= Kirigami.Units.gridUnit * 14 ? 2 : 1
            rowSpacing: Kirigami.Units.largeSpacing * 1.5
            columnSpacing: Kirigami.Units.largeSpacing
            Repeater {
                model: root.windows
                delegate: WindowRow {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    windowData: modelData
                    compact: root.compact
                    fillRemaining: root.fillRemaining
                    accentColor: root.accentColor
                    clockTick: root.clockTick
                }
            }
        }

        Repeater {
            model: root.detailSections

            delegate: DetailSection {
                required property var modelData

                Layout.fillWidth: true
                section: modelData
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.accounts.length > 0
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Separator {
                Layout.fillWidth: true
            }
            QQC2.Label {
                text: qsTr("Accounts")
                font.bold: true
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.08
            }
            Repeater {
                model: root.accounts

                delegate: ProviderSummary {
                    required property var modelData

                    Layout.fillWidth: true
                    provider: modelData
                    compact: root.compact
                    showIdleWindows: root.showIdleWindows
                    fillRemaining: root.fillRemaining
                    badgeText: modelData.active ? qsTr("Active") : ""
                }
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            visible: root.hasCredits || root.hasCost
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.hasCredits
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: qsTr("Credits")
                font.bold: true
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.08
            }
            QQC2.Label {
                text: Private.PresentationFormatter.creditsLabel(Number(root.credits.remaining),
                                                                 String(root.credits.unit
                                                                        || "credits"))
                color: Kirigami.Theme.disabledTextColor
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.hasCost
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: qsTr("Billing")
                font.bold: true
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.08
            }
            QQC2.Label {
                visible: root.hasBalance
                text: qsTr("%1: %2").arg(root.cost.period || qsTr("Balance")).arg(
                          Private.PresentationFormatter.creditsLabel(root.balance,
                                                                     root.balanceCurrency))
            }
            QQC2.Label {
                visible: root.hasBalanceBreakdown
                text: qsTr("Paid: %1 · Granted: %2").arg(Private.PresentationFormatter.creditsLabel(
                                                             Number(root.cost.toppedUpBalance || 0),
                                                             root.balanceCurrency)).arg(
                          Private.PresentationFormatter.creditsLabel(Number(
                                                                         root.cost.grantedBalance
                                                                         || 0), root.balanceCurrency))
                color: Kirigami.Theme.disabledTextColor
            }
            QQC2.Label {
                visible: root.cost.spent !== undefined
                text: qsTr("Spent: %1").arg(Private.PresentationFormatter.creditsLabel(Number(
                                                                                           root.cost.spent
                                                                                           || 0), root.balanceCurrency))
                color: Kirigami.Theme.disabledTextColor
            }
            QQC2.Label {
                visible: root.cost.usedUSD !== undefined && root.cost.limitUSD !== undefined
                text: qsTr("%1: %2 / %3").arg(root.cost.period || qsTr("Monthly cap")).arg(
                          Private.PresentationFormatter.usdLabel(Number(root.cost.usedUSD
                                                                        || 0))).arg(
                          Private.PresentationFormatter.usdLabel(Number(root.cost.limitUSD || 0)))
            }
            QQC2.Label {
                visible: root.cost.todayUSD !== undefined
                text: qsTr("Today: %1").arg(Private.PresentationFormatter.usdLabel(Number(
                                                                                       root.cost.todayUSD
                                                                                       || 0)))
            }
            QQC2.Label {
                visible: root.cost.last30DaysUSD !== undefined
                text: qsTr("%1: %2").arg(root.cost.historyPartial ? qsTr("Last 30 days (partial)") :
                                                                    qsTr("Last 30 days")).arg(
                          Private.PresentationFormatter.usdLabel(Number(root.cost.last30DaysUSD
                                                                        || 0)))
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            visible: historyChart.visible && !root.compact
        }
        QuotaHistoryChart {
            id: historyChart
            objectName: "quotaHistoryChart"
            Layout.fillWidth: true
            visible: ["openai", "claude", "gemini", "kimi", "zai"].includes(String(
                                                                                root.provider.id))
            && windows.length > 0
            windows: root.windows.filter(windowData => windowData.kind !== "spend-limit")
            series: root.historySeries
            accentColor: root.accentColor
            endTime: {
                root.clockTick
                root.historySeries
                return Date.now() / 1000
            }
        }

        ColumnLayout {
            objectName: "openaiApiSection"
            Layout.fillWidth: true
            visible: root.apiVisible
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                visible: metrics.visible
                QQC2.Label {
                    Layout.fillWidth: true
                    text: root.planVisible ? qsTr("API · Month to date") : qsTr("Month to date")
                    font.bold: true
                    wrapMode: Text.Wrap
                }
                QQC2.Label {
                    visible: !!root.apiCost.historyEndDate
                    text: {
                        if (!visible)
                            return ""
                        const date = new Date(root.apiCost.historyEndDate + "T12:00:00")
                        return qsTr("%1 1–%2 UTC").arg(Qt.formatDate(date, "MMM")).arg(date.getDate(
                                                                                           ))

                    }
                    font: Kirigami.Theme.smallFont
                    opacity: 0.8
                }
            }
            QQC2.Frame {
                id: metrics
                visible: root.apiCost.monthToDateUSD !== undefined || root.apiData.usage
                         ?.cachedInputPercent !== undefined
                Layout.fillWidth: true
                contentItem: RowLayout {
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        visible: root.apiCost.monthToDateUSD !== undefined
                        QQC2.Label {
                            text: qsTr("Spend")
                            opacity: 0.8
                        }
                        QQC2.Label {
                            objectName: "openaiMonthToDate"
                            text: Private.PresentationFormatter.usdLabel(Number(
                                                                             root.apiCost.monthToDateUSD
                                                                             || 0))
                            font.bold: true
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.5
                        }
                    }
                    Kirigami.Separator {
                        Layout.fillHeight: true
                        visible: root.apiCost.monthToDateUSD !== undefined && root.apiData.usage
                                 ?.cachedInputPercent !== undefined
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        visible: root.apiData.usage?.cachedInputPercent !== undefined
                        QQC2.Label {
                            text: qsTr("Cached input")
                            opacity: 0.8
                        }
                        QQC2.Label {
                            objectName: "openaiCachedInput"
                            text: qsTr("%1%").arg(Number(root.apiData.usage?.cachedInputPercent
                                                         || 0).toFixed(1))
                            font.bold: true
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.5
                        }
                    }
                }
            }
            CostHistory {
                objectName: "openaiApiHistory"
                Layout.fillWidth: true
                cost: root.apiCost
                showNotes: false
                accentColor: root.accentColor
            }
        }

        CostHistory {
            objectName: "costHistory"
            Layout.fillWidth: true
            cost: root.cost
            accentColor: root.accentColor
        }

        ProviderActionRow {
            objectName: "providerActionRow"
            Layout.fillWidth: true
            providerId: root.apiVisible && !root.planVisible ? "openai-api" : root.providerId
            region: String(root.provider.region || "")
        }

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: root.errorText.length > 0 || Boolean(root.provider.accountsError)
            type: Kirigami.MessageType.Error
            text: root.errorText || root.provider.accountsError || ""
        }
    }
}
