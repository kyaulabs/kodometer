pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property string providerId
    required property var accountStore
    property alias cfg_deepseekAccountId: deepseek.selectedId
    property alias cfg_kimiAccountId: kimi.selectedId
    property alias cfg_openrouterAccountId: openrouter.selectedId
    property alias cfg_xaiAccountId: xai.selectedId
    property alias cfg_zaiAccountId: zai.selectedId

    WalletAccountEditor {
        id: deepseek
        visible: root.providerId === providerId
        Layout.fillWidth: true
        accountStore: root.accountStore
        providerId: "deepseek"
        providerName: "DeepSeek"
    }
    WalletAccountEditor {
        id: kimi
        visible: root.providerId === providerId
        Layout.fillWidth: true
        accountStore: root.accountStore
        providerId: "kimi"
        providerName: "Kimi Code"
    }
    WalletAccountEditor {
        id: openrouter
        visible: root.providerId === providerId
        Layout.fillWidth: true
        accountStore: root.accountStore
        providerId: "openrouter"
        providerName: "OpenRouter"
    }
    WalletAccountEditor {
        id: xai
        visible: root.providerId === providerId
        Layout.fillWidth: true
        accountStore: root.accountStore
        providerId: "xai"
        providerName: "xAI"
    }
    WalletAccountEditor {
        id: zai
        visible: root.providerId === providerId
        Layout.fillWidth: true
        accountStore: root.accountStore
        providerId: "zai"
        providerName: "z.ai"
    }
}
