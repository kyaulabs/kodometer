pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root
    required property var credentialStore
    required property string providerId
    readonly property var credentials: ({
                                            openai: [
                                                {
                                                    name: qsTr("Organization Admin key"),
                                                    key: "OPENAI_ADMIN_KEY"
                                                }
                                            ],
                                            deepseek: [
                                                {
                                                    name: qsTr("API key"),
                                                    key: "DEEPSEEK_API_KEY"
                                                }
                                            ],
                                            kimi: [
                                                {
                                                    name: qsTr("API key"),
                                                    key: "KIMI_CODE_API_KEY"
                                                }
                                            ],
                                            openrouter: [
                                                {
                                                    name: qsTr("API key"),
                                                    key: "OPENROUTER_API_KEY"
                                                },
                                                {
                                                    name: qsTr("Management key"),
                                                    key: "OPENROUTER_MANAGEMENT_API_KEY"
                                                }
                                            ],
                                            xai: [
                                                {
                                                    name: qsTr("Management key"),
                                                    key: "XAI_MANAGEMENT_API_KEY"
                                                }
                                            ],
                                            zai: [
                                                {
                                                    name: qsTr("API key"),
                                                    key: "Z_AI_API_KEY"
                                                }
                                            ]
                                        })
    spacing: Kirigami.Units.largeSpacing
    QQC2.Label {
        visible: root.providerId !== "openai"
        text: qsTr("Default · KWallet")
        font.bold: true
    }
    Repeater {
        model: root.credentials[root.providerId] || []
        delegate: ColumnLayout {
            id: row
            required property var modelData
            readonly property bool configured: root.credentialStore.configuredKeys.includes(
                                                   modelData.key)
            property bool removing: false
            Layout.fillWidth: true
            function reset() {
                field.clear()
                edit.checked = false
                removing = false
            }
            onVisibleChanged: if (!visible)
                                  reset()
            Connections {
                target: root.credentialStore
                function onReadyChanged() {
                    if (!root.credentialStore.ready)
                        row.reset()
                }
            }
            RowLayout {
                Layout.fillWidth: true
                QQC2.Label {
                    text: row.modelData.name
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                }
                QQC2.Label {
                    visible: row.configured
                    text: qsTr("In KWallet")
                    font: Kirigami.Theme.smallFont
                }
                QQC2.Button {
                    id: edit
                    objectName: "edit-" + row.modelData.key
                    enabled: root.credentialStore.ready
                    checkable: true
                    text: checked ? qsTr("Cancel") : row.configured ? qsTr("Edit key…") : qsTr(
                                                                          "Add key…")
                    onClicked: {
                        if (checked)
                            field.forceActiveFocus()
                        else
                            row.reset()
                    }
                }
            }
            QQC2.TextField {
                id: field
                Layout.fillWidth: true
                objectName: "draft-" + row.modelData.key
                visible: edit.checked && !row.removing
                enabled: root.credentialStore.ready
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData
                maximumLength: 65536
                placeholderText: qsTr("Enter a new key")
                Accessible.name: row.modelData.name
                onAccepted: if (save.enabled)
                                save.clicked()
            }
            QQC2.Label {
                visible: edit.checked
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: row.removing ? qsTr("Remove this key from KWallet for all widgets?") : qsTr(
                                         "Saved immediately for all widgets. Environment values take precedence.")
                font: Kirigami.Theme.smallFont
            }
            QQC2.Label {
                visible: edit.checked && (root.providerId === "xai" || root.providerId === "zai")
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: root.providerId === "xai" ? qsTr("Default requires XAI_TEAM_ID.") : qsTr(
                                                      "Default uses the environment for region, scope and team settings.")
            }
            RowLayout {
                visible: edit.checked
                QQC2.Button {
                    id: save
                    visible: !row.removing
                    text: row.configured ? qsTr("Replace key") : qsTr("Save key")
                    enabled: root.credentialStore.ready && field.text.length > 0
                    onClicked: {
                        if (root.credentialStore.saveSecret(row.modelData.key, field.text))
                            row.reset()
                    }
                }
                QQC2.Button {
                    objectName: "remove-" + row.modelData.key
                    visible: row.configured
                    text: row.removing ? qsTr("Confirm removal") : qsTr("Remove…")
                    enabled: root.credentialStore.ready
                    onClicked: {
                        field.clear()
                        if (!row.removing)
                            row.removing = true
                        else if (root.credentialStore.removeSecret(row.modelData.key))
                            row.reset()
                    }
                }
            }
        }
    }
}
