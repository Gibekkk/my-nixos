// Desktop Templates panel widget.
// Lists the templates from your Nix config (wms/templates, via `desktop-template status --json`)
// and switches with `desktop-template apply`. Settings fixed in home.nix (custom.desktop.*) are
// shown but can't be changed here.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // stable path, updated by every Home Manager generation (wms/switcher/switcher.nix)
    readonly property string tool: "\"$HOME/.local/share/desktop-template/bin/desktop-template\""
    readonly property string statusCmd: tool + " status --json"

    property var status: null
    property bool busy: false
    property string error: ""
    readonly property var eff: status ? status.effective : ({})
    readonly property var declared: status ? status.declared : ({})
    readonly property var activeTemplate: {
        if (!status) return null
        for (const t of status.templates) if (t.active) return t
        return null
    }

    Plasmoid.icon: "preferences-desktop-wallpaper"
    toolTipMainText: "Desktop template"
    toolTipSubText: activeTemplate ? activeTemplate.name : "Click to choose"

    function refresh() { exec.connectSource(statusCmd) }
    function run(args) {
        if (busy) return
        busy = true
        error = ""
        exec.connectSource(tool + " apply " + args)
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === root.statusCmd) {
                try { root.status = JSON.parse(data["stdout"] || "null") }
                catch (e) { root.error = (data["stderr"] || String(e)).trim() }
            } else {
                root.busy = false
                if (data["exit code"] !== 0)
                    root.error = (data["stderr"] || data["stdout"] || "desktop-template failed").trim()
                root.refresh()
            }
        }
    }

    Component.onCompleted: refresh()
    onExpandedChanged: if (expanded) refresh()

    fullRepresentation: PlasmaExtras.Representation {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 28
        Layout.preferredHeight: Math.min(body.implicitHeight + Kirigami.Units.gridUnit * 2, Kirigami.Units.gridUnit * 40)
        collapseMarginsHint: true

        header: PlasmaExtras.PlasmoidHeading {
            RowLayout {
                anchors.fill: parent
                Kirigami.Heading { level: 3; text: "Desktop templates"; Layout.fillWidth: true }
                PlasmaComponents.BusyIndicator { running: root.busy; visible: root.busy
                    Layout.preferredWidth: Kirigami.Units.iconSizes.small; Layout.preferredHeight: Layout.preferredWidth }
            }
        }

        PlasmaComponents.ScrollView {
            anchors.fill: parent
            contentWidth: availableWidth

            ColumnLayout {
                id: body
                width: parent.width
                spacing: Kirigami.Units.smallSpacing

                // ---- templates
                Repeater {
                    model: root.status ? root.status.templates : []
                    delegate: PlasmaComponents.ItemDelegate {
                        id: card
                        required property var modelData
                        Layout.fillWidth: true
                        highlighted: modelData.active
                        enabled: !root.busy && (root.declared.template === null || modelData.active)
                        onClicked: if (!modelData.active) root.run("--template " + modelData.id)

                        contentItem: RowLayout {
                            spacing: Kirigami.Units.largeSpacing
                            Image {
                                source: "file://" + card.modelData.still
                                sourceSize.width: 256
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                                Layout.preferredHeight: Kirigami.Units.gridUnit * 4.5
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                PlasmaComponents.Label {
                                    text: card.modelData.name
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                PlasmaComponents.Label {
                                    text: card.modelData.description
                                    wrapMode: Text.WordWrap
                                    opacity: 0.8
                                    Layout.fillWidth: true
                                }
                                PlasmaComponents.Label {
                                    text: card.modelData.clockNote ? "Clock: " + card.modelData.clockNote : ""
                                    visible: text !== ""
                                    font: Kirigami.Theme.smallFont
                                    wrapMode: Text.WordWrap
                                    opacity: 0.65
                                    Layout.fillWidth: true
                                }
                            }
                            Kirigami.Icon {
                                source: "checkmark"
                                visible: card.modelData.active
                                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                            }
                        }
                    }
                }
                NixNote { setting: "template" }

                Kirigami.Separator { Layout.fillWidth: true; Layout.topMargin: Kirigami.Units.smallSpacing }

                // ---- wallpaper mode and clock
                ChoiceRow {
                    title: "Wallpaper"
                    setting: "wallpaperMode"
                    flag: "--wallpaper-mode"
                    choices: [
                        { id: "power", label: "Follow power", tip: "Video on the performance profile, still image otherwise" },
                        { id: "live", label: "Video", tip: "Always the video" },
                        { id: "static", label: "Still", tip: "Always the first frame" }
                    ]
                }
                NixNote { setting: "wallpaperMode" }
                ChoiceRow {
                    title: "Clock"
                    setting: "clock"
                    flag: "--clock"
                    choices: (root.status ? root.status.clocks : []).map(c => ({
                        id: c,
                        label: c === "rainmeter" ? "Rainmeter" : c === "conky" ? "Conky" : "None",
                        tip: ""
                    }))
                }
                NixNote { setting: "clock" }

                PlasmaComponents.Label {
                    text: "The login screen shows the chosen template from the next login."
                    font: Kirigami.Theme.smallFont
                    opacity: 0.65
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                    Layout.topMargin: Kirigami.Units.smallSpacing
                }
                PlasmaComponents.Label {
                    text: root.error
                    visible: root.error !== ""
                    color: Kirigami.Theme.negativeTextColor
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
        }
    }

    // "Set in home.nix" hint under a setting that Nix fixes
    component NixNote: PlasmaComponents.Label {
        property string setting
        visible: root.declared[setting] !== null && root.declared[setting] !== undefined
        text: "Set by your Nix configuration (custom.desktop." + setting + " in home.nix)"
        font: Kirigami.Theme.smallFont
        opacity: 0.65
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    component ChoiceRow: RowLayout {
        property string title
        property string setting
        property string flag
        property var choices: []
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        PlasmaComponents.Label { text: title; Layout.preferredWidth: Kirigami.Units.gridUnit * 5 }
        Repeater {
            model: choices
            delegate: PlasmaComponents.Button {
                required property var modelData
                text: modelData.label
                checkable: true
                checked: root.eff[setting] === modelData.id
                enabled: !root.busy && root.declared[setting] === null
                QQC2.ToolTip.text: modelData.tip
                QQC2.ToolTip.visible: hovered && modelData.tip !== ""
                onClicked: {
                    checked = Qt.binding(() => root.eff[setting] === modelData.id)
                    if (root.eff[setting] !== modelData.id) root.run(flag + " " + modelData.id)
                }
            }
        }
        Item { Layout.fillWidth: true }
    }
}
