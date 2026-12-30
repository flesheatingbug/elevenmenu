import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

// Checks GitHub for a newer Eleven Menu and installs it with kpackagetool6.
Item {
    id: up

    // The installed version, straight from metadata.json
    readonly property string currentVersion: Plasmoid.metaData.version

    property string metaUrl: ""
    property string packageUrl: ""
    property string latestVersion: ""
    property string status: ""
    property bool checking: false
    property bool installing: false
    readonly property bool updateAvailable: latestVersion.length > 0 && compare(latestVersion, currentVersion) > 0

    signal checked(bool ok)

    function compare(a, b) {
        const pa = String(a).split(".").map(n => parseInt(n) || 0)
        const pb = String(b).split(".").map(n => parseInt(n) || 0)
        for (let i = 0; i < Math.max(pa.length, pb.length); ++i) {
            const d = (pa[i] || 0) - (pb[i] || 0)
            if (d !== 0)
                return d > 0 ? 1 : -1
        }
        return 0
    }

    function check() {
        if (checking || !metaUrl)
            return
        checking = true
        status = i18n("Checking for updates…")
        const x = new XMLHttpRequest()
        x.onreadystatechange = function () {
            if (x.readyState !== XMLHttpRequest.DONE)
                return
            checking = false
            let ok = false
            if (x.status === 200) {
                try {
                    latestVersion = JSON.parse(x.responseText).KPlugin.Version
                    ok = true
                    status = updateAvailable ? i18n("Version %1 is available (you have %2)", latestVersion, currentVersion)
                                             : i18n("You're up to date (%1)", currentVersion)
                } catch (e) {
                    status = i18n("Couldn't read the version information")
                }
            } else {
                status = i18n("Couldn't reach GitHub to check for updates")
            }
            up.checked(ok)
        }
        x.open("GET", metaUrl + (metaUrl.indexOf("?") < 0 ? "?" : "&") + "t=" + Date.now())
        x.send()
    }

    function shellQuote(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'"
    }

    function install() {
        if (installing || !packageUrl)
            return
        installing = true
        status = i18n("Downloading and installing…")
        const cmd = "f=$(mktemp --suffix=.plasmoid) && "
            + "curl -fsSL " + shellQuote(packageUrl) + " -o \"$f\" && "
            + "kpackagetool6 -t Plasma/Applet -u \"$f\"; rc=$?; rm -f \"$f\"; "
            + "if [ $rc -eq 0 ]; then rm -rf \"$HOME/.cache/plasmashell/qmlcache\"; "
            + "(sleep 1; systemctl --user restart plasma-plasmashell) >/dev/null 2>&1 & fi; exit $rc"
        exec.connectSource(cmd)
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            disconnectSource(sourceName)
            up.installing = false
            if (data["exit code"] === 0) {
                up.status = i18n("Updated. Restarting Plasma…")
            } else {
                const err = String(data["stderr"] || "").trim().split("\n").pop()
                up.status = i18n("Update failed: %1", err || i18n("unknown error"))
            }
        }
    }
}
