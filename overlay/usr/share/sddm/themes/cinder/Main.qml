import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0b0c0e"

    readonly property string serifFont: config.fontFamily || "Noto Serif"
    readonly property string uiFont: config.uiFontFamily || "Noto Sans"
    readonly property color copper: config.accentCopper || "#b87b52"
    readonly property color amber: config.accentAmber || "#d9822b"
    readonly property color bone: config.textBone || "#dcd4c6"
    readonly property color muted: config.textMuted || "#8c857b"

    property string errorMessage: ""
    property bool loggingIn: false

    // Background image matching the final static splash frame (darkened for legibility)
    Image {
        id: bgImage
        anchors.fill: parent
        source: config.background || "background.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
    }

    // Subtle top/bottom obsidian vignette (no QtGraphicalEffects needed on Qt6)
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#a608090b" }
            GradientStop { position: 0.35; color: "#4d0b0c0e" }
            GradientStop { position: 0.65; color: "#590b0c0e" }
            GradientStop { position: 1.0; color: "#cc07080a" }
        }
    }

    // Minimal clock in top-right
    Column {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 36
        anchors.rightMargin: 48
        spacing: 4

        Text {
            id: clockTime
            anchors.right: parent.right
            color: bone
            font.family: serifFont
            font.pixelSize: 28
            font.letterSpacing: 3
            opacity: 0.9
            text: Qt.formatTime(new Date(), "HH:mm")
        }

        Text {
            id: clockDate
            anchors.right: parent.right
            color: muted
            font.family: serifFont
            font.pixelSize: 12
            font.letterSpacing: 2.5
            text: Qt.formatDate(new Date(), "dddd, MMM d").toUpperCase()
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                var now = new Date()
                clockTime.text = Qt.formatTime(now, "HH:mm")
                clockDate.text = Qt.formatDate(now, "dddd, MMM d").toUpperCase()
            }
        }
    }

    // Centered minimal login panel
    Rectangle {
        id: loginPanel
        anchors.centerIn: parent
        width: 400
        implicitHeight: contentColumn.implicitHeight + 64
        color: config.panelBg || "#b80b0c0e"
        border.color: config.panelBorder || "#599a6544"
        border.width: 1
        radius: 2

        ColumnLayout {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.margins: 36
            spacing: 16

            // Wordmark
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: config.titleText || "CINDER OS"
                color: bone
                font.family: serifFont
                font.pixelSize: 24
                font.letterSpacing: 7
                font.weight: Font.Normal
            }

            // Thin copper hairline divider
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                Layout.topMargin: 2
                Layout.bottomMargin: 6
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.25; color: "#669a6544" }
                    GradientStop { position: 0.5; color: "#ccB87b52" }
                    GradientStop { position: 0.75; color: "#669a6544" }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            // Username label + field
            Text {
                text: "USER"
                color: muted
                font.family: serifFont
                font.pixelSize: 11
                font.letterSpacing: 3
            }

            TextField {
                id: userField
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                text: userModel.lastUser
                placeholderText: "Username"
                placeholderTextColor: "#66dcd4c6"
                color: bone
                font.family: uiFont
                font.pixelSize: 14
                leftPadding: 12
                rightPadding: 12
                selectByMouse: true

                background: Rectangle {
                    color: "#80121418"
                    border.width: 1
                    border.color: userField.activeFocus ? copper : "#409a6544"
                    radius: 2
                }

                Keys.onReturnPressed: passwordField.forceActiveFocus()
                Keys.onEnterPressed: passwordField.forceActiveFocus()
            }

            // Password label + field
            Text {
                Layout.topMargin: 4
                text: "PASSPHRASE"
                color: muted
                font.family: serifFont
                font.pixelSize: 11
                font.letterSpacing: 3
            }

            TextField {
                id: passwordField
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                echoMode: TextInput.Password
                placeholderText: "Enter password"
                placeholderTextColor: "#66dcd4c6"
                color: bone
                font.family: uiFont
                font.pixelSize: 14
                leftPadding: 12
                rightPadding: 12
                selectByMouse: true

                background: Rectangle {
                    color: "#80121418"
                    border.width: 1
                    border.color: passwordField.activeFocus ? amber : "#409a6544"
                    radius: 2
                }

                Keys.onReturnPressed: submitLogin()
                Keys.onEnterPressed: submitLogin()
            }

            // Error feedback
            Text {
                Layout.fillWidth: true
                visible: errorMessage.length > 0
                text: errorMessage
                color: amber
                font.family: uiFont
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            // Sign-in button
            Button {
                id: loginButton
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                Layout.topMargin: 6
                enabled: !loggingIn
                onClicked: submitLogin()

                contentItem: Text {
                    text: loggingIn ? "ENTERING..." : "SIGN IN"
                    color: loginButton.hovered ? "#0b0c0e" : bone
                    font.family: serifFont
                    font.pixelSize: 13
                    font.letterSpacing: 4
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: loginButton.hovered ? copper : "#26b87b52"
                    border.width: 1
                    border.color: loginButton.hovered ? amber : copper
                    radius: 2
                }
            }
        }
    }

    // Minimal bottom bar: session selector + power actions
    RowLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 40
        anchors.rightMargin: 40
        anchors.bottomMargin: 28
        spacing: 20

        RowLayout {
            spacing: 10

            Text {
                text: "SESSION"
                color: muted
                font.family: serifFont
                font.pixelSize: 11
                font.letterSpacing: 2.5
            }

            ComboBox {
                id: sessionBox
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                implicitWidth: 210
                implicitHeight: 32

                contentItem: Text {
                    leftPadding: 10
                    rightPadding: 24
                    text: sessionBox.displayText
                    color: bone
                    font.family: uiFont
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    color: "#99121418"
                    border.width: 1
                    border.color: sessionBox.activeFocus || sessionBox.hovered ? copper : "#409a6544"
                    radius: 2
                }

                popup: Popup {
                    y: -height - 4
                    width: sessionBox.width
                    implicitHeight: contentItem.implicitHeight + 2
                    padding: 1

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: sessionBox.popup.visible ? sessionBox.delegateModel : null
                        currentIndex: sessionBox.highlightedIndex
                    }

                    background: Rectangle {
                        color: "#e6121418"
                        border.color: "#669a6544"
                        border.width: 1
                        radius: 2
                    }
                }

                delegate: ItemDelegate {
                    width: sessionBox.width - 2
                    height: 32
                    highlighted: sessionBox.highlightedIndex === index

                    contentItem: Text {
                        text: model.name
                        color: highlighted ? amber : bone
                        font.family: uiFont
                        font.pixelSize: 12
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }

                    background: Rectangle {
                        color: highlighted ? "#33b87b52" : "transparent"
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Minimal power actions
        RowLayout {
            spacing: 18

            Text {
                visible: sddm.canSuspend
                text: "SUSPEND"
                color: suspendArea.containsMouse ? amber : muted
                font.family: serifFont
                font.pixelSize: 11
                font.letterSpacing: 2.5
                MouseArea {
                    id: suspendArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.suspend()
                }
            }

            Text {
                visible: sddm.canReboot
                text: "REBOOT"
                color: rebootArea.containsMouse ? amber : muted
                font.family: serifFont
                font.pixelSize: 11
                font.letterSpacing: 2.5
                MouseArea {
                    id: rebootArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                }
            }

            Text {
                visible: sddm.canPowerOff
                text: "SHUT DOWN"
                color: powerArea.containsMouse ? amber : muted
                font.family: serifFont
                font.pixelSize: 11
                font.letterSpacing: 2.5
                MouseArea {
                    id: powerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                }
            }
        }
    }

    function submitLogin() {
        if (loggingIn) return
        errorMessage = ""
        loggingIn = true
        var chosenUser = userField.text.trim()
        var chosenSession = sessionBox.currentIndex >= 0 ? sessionBox.currentIndex : 0
        sddm.login(chosenUser, passwordField.text, chosenSession)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            loggingIn = false
            passwordField.text = ""
            errorMessage = "Authentication failed."
            passwordField.forceActiveFocus()
        }
        function onLoginSucceeded() {
            loggingIn = false
            errorMessage = ""
        }
    }

    Component.onCompleted: {
        if (userField.text.length > 0) {
            passwordField.forceActiveFocus()
        } else {
            userField.forceActiveFocus()
        }
    }
}
