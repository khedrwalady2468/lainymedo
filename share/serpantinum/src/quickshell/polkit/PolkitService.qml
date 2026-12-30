pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Polkit
import "."

Item {
    id: root

    // Silent-cancel UDisks2 system-disk mount/unmount auth prompts (e.g. the
    // secondary Windows/NTFS drive), so Niri/Serpantinum never pops a password
    // dialog for a hard disk. Other Polkit prompts remain untouched.
    readonly property var ignoredDiskActions: [
        "org.freedesktop.udisks2.filesystem-mount-system",
        "org.freedesktop.udisks2.filesystem-mount-other-seat",
        "org.freedesktop.udisks2.filesystem-unmount-others",
        "org.freedesktop.udisks2.encrypted-unlock-system"
    ]

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: {
            let actionId = agent.flow ? agent.flow.actionId : "";
            if (root.ignoredDiskActions.indexOf(actionId) !== -1) {
                root.isIgnoredRequest = true;
                root._cancelFlow();
                return;
            }
            root.isIgnoredRequest = false;
            root.errorMessage = "";
            root.requestStarted();
        }
    }

    readonly property bool isActive: agent.isActive
    readonly property bool isRegistered: agent.isRegistered
    readonly property var flow: agent.flow
    property string errorMessage: ""
    property bool isIgnoredRequest: false

    signal requestStarted()
    signal requestCancelled()
    signal authenticationFailed()
    signal authenticationSucceeded()

    function submit(response) {
        if (agent.flow && typeof agent.flow.submit === "function") {
            agent.flow.submit(response);
        }
    }

    function _cancelFlow() {
        try {
            if (agent.flow && typeof agent.flow.cancelAuthenticationRequest === "function") {
                agent.flow.cancelAuthenticationRequest();
            }
        } catch (e) {}
    }

    function cancel() {
        root._cancelFlow();
        root.isIgnoredRequest = false;
        root.errorMessage = "";
    }

    Connections {
        target: agent.flow

        function onAuthenticationFailed() {
            if (agent.flow && agent.flow.supplementaryMessage) {
                root.errorMessage = agent.flow.supplementaryMessage;
            } else {
                root.errorMessage = typeof I18n !== "undefined" ? I18n.t("polkit.error_failed") : "Authentication failed. Please try again.";
            }
            root.authenticationFailed();
        }

        function onAuthenticationSucceeded() {
            root.errorMessage = "";
            root.authenticationSucceeded();
        }

        function onAuthenticationRequestCancelled() {
            root.isIgnoredRequest = false;
            root.errorMessage = "";
            root.requestCancelled();
        }

        function onSupplementaryMessageChanged() {
            if (agent.flow && agent.flow.supplementaryIsError && agent.flow.supplementaryMessage) {
                root.errorMessage = agent.flow.supplementaryMessage;
            }
        }
    }
}
