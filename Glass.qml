// The same see-through card the shell's own widgets have: it follows the transparency and blur from Settings, and the
// opacity set for this widget in the editor.
import QtQuick
import qs
import qs.reusables

Rectangle {
    id: root
    property real strength: 1
    color: Qt.alpha(ThemeBackend.surface0, ThemeBackend.elementOpacity * strength)
    radius: ThemeBackend.borderRadius

    WallpaperBlur {
        z: -1
        anchors.fill: parent
        radius: root.radius
        opacity: root.strength
    }
}
