import QtQuick
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Settings.Widgets

Item {
    id: root

    property var parentModal: null

    DockSelectionState {
        id: dock
    }

    SettingsPage {
        SettingsDeferred {
            when: dock.hasConfig

            SettingsCard {
                width: parent.width
                iconName: "display_settings"
                title: I18n.tr("Displays")
                settingKey: "dockDisplays"
                tags: ["dock", "display", "monitor", "screen"]

                SettingsDisplayPicker {
                    displayPreferences: dock.screenPreferences
                    emptyMeansAll: false
                    preferencesHandler: preferences => dock.setOption("screenPreferences", preferences)
                }

                SettingsToggleRow {
                    text: I18n.tr("Show on last display")
                    checked: dock.config?.showOnLastDisplay ?? true
                    onToggled: checked => dock.setOption("showOnLastDisplay", checked)
                }
            }
        }

        SettingsDeferred {
            when: dock.hasConfig

            SettingsCard {
                width: parent.width
                iconName: "view_compact"
                title: I18n.tr("Layout")
                settingKey: "dockLayout"
                tags: ["dock", "layout", "compact", "taskbar", "alignment"]

                SettingsButtonGroupRow {
                    resetStore: dock
                    resetKeys: ["mode"]
                    text: I18n.tr("Style")
                    model: [I18n.tr("Compact", "adjective, dock style option, also notification compact mode toggle"), I18n.tr("Taskbar", "dock style option, alternative to compact")]
                    currentIndex: dock.config?.mode === "taskbar" ? 1 : 0
                    onSelectionChanged: (index, selected) => {
                        if (!selected)
                            return;
                        dock.setOption("mode", index === 1 ? "taskbar" : "compact");
                    }
                }

                SettingsButtonGroupRow {
                    resetStore: dock
                    resetKeys: ["taskbarAlign"]
                    readonly property var alignments: ["start", "center", "end"]

                    text: I18n.tr("Alignment", "row label, where taskbar dock items align")
                    enabled: dock.config?.mode === "taskbar"
                    model: dock.isVertical ? [I18n.tr("Top"), I18n.tr("Center", "noun, taskbar dock alignment option between start and end"), I18n.tr("Bottom")] : [I18n.tr("Left"), I18n.tr("Center"), I18n.tr("Right")]
                    currentIndex: Math.max(0, alignments.indexOf(dock.config?.taskbarAlign ?? "center"))
                    onSelectionChanged: (index, selected) => {
                        if (!selected)
                            return;
                        dock.setOption("taskbarAlign", alignments[index]);
                    }
                }
            }
        }

        SettingsDeferred {
            when: dock.hasConfig && dock.config.enabled

            SettingsCard {
                width: parent.width
                iconName: "visibility_off"
                title: I18n.tr("Visibility")
                settingKey: "dockAutoHideCard"
                tags: ["dock", "autohide", "hide", "hover"]

                SettingsToggleRow {
                    settingKey: "dockAutoHide"
                    tags: ["dock", "autohide", "hide", "hover"]
                    text: I18n.tr("Auto-hide")
                    checked: dock.config?.autoHide ?? false
                    onToggled: checked => {
                        if (checked && dock.config.smartAutoHide)
                            dock.setOption("smartAutoHide", false);
                        dock.setOption("autoHide", checked);
                    }
                }

                SettingsToggleRow {
                    settingKey: "dockSmartAutoHide"
                    tags: ["dock", "smart", "autohide", "windows", "overlap", "intelligent", "floating"]
                    text: I18n.tr("Smart auto-hide")
                    description: I18n.tr("Hides only while a window overlaps the dock", "dock smart auto-hide toggle description")
                    visible: CompositorService.supportsSmartDock
                    checked: dock.config?.smartAutoHide ?? false
                    onToggled: checked => {
                        if (checked && dock.config.autoHide)
                            dock.setOption("autoHide", false);
                        dock.setOption("smartAutoHide", checked);
                    }
                }

                SettingsSliderRow {
                    settingKey: "dockHideDelay"
                    tags: ["dock", "autohide", "hide", "delay"]
                    resetStore: dock
                    resetKeys: ["hideDelay"]
                    visible: (dock.config?.autoHide ?? false) || (dock.config?.smartAutoHide ?? false)
                    text: I18n.tr("Hide delay", "dock setting: time before an auto-hidden dock hides after the pointer leaves")
                    value: dock.config?.hideDelay ?? 250
                    minimum: 0
                    maximum: 3000
                    step: 50
                    unit: "ms"
                    onSliderValueChanged: value => dock.setOption("hideDelay", value)
                }

                SettingsSliderRow {
                    settingKey: "dockRevealDwell"
                    tags: ["dock", "autohide", "reveal", "rest", "dwell", "accidental", "edge"]
                    resetStore: dock
                    resetKeys: ["revealDwell"]
                    visible: (dock.config?.autoHide ?? false) || (dock.config?.smartAutoHide ?? false)
                    text: I18n.tr("Rest to reveal", "dock setting: how long the pointer must rest at the edge before the dock shows")
                    description: I18n.tr("Quick passes along the edge restart the wait. 0 shows the dock on touch", "dock rest to reveal slider description")
                    value: dock.config?.revealDwell ?? 0
                    minimum: 0
                    maximum: 1000
                    step: 50
                    unit: "ms"
                    onSliderValueChanged: value => dock.setOption("revealDwell", value)
                }

                SettingsSliderRow {
                    settingKey: "dockRevealPush"
                    tags: ["dock", "autohide", "reveal", "push", "edge", "pressure"]
                    resetStore: dock
                    resetKeys: ["revealPush"]
                    visible: ((dock.config?.autoHide ?? false) || (dock.config?.smartAutoHide ?? false)) && (dock.config?.revealDwell ?? 0) > 0
                    text: I18n.tr("Push to reveal", "dock setting: show the dock when the mouse keeps pushing against the screen edge")
                    description: I18n.tr("Keep moving the mouse into the edge to show the dock. Higher values need less push", "dock push to reveal slider description")
                    value: dock.config?.revealPush ?? 0
                    minimum: 0
                    maximum: 100
                    step: 5
                    unit: "%"
                    onSliderValueChanged: value => dock.setOption("revealPush", value)
                }

                SettingsSliderRow {
                    settingKey: "dockRevealApproach"
                    tags: ["dock", "autohide", "reveal", "approach", "speed", "fast", "edge"]
                    resetStore: dock
                    resetKeys: ["revealApproach"]
                    visible: ((dock.config?.autoHide ?? false) || (dock.config?.smartAutoHide ?? false)) && (dock.config?.revealDwell ?? 0) > 0
                    text: I18n.tr("Open on fast approach", "dock setting: show the dock at once when the pointer moves quickly toward the edge")
                    description: I18n.tr("Higher values also accept slower approaches. Needs a reveal strip taller than 1 px", "dock fast approach slider description")
                    value: dock.config?.revealApproach ?? 0
                    minimum: 0
                    maximum: 100
                    step: 5
                    unit: "%"
                    onSliderValueChanged: value => dock.setOption("revealApproach", value)
                }

                SettingsSliderRow {
                    settingKey: "dockRevealStrip"
                    tags: ["dock", "autohide", "reveal", "edge", "trigger", "strip"]
                    resetStore: dock
                    resetKeys: ["revealStrip"]
                    visible: (dock.config?.autoHide ?? false) || (dock.config?.smartAutoHide ?? false)
                    text: I18n.tr("Reveal strip", "dock setting: thickness of the screen-edge area that shows a hidden dock")
                    description: I18n.tr("Taller strips detect fast approaches, but block clicks on windows underneath", "dock reveal strip slider description")
                    value: dock.config?.revealStrip ?? 1
                    minimum: 1
                    maximum: 48
                    step: 1
                    unit: "px"
                    onSliderValueChanged: value => dock.setOption("revealStrip", value)
                }
            }
        }

        SettingsDeferred {
            when: dock.hasConfig

            SettingsCard {
                width: parent.width
                iconName: "mouse"
                title: I18n.tr("Mouse behavior", "dock mouse settings card title")
                settingKey: "dockMouseBehavior"
                tags: ["dock", "mouse", "middle-click", "close", "launch", "instance"]

                SettingsSliderRow {
                    settingKey: "dockHoverReach"
                    tags: ["dock", "mouse", "hover", "reach", "trigger", "area"]
                    resetStore: dock
                    resetKeys: ["hoverReach"]
                    text: I18n.tr("Hover reach", "dock setting: extra area above each icon that still counts as hovering it")
                    value: dock.config?.hoverReach ?? 0
                    minimum: 0
                    maximum: 48
                    step: 2
                    unit: "px"
                    onSliderValueChanged: value => dock.setOption("hoverReach", value)
                }

                SettingsButtonGroupRow {
                    settingKey: "dockMiddleClickAction"
                    tags: ["dock", "middle-click", "close", "launch", "instance"]
                    resetStore: dock
                    resetKeys: ["middleClickAction"]
                    text: I18n.tr("Middle-click action", "dock middle-click behavior setting")
                    values: ["close", "launch"]
                    model: [I18n.tr("Close Window", "dock middle-click action option"), I18n.tr("Launch new instance", "dock middle-click action option")]
                    value: dock.config?.middleClickAction ?? "close"
                    fallbackValue: "close"
                    onValueSelected: value => dock.setOption("middleClickAction", value)
                }
            }
        }

        SettingsDeferred {
            when: dock.hasConfig && dock.config.enabled

            SettingsCard {
                width: parent.width
                iconName: "edit"
                title: I18n.tr("Edit mode")
                settingKey: "dockEditMode"
                tags: ["dock", "edit", "widgets", "right-click", "arrange"]

                SettingsRow {
                    title: I18n.tr("Arrange dock items", "dock settings row title for entering dock edit mode")
                    subtitle: I18n.tr("Enter edit mode on the dock to rearrange or remove items", "dock settings row description for the edit mode button")

                    DButton {
                        text: I18n.tr("Edit widgets")
                        iconName: "edit"
                        buttonHeight: Theme.buttonHeightS
                        onClicked: BarWidgetService.dockEditRequested(dock.selectedDockId)
                    }
                }

                SettingsToggleRow {
                    settingKey: "dockShowEditWidgetsInContextMenu"
                    resetStore: dock
                    resetKeys: ["showEditWidgetsInContextMenu"]
                    tags: ["dock", "edit", "widgets", "context", "menu"]
                    text: I18n.tr("Show Edit widgets in app context menu", "dock setting to show or hide the Edit widgets action in an app's context menu")
                    checked: dock.config?.showEditWidgetsInContextMenu ?? true
                    onToggled: checked => dock.setOption("showEditWidgetsInContextMenu", checked)
                }

                SettingsToggleRow {
                    settingKey: "dockEditOnRightClick"
                    tags: ["dock", "edit", "right-click", "context"]
                    text: I18n.tr("Right-click empty space to edit")
                    checked: dock.config?.editOnRightClick ?? false
                    onToggled: checked => dock.setOption("editOnRightClick", checked)
                }
            }
        }
    }
}
