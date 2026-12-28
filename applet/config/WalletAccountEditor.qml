pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root

    required property var accountStore
    required property string providerId
    required property string providerName
    property string selectedId: ""
    property string operation: ""
    property string targetId: ""
    readonly property var targetEntry: entries.find(entry => entry.id === targetId)
    function begin(action, id) {
        clearCredentials()
        name.clear()
        targetId = id
        operation = action
    }
    function dismiss() {
        operation = ""
        targetId = ""
        if (name)
            name.clear()
        clearCredentials()
    }
    readonly property bool pairedKeys: providerId === "openrouter"
    readonly property bool teamAccount: providerId === "xai"
    readonly property bool regionalAccount: providerId === "zai"
    readonly property bool completeCredentials: secret.text.length > 0 && (!teamAccount
                                                                           || team.text.length > 0)
                                                && (!regionalAccount || (region.currentIndex >= 0
                                                                         && usageScope.currentIndex
                                                                         >= 0 && (usageScope.currentIndex
                                                                                  === 0 || (
                                                                                      organization.text.length
                                                                                      > 0 && project.text.length
                                                                                      > 0))))
    readonly property var zaiOptions: {
        if (!regionalAccount)
            return {}
        const options = {
            region: region.currentIndex === 1 ? "bigmodel-cn" : "global",
            scope: usageScope.currentIndex === 1 ? "team" : "personal"
        }
        if (usageScope.currentIndex === 1) {
            options.organizationId = organization.text.trim()
            options.projectId = project.text.trim()
        }
        return options
    }
    readonly property var entries: accountStore.providers[providerId] || []
    readonly property bool available: entries.some(entry => entry.id === root.selectedId)
    readonly property var choices: {
        const items = [
                  {
                      id: "",
                      name: qsTr("Default")
                  }
              ].concat(root.entries)
        if (root.selectedId.length > 0 && !root.available)
            items.push({
                           id: root.selectedId,
                           name: qsTr("Selected account unavailable")
                       })
        return items
    }

    function clearCredentials() {
        if (secret)
            secret.clear()
        if (management)
            management.clear()
        if (team)
            team.clear()
        if (region)
            region.currentIndex = -1
        if (usageScope)
            usageScope.currentIndex = -1
        if (organization)
            organization.clear()
        if (project)
            project.clear()
    }

    onSelectedIdChanged: dismiss()
    onVisibleChanged: if (!visible)
                          dismiss()

    Connections {
        target: root.accountStore
        function onChanged() {
            if (!root.accountStore.ready || (root.targetId && !root.targetEntry))
                root.dismiss()
        }
    }

    QQC2.Label {
        text: qsTr("This widget")
        font.bold: true
    }

    QQC2.ComboBox {
        id: selector
        objectName: root.providerId + "-wallet-selector"
        Layout.fillWidth: true
        model: root.choices
        textRole: "name"
        valueRole: "id"
        currentIndex: root.choices.findIndex(entry => entry.id === root.selectedId)
        Accessible.name: qsTr("%1 account").arg(root.providerName)
        onActivated: root.selectedId = currentValue
        // Preserve native ComboBox text painting; only popup labels need a plain-text override.
        delegate: QQC2.ItemDelegate {
            id: choice
            required property var modelData
            required property int index
            width: selector.width
            text: modelData.name
            highlighted: selector.highlightedIndex === index
            contentItem: QQC2.Label {
                text: choice.text
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }
        }
    }

    QQC2.Label {
        text: qsTr("Apply selects the account for this widget only.")
        font: Kirigami.Theme.smallFont
        Layout.fillWidth: true
        wrapMode: Text.Wrap
    }
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.largeSpacing
        QQC2.Label {
            text: qsTr("KWallet accounts")
            font.bold: true
            Layout.fillWidth: true
            wrapMode: Text.Wrap
        }
        QQC2.Button {
            objectName: root.providerId + "-wallet-new"
            text: qsTr("Add account…")
            icon.name: "list-add"
            enabled: root.accountStore.ready && !root.operation
            onClicked: root.begin("add", "")
        }
    }
    Repeater {
        model: root.entries
        delegate: RowLayout {
            id: account
            required property var modelData
            Layout.fillWidth: true
            QQC2.Label {
                Layout.fillWidth: true
                text: account.modelData.name
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }
            QQC2.Button {
                objectName: root.providerId + "-wallet-edit-" + account.modelData.id
                text: root.pairedKeys ? qsTr("Edit keys…") : qsTr("Edit…")
                enabled: root.accountStore.ready && !root.operation
                onClicked: root.begin("replace", account.modelData.id)
            }
            QQC2.ToolButton {
                objectName: root.providerId + "-wallet-delete-" + account.modelData.id
                text: qsTr("Remove %1…").arg(account.modelData.name)
                display: QQC2.AbstractButton.IconOnly
                icon.name: "edit-delete"
                enabled: root.accountStore.ready && !root.operation
                onClicked: root.begin("remove", account.modelData.id)
            }
        }
    }
    QQC2.Frame {
        Layout.fillWidth: true
        visible: !!root.operation
        contentItem: ColumnLayout {
            QQC2.Label {
                text: root.operation === "remove" ? qsTr(
                                                        "Remove %1 from KWallet? Widgets using this account will stop refreshing %2.").arg(
                                                        root.targetEntry?.name || "").arg(
                                                        root.providerName) : root.operation
                                                    === "replace" ? qsTr("Edit %1").arg(
                                                                        root.targetEntry?.name
                                                                        || "") : qsTr("New account")
                textFormat: Text.PlainText
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                font.bold: true
            }
            ColumnLayout {
                Layout.fillWidth: true
                visible: root.operation !== "remove"
                QQC2.TextField {
                    id: name
                    visible: root.operation === "add"
                    objectName: root.providerId + "-wallet-name"
                    Layout.fillWidth: true
                    enabled: root.accountStore.ready
                    maximumLength: 64
                    placeholderText: qsTr("Name for a new account")
                    Accessible.name: qsTr("New %1 account name").arg(root.providerName)
                }

                QQC2.TextField {
                    id: secret
                    objectName: root.providerId + "-wallet-key"
                    Layout.fillWidth: true
                    enabled: root.accountStore.ready
                    maximumLength: 65536
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                    placeholderText: root.teamAccount ? qsTr("Enter an xAI Management API key") :
                                                        qsTr("Enter a new or replacement API key")
                    Accessible.name: root.teamAccount ? qsTr("xAI Management API key") : qsTr(
                                                            "%1 API key").arg(root.providerName)
                }

                QQC2.TextField {
                    id: management
                    objectName: root.providerId + "-wallet-management-key"
                    Layout.fillWidth: true
                    visible: root.pairedKeys
                    enabled: root.accountStore.ready
                    maximumLength: 65536
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                    placeholderText: qsTr("Optional Management API key for Activity")
                    Accessible.name: qsTr("OpenRouter Management API key")
                }

                QQC2.Label {
                    Layout.fillWidth: true
                    visible: root.pairedKeys
                    wrapMode: Text.WordWrap
                    text: qsTr("Leave Management blank to disable Activity.")
                }

                QQC2.TextField {
                    id: team
                    objectName: root.providerId + "-wallet-team"
                    Layout.fillWidth: true
                    visible: root.teamAccount
                    enabled: root.accountStore.ready
                    maximumLength: 256
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                    placeholderText: qsTr("Team ID")
                    Accessible.name: qsTr("xAI team ID")
                }

                QQC2.ComboBox {
                    id: region
                    objectName: root.providerId + "-wallet-region"
                    Layout.fillWidth: true
                    visible: root.regionalAccount
                    enabled: root.accountStore.ready
                    model: [qsTr("Global"), qsTr("BigModel CN")]
                    currentIndex: -1
                    displayText: currentIndex < 0 ? qsTr("Choose z.ai region") : currentText
                    Accessible.name: qsTr("z.ai region")
                }

                QQC2.ComboBox {
                    id: usageScope
                    objectName: root.providerId + "-wallet-scope"
                    Layout.fillWidth: true
                    visible: root.regionalAccount
                    enabled: root.accountStore.ready
                    model: [qsTr("Personal"), qsTr("Team")]
                    currentIndex: -1
                    displayText: currentIndex < 0 ? qsTr("Choose z.ai usage scope") : currentText
                    Accessible.name: qsTr("z.ai usage scope")
                    onActivated: {
                        organization.clear()
                        project.clear()
                    }
                }

                QQC2.TextField {
                    id: organization
                    objectName: root.providerId + "-wallet-organization"
                    Layout.fillWidth: true
                    visible: root.regionalAccount && usageScope.currentIndex === 1
                    enabled: root.accountStore.ready
                    maximumLength: 256
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                    placeholderText: qsTr("Organization ID")
                    Accessible.name: qsTr("z.ai organization ID")
                }

                QQC2.TextField {
                    id: project
                    objectName: root.providerId + "-wallet-project"
                    Layout.fillWidth: true
                    visible: root.regionalAccount && usageScope.currentIndex === 1
                    enabled: root.accountStore.ready
                    maximumLength: 256
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                    placeholderText: qsTr("Project ID")
                    Accessible.name: qsTr("z.ai project ID")
                }
            }
            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("Changes affect all widgets immediately.")
                font: Kirigami.Theme.smallFont
            }

            Flow {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: Kirigami.Units.smallSpacing

                QQC2.Button {
                    objectName: root.providerId + "-wallet-add"
                    text: qsTr("Add account")
                    visible: root.operation === "add"
                    enabled: root.accountStore.ready && name.text.length > 0
                             && root.completeCredentials
                    onClicked: {
                        const id = root.accountStore.addAccount(root.providerId, name.text,
                                                                secret.text, management.text,
                                                                team.text, root.zaiOptions)
                        if (id.length > 0) {
                            root.selectedId = id
                            root.dismiss()
                        }
                    }
                }
                QQC2.Button {
                    objectName: root.providerId + "-wallet-replace"
                    text: root.regionalAccount ? qsTr("Replace key and settings") :
                                                 root.teamAccount ? qsTr("Replace key and team") :
                                                                    root.pairedKeys ? qsTr(
                                                                                          "Replace keys") :
                                                                                      qsTr("Replace key")
                    visible: root.operation === "replace"
                    enabled: root.accountStore.ready && !!root.targetEntry
                             && root.completeCredentials
                    onClicked: {
                        if (root.accountStore.replaceAccount(root.providerId, root.targetId,
                                                             secret.text, management.text, team.text,
                                                             root.zaiOptions))
                            root.dismiss()
                    }
                }
                QQC2.Button {
                    objectName: root.providerId + "-wallet-remove"
                    text: qsTr("Remove account")
                    visible: root.operation === "remove"
                    enabled: root.accountStore.ready && !!root.targetEntry
                    onClicked: {
                        if (root.accountStore.removeAccount(root.providerId, root.targetId))
                            root.dismiss()
                    }
                }
                QQC2.Button {
                    text: qsTr("Cancel")
                    onClicked: root.dismiss()
                }
            }
        }
    }
}
