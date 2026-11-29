import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_autoCheckUpdates: autoCheck.checked
    property alias cfg_updateCheckHours: hours.value
    property alias cfg_autoInstallUpdates: autoInstall.checked
    property alias cfg_updateMetaUrl: metaUrl.text
    property alias cfg_updatePackageUrl: packageUrl.text

    Updater {
        id: updater
        metaUrl: metaUrl.text
        packageUrl: packageUrl.text
    }

    Kirigami.FormLayout {
        QQC2.Label {
            Kirigami.FormData.label: i18n("Installed version:")
            text: updater.currentVersion
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Check now:")
            QQC2.Button {
                text: i18n("Check for Updates")
                icon.name: "view-refresh"
                enabled: !updater.checking && !updater.installing
                onClicked: updater.check()
            }
            QQC2.Button {
                visible: updater.updateAvailable
                text: i18n("Install %1", updater.latestVersion)
                icon.name: "download"
                enabled: !updater.installing
                onClicked: updater.install()
            }
        }
        QQC2.Label {
            visible: updater.status.length > 0
            text: updater.status
            opacity: 0.8
        }

        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Automatic updates") }
        QQC2.CheckBox {
            id: autoCheck
            text: i18n("Check for updates automatically")
        }
        QQC2.SpinBox {
            id: hours
            Kirigami.FormData.label: i18n("Check every (hours):")
            enabled: autoCheck.checked
            from: 1; to: 168
        }
        QQC2.CheckBox {
            id: autoInstall
            enabled: autoCheck.checked
            text: i18n("Install updates automatically")
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: autoInstall.checked
                  ? i18n("Updates install in the background while the menu is closed, then Plasma restarts (your panel blinks for a second).")
                  : i18n("When an update is found, an Update button appears at the bottom of the menu.")
        }

        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Advanced") }
        QQC2.TextField {
            id: metaUrl
            Kirigami.FormData.label: i18n("Version info URL:")
            Layout.fillWidth: true
        }
        QQC2.TextField {
            id: packageUrl
            Kirigami.FormData.label: i18n("Package URL:")
            Layout.fillWidth: true
        }
    }
}
