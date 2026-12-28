pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import plasma.applet.org.kyaulabs.kodometer as Private

Private.ConfigGeneral {
    id: root
    // ECM places the configuration pages alongside the other compiled components.
    assetsPath: Qt.resolvedUrl("assets/")
    property alias cfg_oauthProfiles: profiles.cfg_oauthProfiles
    property alias cfg_deepseekAccountId: accounts.cfg_deepseekAccountId
    property alias cfg_kimiAccountId: accounts.cfg_kimiAccountId
    property alias cfg_openrouterAccountId: accounts.cfg_openrouterAccountId
    property alias cfg_xaiAccountId: accounts.cfg_xaiAccountId
    property alias cfg_zaiAccountId: accounts.cfg_zaiAccountId

    readonly property bool usesProfiles: ["openai", "claude", "gemini"].includes(providerId)
    readonly property bool usesWallet: !!providerId && (!usesProfiles || providerId === "openai")
    readonly property Private.KWalletCredentialStore wallet: Private.KWalletCredentialStore {}
    property bool opened: false
    onUsesWalletChanged: {
        if (usesWallet && !opened) {
            opened = true
            wallet.open()
        }
    }
    providerContent: [
        Private.ConfigProfiles {
            id: profiles
            Layout.fillWidth: true
            visible: root.usesProfiles
            providerId: root.providerId
        },
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            readonly property bool locked: !root.wallet.ready || (!root.usesProfiles &&
                                                                  !root.wallet.accounts.ready)
            visible: root.usesWallet && !root.wallet.busy && !!text
            text: root.wallet.error || (!root.usesProfiles ? root.wallet.accounts.error : "") || (
                      locked ? qsTr("KWallet is locked.") : "")
            type: Kirigami.MessageType.Error
            actions: [
                Kirigami.Action {
                    text: qsTr("Open / retry KWallet")
                    icon.name: "view-refresh"
                    onTriggered: root.wallet.open()
                }
            ]
        },
        QQC2.BusyIndicator {
            Layout.alignment: Qt.AlignHCenter
            visible: root.usesWallet && root.wallet.busy
            running: visible
        },
        Private.ConfigWalletAccounts {
            id: accounts
            Layout.fillWidth: true
            visible: root.usesWallet && !root.usesProfiles
            providerId: root.providerId
            accountStore: root.wallet.accounts
        },
        Private.ConfigCredentials {
            Layout.fillWidth: true
            visible: root.usesWallet
            providerId: root.providerId
            credentialStore: root.wallet
        }
    ]
}
