import QtQuick
import QtQuick.Controls
import QtTest
import "../../applet/config" as Config

TestCase {
    id: test
    name: "DefaultCredentials"
    when: windowShown
    visible: true
    width: 540
    height: 480

    Component {
        id: editor
        Config.ConfigCredentials {
            width: test.width
            providerId: "openai"
            credentialStore: QtObject {
                property bool ready: true
                property var configuredKeys: ["OPENAI_ADMIN_KEY"]
                property int removals: 0
                property bool writable: false
                function saveSecret(key, value) {
                    return writable && key === "OPENAI_ADMIN_KEY" && value === "synthetic"
                }
                function removeSecret(key) {
                    test.compare(key, "OPENAI_ADMIN_KEY")
                    removals++
                    return true
                }
            }
        }
    }

    function test_clearDraftsAndConfirmSharedRemoval() {
        const page = createTemporaryObject(editor, test)
        const store = page.credentialStore
        const edit = findChild(page, "edit-OPENAI_ADMIN_KEY")
        const field = findChild(page, "draft-OPENAI_ADMIN_KEY")
        compare(field.echoMode, TextInput.Password)
        edit.click()
        verify(field.visible)
        field.text = "synthetic"
        field.accepted()
        compare(field.text, "synthetic")
        store.writable = true
        field.accepted()
        compare(field.text, "")
        verify(!field.visible)
        edit.click()
        field.text = "synthetic"
        store.ready = false
        compare(field.text, "")
        verify(!edit.enabled)
        store.ready = true
        edit.click()
        field.text = "synthetic"
        edit.click()
        compare(field.text, "")
        edit.click()
        field.text = "synthetic"
        const remove = findChild(page, "remove-OPENAI_ADMIN_KEY")
        verify(remove)
        remove.click()
        compare(field.text, "")
        compare(store.removals, 0)
        remove.click()
        compare(store.removals, 1)
        verify(!edit.checked)
    }
}
