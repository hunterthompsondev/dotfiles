pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // All wallpaper paths found in $XDG_PICTURES_DIR/wallpapers
    property var wallpapers: []
    // Highlighted but NOT yet applied
    property string pending: ""
    // Last wallpaper applied this session
    property string current: ""
    // Screen the picker is shown on (null = closed)
    property var modalScreen: null
    readonly property bool open: modalScreen !== null

    function setCommand(path) {
        return ["awww", "img", path, "--transition-type", "fade"]
    }

    function fileUrl(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/")
    }

    function baseName(path) {
        return path.split("/").pop()
    }

    function openOn(screen) {
        pending = ""
        refresh()
        modalScreen = screen
    }

    function close() {
        modalScreen = null
    }

    function refresh() {
        if (!listProc.running)
            listProc.running = true
    }

    // Picks a random wallpaper and highlights it. Does NOT apply it.
    function random() {
        if (wallpapers.length === 0)
            return
        var candidates = wallpapers.filter(function (w) {
            return w !== pending && w !== current
        })
        if (candidates.length === 0)
            candidates = wallpapers
        pending = candidates[Math.floor(Math.random() * candidates.length)]
    }

    function apply(path) {
        if (!path)
            return
        current = path
        setProc.command = setCommand(path)
        setProc.running = true
        close()
    }

    Process {
        id: listProc
        command: ["bash", "-c",
            "dir=\"$(xdg-user-dir PICTURES 2>/dev/null || echo \"$HOME/Pictures\")/wallpapers\"; " +
            "find -L \"$dir\" -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' \\) | sort"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.wallpapers = this.text.split("\n").filter(function (l) {
                    return l.length > 0
                })
            }
        }
    }

    Process {
        id: setProc
    }
}
