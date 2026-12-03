//@ pragma UseQApplication
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1

import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

import qs.components
import qs.modules
import qs.theme

PanelWindow {
    id: root

    color: "transparent"
    implicitHeight: Theme.moduleHeight + 10

    Launcher {
        id: appLauncher

        function searchApps(query) {
            const normalized = query.toLowerCase().trim();
            const apps = DesktopEntries.applications.values;

            results = normalized === "" ? apps : apps.filter(app => {
                const name = app.name?.toLowerCase() ?? "";
                const genericName = app.genericName?.toLowerCase() ?? "";
                const keywords = app.keywords ?? [];
                return name.includes(normalized) || genericName.includes(normalized) || keywords.some(keyword => (keyword ?? "").toLowerCase().includes(normalized));
            });
            selectedIndex = 0;
        }

        ipcTarget: "app-launcher"
        items: DesktopEntries.applications.values
        launchCallback: function (index) {
            results[index].execute();
            close();
        }
        placeholderText: `Search ${DesktopEntries.applications.values.length} applications...`
        searchCallback: function (query) {
            searchApps(query);
        }

        Connections {
            function onValuesChanged() {
                appLauncher.items = DesktopEntries.applications.values;
                appLauncher.placeholderText = `Search ${DesktopEntries.applications.values.length} applications...`;
                if (appLauncher.visible)
                    appLauncher.searchApps("");
            }

            target: DesktopEntries.applications
        }
    }
    Launcher {
        id: themeLauncher

        property string dotsDir: Quickshell.env("HOME") + "/dev/dots"

        ipcTarget: "theme-launcher"
        launchCallback: function (index) {
            applyTheme.command = ["python", "themer.py", "--config", "theme.conf", "--theme", results[index]];
            applyTheme.running = true;
            close();
        }
        placeholderText: "Select theme..."

        Process {
            id: themeList

            command: ["python", "themer.py", "--config", "theme.conf", "--list"]
            workingDirectory: themeLauncher.dotsDir

            stdout: StdioCollector {
                onStreamFinished: {
                    themeLauncher.items = text.trim().split(/\n/);
                }
            }

            Component.onCompleted: running = true
        }
        Process {
            id: applyTheme

            workingDirectory: themeLauncher.dotsDir
        }
    }
    anchors {
        left: true
        right: true
        top: true
    }
    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter

        Workspaces {}
        Text {
            Layout.leftMargin: 5
            color: Theme.foreground
            elide: Text.ElideLeft
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            font.weight: 600
            text: {
                let ws = Hyprland.focusedWorkspace;
                if (!ws || ws.toplevels.values.length === 0)
                    return "";

                return Hyprland.activeToplevel?.title ?? "";
            }
        }
    }
    RowLayout {
        anchors.centerIn: parent

        Clock {}
        Spotify {}
    }
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter

        Networking {}
        Hardware {}
        Audiosink {}
        Keyboard {}
        Tray {
            window: root
        }
    }
}
