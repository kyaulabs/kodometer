pragma ComponentBehavior: Bound

import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: qsTr("Kodometer")
        icon: "configure"
        source: "ConfigSettings.qml"
    }
}
