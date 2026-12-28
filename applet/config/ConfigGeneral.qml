pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root
    implicitWidth: Kirigami.Units.gridUnit * 39
    implicitHeight: Kirigami.Units.gridUnit * 26
    readonly property bool narrow: width < Kirigami.Units.gridUnit * 30
    property int section: 0
    readonly property string providerId: providers[section - 1]?.id || ""
    readonly property string providerName: providers[section - 1]?.name || ""
    property alias providerContent: editors.data
    property url assetsPath: Qt.resolvedUrl("../assets/")
    readonly property alias scrollView: page.scrollView
    readonly property alias flickable: page.flickable
    readonly property var providers: [
        {
            id: "openai",
            name: "OpenAI",
            color: "#A28BE0"
        },
        {
            id: "claude",
            name: "Claude",
            color: "#D97757"
        },
        {
            id: "gemini",
            name: "Gemini",
            color: "#4285F4"
        },
        {
            id: "deepseek",
            name: "DeepSeek",
            color: "#4D6BFE"
        },
        {
            id: "kimi",
            name: "Kimi Code",
            color: "#49A3B0"
        },
        {
            id: "openrouter",
            name: "OpenRouter",
            color: "#C8FF00"
        },
        {
            id: "xai",
            name: "xAI",
            color: "#8E8E93"
        },
        {
            id: "zai",
            name: "z.ai",
            color: "#E85A6A"
        }
    ]
    property alias cfg_autoRefresh: automatic.checked
    property alias cfg_refreshIntervalMinutes: refreshInterval.value
    property alias cfg_showIdleWindows: idleWindows.checked
    property alias cfg_showOpenAISpark: spark.checked
    property bool cfg_openaiTabbed: true
    property bool cfg_compactPopup: false
    property bool cfg_quotaBarsRemaining: true
    property bool cfg_panelDonutCharts: false
    property bool cfg_panelSystemAccent: false
    property alias cfg_quotaNotifications: notifications.checked
    property alias cfg_quotaNotificationThreshold: notificationThreshold.value
    property var cfg_hiddenQuotaWindows: []
    property string cfg_quotaWindowCatalog: "[]"
    property var cfg_disabledProviders: []
    property string cfg_providerColors: "{}"
    readonly property var quotaWindows: {
        try {
            const entries = JSON.parse(cfg_quotaWindowCatalog)
            return Array.isArray(entries) ? entries.filter(entry => entry && typeof entry.key
                                                                    === "string"
                                                                    && typeof entry.provider
                                                                    === "string"
                                                                    && typeof entry.label
                                                                    === "string" && !
                                                                    /^openai\/.*spark/i.test(
                                                                        entry.key)).slice(0, 128) :
                                            []
        } catch (error) {
            return []
        }
    }
    readonly property var providerColors: {
        try {
            const colors = JSON.parse(cfg_providerColors)
            const result = {}
            for (const provider of providers) {
                const color = colors?.[provider.id]
                if (typeof color === "string" && /^#[0-9a-fA-F]{6}$/.test(color))
                    result[provider.id] = color
            }
            return result
        } catch (error) {
            return ({})
        }
    }
    function setProviderColor(id, value) {
        const colors = Object.assign({}, providerColors)
        if (/^#[0-9a-fA-F]{6}$/.test(value))
            colors[id] = value
        else
            delete colors[id]
        cfg_providerColors = JSON.stringify(colors)
    }
    function excluding(list, id, enabled) {
        const next = list.filter(key => key !== id)
        if (!enabled)
            next.push(id)
        return next
    }
    onSectionChanged: Qt.callLater(() => page.flickable.contentY = page.flickable.originY)

    component SettingLabel: QQC2.Label {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
    }
    component SectionTitle: SettingLabel {
        font.bold: true
        Layout.topMargin: Kirigami.Units.largeSpacing
    }
    component Choices: QQC2.ComboBox {
        Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 6, page.width * 0.5)
        Layout.preferredWidth: Kirigami.Units.gridUnit * 9
    }
    RowLayout {
        anchors.fill: parent
        spacing: 0
        QQC2.ScrollView {
            id: rail
            visible: !root.narrow
            Layout.fillHeight: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 9
            contentWidth: availableWidth
            clip: true
            background: Rectangle {
                color: Kirigami.Theme.alternateBackgroundColor
            }
            ColumnLayout {
                width: rail.availableWidth
                spacing: Kirigami.Units.smallSpacing
                QQC2.ItemDelegate {
                    objectName: "settings-general"
                    Layout.fillWidth: true
                    icon.name: "configure-symbolic"
                    text: qsTr("General")
                    highlighted: !root.section
                    onClicked: root.section = 0
                }
                SectionTitle {
                    Layout.leftMargin: Kirigami.Units.largeSpacing
                    text: qsTr("Providers")
                }
                Repeater {
                    model: root.providers
                    delegate: QQC2.ItemDelegate {
                        id: nav
                        required property var modelData
                        required property int index
                        objectName: "settings-" + modelData.id
                        Layout.fillWidth: true
                        highlighted: root.section === index + 1
                        onClicked: root.section = index + 1
                        readonly property bool off: root.cfg_disabledProviders.includes(
                                                        modelData.id)
                        Accessible.name: off ? qsTr("%1, off").arg(modelData.name) : modelData.name
                        contentItem: RowLayout {
                            spacing: Kirigami.Units.largeSpacing
                            Rectangle {
                                readonly property bool backed: ["openai", "openrouter"].includes(
                                    nav.modelData.id)
                                implicitWidth: Kirigami.Units.iconSizes.smallMedium
                                implicitHeight: implicitWidth
                                radius: 4
                                color: backed ? "#252333" : "transparent"
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: parent.backed ? 2 : 0
                                    source: root.assetsPath + "providers/" + nav.modelData.id
                                            + ".svg"
                                    sourceSize.width: Math.ceil(width * Screen.devicePixelRatio)
                                    fillMode: Image.PreserveAspectFit
                                }
                            }
                            QQC2.Label {
                                Layout.fillWidth: true
                                text: nav.modelData.name
                                elide: Text.ElideRight
                            }
                            QQC2.Label {
                                visible: nav.off
                                text: qsTr("Off")
                                opacity: 0.75
                                font: Kirigami.Theme.smallFont
                            }
                        }
                    }
                }
                Image {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Kirigami.Units.largeSpacing
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 6
                    Layout.preferredHeight: Kirigami.Units.gridUnit * 2
                    fillMode: Image.PreserveAspectFit
                    source: root.assetsPath + (Kirigami.Theme.backgroundColor.hslLightness < 0.5
                                               ? "kodometer-iris-on-dark.svg" :
                                                 "kodometer-deep-iris-on-light.svg")
                }
            }
        }
        Kirigami.Separator {
            Layout.fillHeight: true
            visible: rail.visible
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            QQC2.ComboBox {
                objectName: "settingsPicker"
                visible: root.narrow
                Layout.fillWidth: true
                Accessible.name: qsTr("Settings page")
                model: [qsTr("General")].concat(root.providers.map(p => p.name))
                currentIndex: root.section
                onActivated: index => root.section = index
            }
            Kirigami.ScrollablePage {
                id: page
                Layout.fillWidth: true
                Layout.fillHeight: true
                readonly property QQC2.ScrollView scrollView: contentItem as QQC2.ScrollView
                verticalScrollBarPolicy: flickable.contentHeight > flickable.height
                                         ? QQC2.ScrollBar.AlwaysOn : QQC2.ScrollBar.AlwaysOff
                Binding {
                    target: page.scrollView.QQC2.ScrollBar.vertical
                    property: "visible"
                    value: page.verticalScrollBarPolicy === QQC2.ScrollBar.AlwaysOn
                }
                ColumnLayout {
                    width: parent.width
                    spacing: Kirigami.Units.largeSpacing
                    RowLayout {
                        Layout.fillWidth: true
                        Kirigami.Heading {
                            Layout.fillWidth: true
                            level: 2
                            text: root.providerName || qsTr("General")
                        }
                        Repeater {
                            model: root.providers
                            delegate: QQC2.Switch {
                                required property var modelData
                                objectName: "provider-" + modelData.id
                                text: qsTr("Enabled")
                                visible: root.providerId === modelData.id
                                checked: !root.cfg_disabledProviders.includes(modelData.id)
                                onClicked: root.cfg_disabledProviders = root.excluding(
                                               root.cfg_disabledProviders, modelData.id, checked)
                            }
                        }
                    }
                    ColumnLayout {
                        visible: !root.section
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.largeSpacing
                        SectionTitle {
                            text: qsTr("Refresh and alerts")
                        }
                        QQC2.Frame {
                            Layout.fillWidth: true
                            contentItem: ColumnLayout {
                                spacing: Kirigami.Units.largeSpacing
                                RowLayout {
                                    SettingLabel {
                                        text: qsTr("Automatic refresh")
                                    }
                                    QQC2.SpinBox {
                                        id: refreshInterval
                                        objectName: "refreshInterval"
                                        Accessible.name: qsTr("Refresh interval in minutes")
                                        from: 1
                                        to: 1440
                                        value: 5
                                        editable: true
                                        enabled: automatic.checked
                                        visible: enabled
                                    }
                                    QQC2.Label {
                                        text: qsTr("min")
                                        visible: automatic.checked
                                    }
                                    QQC2.Switch {
                                        id: automatic
                                        checked: true
                                        Accessible.name: qsTr("Automatic refresh")
                                    }
                                }
                                Kirigami.Separator {
                                    Layout.fillWidth: true
                                }
                                RowLayout {
                                    SettingLabel {
                                        text: qsTr("Low quota alert")
                                    }
                                    QQC2.SpinBox {
                                        id: notificationThreshold
                                        objectName: "quotaNotificationThreshold"
                                        Accessible.name: qsTr("Remaining quota (%)")
                                        from: 1
                                        to: 50
                                        value: 10
                                        editable: true
                                        enabled: notifications.checked
                                        visible: enabled
                                    }
                                    QQC2.Label {
                                        text: "%"
                                        visible: notifications.checked
                                    }
                                    QQC2.Switch {
                                        id: notifications
                                        Accessible.name: qsTr("Low quota alert")
                                    }
                                }
                                SettingLabel {
                                    visible: notifications.checked
                                    text: qsTr("Alerts include hidden windows.")
                                    font: Kirigami.Theme.smallFont
                                }
                            }
                        }
                        SectionTitle {
                            text: qsTr("Display")
                        }
                        QQC2.Frame {
                            Layout.fillWidth: true
                            contentItem: ColumnLayout {
                                spacing: Kirigami.Units.largeSpacing
                                RowLayout {
                                    SettingLabel {
                                        text: qsTr("Popup layout")
                                    }
                                    Choices {
                                        objectName: "popupLayout"
                                        Accessible.name: qsTr("Popup layout")
                                        model: [qsTr("Tabbed"), qsTr("Compact")]
                                        currentIndex: root.cfg_compactPopup ? 1 : 0
                                        onActivated: index => root.cfg_compactPopup = index === 1
                                    }
                                }
                                Kirigami.Separator {
                                    Layout.fillWidth: true
                                }
                                RowLayout {
                                    SettingLabel {
                                        text: qsTr("Panel meters")
                                    }
                                    Choices {
                                        objectName: "panelDonutCharts"
                                        Accessible.name: qsTr("Panel meters")
                                        model: [qsTr("Bars"), qsTr("Donuts")]
                                        currentIndex: root.cfg_panelDonutCharts ? 1 : 0
                                        onActivated: index => root.cfg_panelDonutCharts = index
                                                              === 1
                                    }
                                }
                                RowLayout {
                                    visible: !root.cfg_panelDonutCharts
                                    SettingLabel {
                                        text: qsTr("Fallback accent")
                                    }
                                    Choices {
                                        objectName: "panelSystemAccent"
                                        Accessible.name: qsTr("Fallback accent")
                                        model: [qsTr("Kodometer Iris"), qsTr("Desktop accent")]
                                        currentIndex: root.cfg_panelSystemAccent ? 1 : 0
                                        onActivated: index => root.cfg_panelSystemAccent = index
                                                              === 1
                                    }
                                }
                                Kirigami.Separator {
                                    Layout.fillWidth: true
                                }
                                RowLayout {
                                    visible: !root.cfg_compactPopup
                                    SettingLabel {
                                        text: qsTr("Popup bars")
                                    }
                                    QQC2.RadioButton {
                                        objectName: "quotaBarsRemaining"
                                        text: qsTr("Remaining")
                                        checked: root.cfg_quotaBarsRemaining
                                        onClicked: root.cfg_quotaBarsRemaining = true
                                    }
                                    QQC2.RadioButton {
                                        objectName: "quotaBarsUsed"
                                        text: qsTr("Used")
                                        checked: !root.cfg_quotaBarsRemaining
                                        onClicked: root.cfg_quotaBarsRemaining = false
                                    }
                                }
                                RowLayout {
                                    SettingLabel {
                                        text: qsTr("Show idle windows")
                                    }
                                    QQC2.Switch {
                                        id: idleWindows
                                        objectName: "showIdleWindows"
                                        Accessible.name: qsTr("Show idle windows")
                                    }
                                }
                            }
                        }
                    }
                    QQC2.Frame {
                        visible: editors.implicitHeight > 0 && root.section > 0
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            id: editors
                            spacing: Kirigami.Units.largeSpacing
                        }
                    }
                    SectionTitle {
                        visible: root.section > 0
                        text: qsTr("Display")
                    }
                    QQC2.Frame {
                        visible: root.section > 0
                        Layout.fillWidth: true
                        contentItem: ColumnLayout {
                            spacing: Kirigami.Units.largeSpacing
                            RowLayout {
                                visible: root.providerId === "openai"
                                SettingLabel {
                                    text: qsTr("Plan and API")
                                }
                                Choices {
                                    objectName: "openaiTabbed"
                                    Accessible.name: qsTr("Plan and API")
                                    model: [qsTr("Tabs"), qsTr("Stacked")]
                                    currentIndex: root.cfg_openaiTabbed ? 0 : 1
                                    onActivated: index => root.cfg_openaiTabbed = index === 0
                                }
                            }
                            Kirigami.Separator {
                                Layout.fillWidth: true
                                visible: root.providerId === "openai"
                            }
                            SettingLabel {
                                visible: windowChoices.visible
                                text: qsTr("Quota windows")
                            }
                            Flow {
                                id: windowChoices
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: Kirigami.Units.smallSpacing
                                visible: root.providerId === "openai" || root.quotaWindows.some(w
                                                                                                => w.key.startsWith(
                                                                                                       root.providerId
                                                                                                       + "/"))
                                Repeater {
                                    model: root.quotaWindows
                                    delegate: QQC2.CheckBox {
                                        id: windowSwitch
                                        required property var modelData
                                        visible: modelData.key.startsWith(root.providerId + "/")
                                        objectName: "quota-window-" + modelData.key
                                        text: modelData.label
                                        width: Math.min(implicitWidth, parent.width)
                                        contentItem: QQC2.Label {
                                            text: windowSwitch.text
                                            textFormat: Text.PlainText
                                            wrapMode: Text.Wrap
                                            leftPadding: windowSwitch.mirrored ? 0 :
                                                                                 windowSwitch.indicator.width
                                                                                 + windowSwitch.spacing
                                            rightPadding: windowSwitch.mirrored
                                                          ? windowSwitch.indicator.width
                                                            + windowSwitch.spacing : 0
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        checked: !root.cfg_hiddenQuotaWindows.includes(
                                                     modelData.key)
                                        onClicked: root.cfg_hiddenQuotaWindows = root.excluding(
                                                       root.cfg_hiddenQuotaWindows, modelData.key,
                                                       checked)
                                    }
                                }
                                QQC2.CheckBox {
                                    id: spark
                                    objectName: "showOpenAISpark"
                                    visible: root.providerId === "openai"
                                    text: qsTr("Spark")
                                }
                            }
                            Kirigami.Separator {
                                Layout.fillWidth: true
                                visible: windowChoices.visible
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                SettingLabel {
                                    text: qsTr("Accent")
                                }
                                Repeater {
                                    model: root.providers
                                    delegate: ChartColorControl {
                                        id: providerColor
                                        required property var modelData
                                        visible: root.providerId === modelData.id
                                        objectName: "provider-color-" + modelData.id
                                        fallbackColor: modelData.color
                                        resetText: qsTr("Default")
                                        onColorValueChanged: {
                                            if (colorValue !== (root.providerColors[modelData.id]
                                                                || ""))
                                                root.setProviderColor(modelData.id, colorValue)
                                        }
                                        Binding {
                                            target: providerColor
                                            property: "colorValue"
                                            value: root.providerColors[providerColor.modelData.id]
                                                   || ""
                                        }
                                    }
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                SettingLabel {
                                    text: qsTr("Preview")
                                }
                                Rectangle {
                                    objectName: "accentPreview"
                                    Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                                    Layout.preferredHeight: 6
                                    radius: 3
                                    color: Qt.alpha(Kirigami.Theme.textColor, 0.16)
                                    Rectangle {
                                        width: parent.width * 0.72
                                        height: parent.height
                                        radius: parent.radius
                                        color: root.providerColors[root.providerId]
                                               || root.providers[root.section - 1]?.color
                                               || Kirigami.Theme.highlightColor
                                    }
                                }
                                QQC2.Label {
                                    text: qsTr("72%")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
