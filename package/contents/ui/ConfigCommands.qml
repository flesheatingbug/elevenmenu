import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_userCommand: userCmd.text
    property alias cfg_settingsCommand: settingsCmd.text
    property alias cfg_filesCommand: filesCmd.text
    property alias cfg_lockCommand: lockCmd.text
    property alias cfg_sleepCommand: sleepCmd.text
    property alias cfg_logoutCommand: logoutCmd.text
    property alias cfg_restartCommand: restartCmd.text
    property alias cfg_shutdownCommand: shutdownCmd.text

    Kirigami.FormLayout {
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            wrapMode: Text.Wrap
            opacity: 0.8
            text: i18n("Commands run by the footer buttons. Change these to use other apps (e.g. \"thunar\" or \"kitty -e btop\").")
        }
        QQC2.TextField { id: userCmd; Kirigami.FormData.label: i18n("User picture:"); Layout.fillWidth: true }
        QQC2.TextField { id: filesCmd; Kirigami.FormData.label: i18n("File manager:"); Layout.fillWidth: true }
        QQC2.TextField { id: settingsCmd; Kirigami.FormData.label: i18n("Settings:"); Layout.fillWidth: true }
        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Power") }
        QQC2.TextField { id: lockCmd; Kirigami.FormData.label: i18n("Lock:"); Layout.fillWidth: true }
        QQC2.TextField { id: sleepCmd; Kirigami.FormData.label: i18n("Sleep:"); Layout.fillWidth: true }
        QQC2.TextField { id: logoutCmd; Kirigami.FormData.label: i18n("Sign out:"); Layout.fillWidth: true }
        QQC2.TextField { id: restartCmd; Kirigami.FormData.label: i18n("Restart:"); Layout.fillWidth: true }
        QQC2.TextField { id: shutdownCmd; Kirigami.FormData.label: i18n("Shut down:"); Layout.fillWidth: true }
    }
}
