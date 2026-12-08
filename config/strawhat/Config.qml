pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // Weather (Open-Meteo, no API key). Default coordinates: Doha. Change to your city.
    readonly property real weatherLatitude: 25.2854
    readonly property real weatherLongitude: 51.5310
    readonly property bool weatherFahrenheit: false
    readonly property int weatherRefreshMinutes: 30

    readonly property int statsIntervalMs: 3000
    readonly property int cavaBars: 8

    readonly property int titleMaxWidth: 220
    readonly property int mediaTextMaxWidth: 170

    // Tint the Fedora logo gold. false = original icon colours.
    readonly property bool logoTint: true
    readonly property bool autoTheme: true
    readonly property string wallpaperPath: "/home/muniswar/wallpapers/wallhaven-rqyqkj_1920x1080.png"
    readonly property string wallpaperStateFile: ""
    readonly property bool popupGrabFocus: true
    // -1..1. Raise if the tinted logo looks too dark, lower if washed out.
    readonly property real logoBrightness: 0.35
    // Clipboard and bell are visual only until those modules exist
    readonly property bool showPendingIcons: true
    readonly property string layoutMode: "vertical"
}
