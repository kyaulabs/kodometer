pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: root

    property var providers: []
    readonly property color overviewAccentColor: brand.logoColor

    BrandPalette {
        id: brand
        objectName: "tabBrandPalette"
    }
    property bool overviewVisible: providers.length > 1
    property int selectedIndex: overviewVisible ? 0 : -1
    readonly property var tabs: {
        const result = []
        if (overviewVisible) {
            result.push({
                            id: "",
                            name: qsTr("Overview"),
                            accent: root.overviewAccentColor,
                            overview: true
                        })
        }
        for (const provider of providers) {
            result.push({
                            id: provider.id,
                            name: provider.name || provider.id,
                            accent: provider.display && provider.display.accentColor
                                    ? provider.display.accentColor : Kirigami.Theme.highlightColor,
                            overview: false
                        })
        }
        return result
    }
    readonly property int tabCount: tabs.length

    signal overviewSelected
    signal providerSelected(string providerId)

    function activateTab(index) {
        if (index < 0 || index >= tabs.length) {
            return
        }
        const tab = tabs[index]
        if (tab.overview) {
            overviewSelected()
        } else {
            providerSelected(tab.id)
        }
    }

    implicitHeight: Kirigami.Units.gridUnit * 2.25

    ListView {
        id: tabList

        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: Kirigami.Units.smallSpacing
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.tabs
        currentIndex: root.selectedIndex

        delegate: QQC2.TabButton {
            id: button
            objectName: "provider-tab-" + index

            required property int index
            required property var modelData
            width: Math.max(Kirigami.Units.gridUnit * 1.75, (tabList.width - tabList.spacing * (
                                                                 root.tabCount - 1)) / Math.max(1,
                                                                                                root.tabCount))
            text: button.modelData.name
            Accessible.name: text
            QQC2.ToolTip.text: text
            QQC2.ToolTip.visible: hovered || activeFocus
            background: Rectangle {
                color: Qt.alpha(button.modelData.accent, button.checked ? 0.13 : button.hovered
                                                                          ? 0.07 : 0)
                radius: Kirigami.Units.cornerRadius
                border.color: button.activeFocus ? Kirigami.Theme.focusColor : "transparent"
            }
            height: tabList.height
            topPadding: Kirigami.Units.smallSpacing
            bottomPadding: topPadding
            checked: index === root.selectedIndex
            palette.highlight: button.modelData.overview ? root.overviewAccentColor :
                                                           Kirigami.Theme.highlightColor
            onClicked: root.activateTab(index)

            Rectangle {
                objectName: "provider-tab-accent-" + button.index
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: Math.max(2, Kirigami.Units.smallSpacing / 2)
                opacity: button.checked ? 1 : 0
                radius: height / 2
                color: button.modelData.accent || Kirigami.Theme.highlightColor
            }

            contentItem: Item {
                Column {
                    objectName: "provider-tab-content-" + button.index
                    y: (parent.height - height) / 2
                    width: parent.width
                    spacing: 2

                    Item {
                        width: parent.width
                        height: Kirigami.Units.iconSizes.smallMedium

                        ProviderIcon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.smallMedium
                            height: width
                            visible: !button.modelData.overview
                            providerId: button.modelData.id
                        }

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.smallMedium
                            height: width
                            visible: button.modelData.overview
                            source: Qt.resolvedUrl("assets/kodometer-symbolic.svg")
                            isMask: true
                            color: root.overviewAccentColor
                        }
                    }
                }
            }
        }

        QQC2.ScrollBar.horizontal: QQC2.ScrollBar {
            policy: QQC2.ScrollBar.AsNeeded
        }
    }
}
