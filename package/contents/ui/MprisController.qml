import QtQuick

import org.kde.plasma.private.mpris as Mpris

Item {
    id: mprisRoot

    readonly property string track: currentPlayer?.track ?? ""
    readonly property string artist: currentPlayer?.artist ?? ""
    readonly property string album: currentPlayer?.album ?? ""
    readonly property string albumArt: currentPlayer?.artUrl ?? ""
    readonly property string identity: currentPlayer?.identity ?? ""
    readonly property string appIcon: currentPlayer?.iconName ?? ""
    readonly property double position: currentPlayer?.position ?? 0
    readonly property double playbackRate: currentPlayer?.rate ?? ""
    readonly property bool canControl: currentPlayer?.canControl ?? false
    readonly property bool canGoPrevious: currentPlayer?.canGoPrevious ?? false
    readonly property bool canGoNext: currentPlayer?.canGoNext ?? false
    readonly property bool canPlay: currentPlayer?.canPlay ?? false
    readonly property bool canPause: currentPlayer?.canPause ?? false
    readonly property bool canStop: currentPlayer?.canStop ?? false
    readonly property int playbackStatus: currentPlayer?.playbackStatus ?? 0
    readonly property bool canRaise: currentPlayer?.canRaise ?? false
    readonly property bool canQuit: currentPlayer?.canQuit ?? false
    readonly property int shuffle: currentPlayer?.shuffle ?? 0
    readonly property int loopStatus: currentPlayer?.loopStatus ?? 0
    readonly property real volume: currentPlayer?.volume ?? 0.0
    readonly property bool isPlaying: mprisRoot.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool isMuted: volume == 0.0
    readonly property bool mediaPlayerOpen: identity != ""

    property real prevVolume: 0.3
    property alias mpris2Model: mpris2Model
    property alias currentIndex: mpris2Model.currentIndex
    property alias currentPlayer: mpris2Model.currentPlayer

    function previous() {
        currentPlayer.Previous();
    }
    function next() {
        currentPlayer.Next();
    }
    function play() {
        currentPlayer.Play();
    }
    function pause() {
        currentPlayer.Pause();
    }
    function togglePlaying() {
        if (mprisRoot.isPlaying) {
             currentPlayer.Pause();
        } else {
            currentPlayer.Play();
        }
    }
    function stop() {
        currentPlayer.Stop();
    }
    function quit() {
        currentPlayer.Quit();
    }
    function raise() {
        currentPlayer.Raise();
    }
    function toggleMute() {
        if (!mprisRoot.isMuted) {
            mprisRoot.prevVolume = mprisRoot.currentPlayer.volume;
            mprisRoot.currentPlayer.volume = 0.0;
        } else {
            mprisRoot.currentPlayer.volume = mprisRoot.prevVolume;
        }
    }
    function setVolume(volume: real) {
        // only change when it actually changes
        if (volume > mprisRoot.currentPlayer.volume) {
            mprisRoot.currentPlayer.volume = volume;
        }

        if (volume < mprisRoot.currentPlayer.volume) {
            mprisRoot.currentPlayer.volume = volume;
        }
    }
    function refreshPosition() {
        if (mprisRoot.currentPlayer) {
            mprisRoot.currentPlayer.updatePosition();
        }
    }

    Mpris.Mpris2Model {
        id: mpris2Model
    }
}
