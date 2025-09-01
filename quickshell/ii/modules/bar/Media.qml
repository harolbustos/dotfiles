import qs.modules.common
import qs.modules.common.widgets
import qs.services
import qs
import qs.modules.common.functions
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Hyprland

Item {
    id: root
    property bool borderless: Config.options.bar.borderless
    readonly property MprisPlayer activePlayer: MprisController.activePlayer
    readonly property string cleanedTitle: StringUtils.cleanMusicTitle(activePlayer?.trackTitle) || Translation.tr("No media")
    
    // 🎯 FILTRO MÁS ESTRICTO - SOLO SPOTIFY
    function isAllowedPlayer() {
        if (!activePlayer || !activePlayer.identity) return false;
        
        const playerName = activePlayer.identity.toLowerCase();
        console.log("DEBUG - Reproductor detectado:", playerName); // Para debug
        
        // SOLO PERMITIR SPOTIFY por ahora
        return playerName.includes("spotify");
        
        // Descomenta estas líneas después de confirmar que funciona:
        // return playerName.includes("spotify") || 
        //        playerName.includes("youtube music") ||
        //        playerName.includes("youtubemusic");
    }
    
    Layout.fillHeight: true
    implicitWidth: isAllowedPlayer() && activePlayer?.playbackState == MprisPlaybackState.Playing ? 
                   rowLayout.implicitWidth + rowLayout.spacing * 2 : 0
    implicitHeight: Appearance.sizes.barHeight
    
    // 🎯 CONTROL DE VISIBILIDAD MÁS ESTRICTO
    visible: isAllowedPlayer() && activePlayer?.playbackState == MprisPlaybackState.Playing
    opacity: visible ? 1 : 0
    
    Timer {
        running: activePlayer?.playbackState == MprisPlaybackState.Playing && isAllowedPlayer()
        interval: 1000
        repeat: true
        onTriggered: activePlayer.positionChanged()
    }
    
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.MiddleButton | Qt.BackButton | Qt.ForwardButton | Qt.RightButton | Qt.LeftButton
        enabled: isAllowedPlayer()
        onPressed: (event) => {
            if (event.button === Qt.MiddleButton) {
                activePlayer.togglePlaying();
            } else if (event.button === Qt.BackButton) {
                activePlayer.previous();
            } else if (event.button === Qt.ForwardButton || event.button === Qt.RightButton) {
                activePlayer.next();
            } else if (event.button === Qt.LeftButton) {
                Hyprland.dispatch("global quickshell:mediaControlsToggle")
            }
        }
    }
    
    RowLayout { // Real content
        id: rowLayout
        spacing: 4
        anchors.fill: parent
        visible: isAllowedPlayer()
        
        CircularProgress {
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: rowLayout.spacing
            lineWidth: 2
            value: activePlayer?.position / activePlayer?.length
            size: 26
            secondaryColor: Appearance.colors.colSecondaryContainer
            primaryColor: Appearance.m3colors.m3onSecondaryContainer
            enableAnimation: false
            
            MaterialSymbol {
                anchors.centerIn: parent
                fill: 1
                text: activePlayer?.isPlaying ? "pause" : "music_note"
                iconSize: Appearance.font.pixelSize.normal
                color: Appearance.m3colors.m3onSecondaryContainer
            }
        }
        
        StyledText {
            visible: Config.options.bar.verbose
            width: rowLayout.width - (CircularProgress.size + rowLayout.spacing * 2)
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true
            Layout.rightMargin: rowLayout.spacing
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            color: Appearance.colors.colOnLayer1
            text: `${cleanedTitle}${activePlayer?.trackArtist ? ' • ' + activePlayer.trackArtist : ''}`
        }
    }
    
    // 🎯 TRANSICIONES SUAVES
    Behavior on implicitWidth {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }
    
    Behavior on opacity {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }
}
