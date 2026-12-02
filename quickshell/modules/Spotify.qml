import QtQuick
import Quickshell
import Quickshell.Services.Mpris

import qs.components

Pill {
    id: root

    readonly property var spotify: Mpris.players.values.find(p => p.isPlaying && p.identity == "Spotify") ?? null

    icon: "music_note"
    text: {
        if (!root.spotify || !root.spotify?.trackArtist)
            return "";

        return `${root.spotify.trackArtist} — ${root.spotify.trackTitle}`;
    }
    visible: root.text !== ""
}
