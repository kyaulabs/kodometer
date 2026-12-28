pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import plasma.applet.org.kyaulabs.kodometer as Private

ColumnLayout {
    id: root
    property string providerId
    property alias cfg_oauthProfiles: profiles.configuration
    Private.OAuthProfiles {
        id: profiles
        objectName: "oauthProfileEditor"
    }
    ProfileEditor {
        visible: root.providerId === providerId
        Layout.fillWidth: true
        profileModel: profiles
        providerId: "openai"
        providerName: "OpenAI"
    }
    ProfileEditor {
        visible: root.providerId === providerId
        Layout.fillWidth: true
        profileModel: profiles
        providerId: "claude"
        providerName: "Claude"
    }
    ProfileEditor {
        visible: root.providerId === providerId
        Layout.fillWidth: true
        profileModel: profiles
        providerId: "gemini"
        providerName: "Gemini"
    }
    Kirigami.InlineMessage {
        Layout.fillWidth: true
        visible: profiles.error.length > 0
        text: profiles.error
        type: Kirigami.MessageType.Error
    }
}
