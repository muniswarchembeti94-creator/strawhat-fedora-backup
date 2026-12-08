import QtQuick

// Self-contained: fetches its own data (Open-Meteo). Click refreshes now.
BarButton {
    id: root
    spacing: 6
    visible: root.label !== ""
    onClicked: root.fetch()

    // Empty until a valid reading arrives, so the bar never shows a broken value
    property string label: ""
    property int code: 0
    property bool isDay: true

    readonly property string kind: {
        const c = root.code;
        if (c <= 1) return root.isDay ? "sun" : "moon";
        if (c === 2 || c === 3 || c === 45 || c === 48) return "cloud";
        if ((c >= 51 && c <= 67) || (c >= 80 && c <= 82)) return "rain";
        if ((c >= 71 && c <= 77) || c === 85 || c === 86) return "snow";
        if (c >= 95) return "storm";
        return "cloud";
    }

    function fetch() {
        const fahrenheit = Config.weatherFahrenheit;
        const url = "https://api.open-meteo.com/v1/forecast?latitude=" + Config.weatherLatitude
            + "&longitude=" + Config.weatherLongitude
            + "&current=temperature_2m,weather_code,is_day"
            + (fahrenheit ? "&temperature_unit=fahrenheit" : "");
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== 4) return;
            if (xhr.status !== 200) {
                console.warn("strawhat: weather request failed, status", xhr.status,
                             xhr.responseText.substring(0, 200));
                retry.start();
                return;
            }
            try {
                const cur = JSON.parse(xhr.responseText).current;
                const raw = cur ? cur.temperature_2m : undefined;
                if (typeof raw !== "number" || !isFinite(raw)) {
                    console.warn("strawhat: weather response had no usable temperature:",
                                 xhr.responseText.substring(0, 300));
                    retry.start();
                    return;
                }
                root.code = Number(cur.weather_code);
                root.isDay = cur.is_day !== 0;
                root.label = Math.round(raw) + (fahrenheit ? "°F" : "°C");
            } catch (e) {
                console.warn("strawhat: bad weather response:", e);
                retry.start();
            }
        };
        xhr.open("GET", url);
        xhr.send();
    }

    Timer {
        interval: Config.weatherRefreshMinutes * 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.fetch()
    }
    Timer {
        id: retry
        interval: 120000
        onTriggered: root.fetch()
    }

    Glyph {
        anchors.verticalCenter: parent.verticalCenter
        name: root.kind
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: Theme.text
        font.pixelSize: Theme.fontSize
    }
}
