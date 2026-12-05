import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    property int ticks: 0

    function check() {
        const now = new Date();
        // keeps dash range
        if (ticks++ % 15 === 0 && !CalendarService._rangeSet)
            CalendarService.loadEvents(new Date(now.getFullYear(), now.getMonth(), now.getDate()), new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1));
        const soon = CalendarService.getEventsForDate(now).filter(event => !event.allDay && event.start && event.start - now > -60000 && event.start - now < 15 * 60000).sort((a, b) => a.start - b.start)[0];
        if (!soon) {
            IslandActivityService.remove(root.pluginId, "next");
            return;
        }
        const minutes = Math.max(0, Math.round((soon.start - now) / 60000));
        IslandActivityService.publish(root.pluginId, "next", {
            title: soon.title,
            icon: "event",
            persistent: true,
            compact: "label",
            stableCompact: "icon",
            value: minutes > 0 ? I18n.tr("in %1 min").arg(minutes) : I18n.tr("now"),
            subtitle: Qt.formatTime(soon.start, "hh:mm"),
            dismissible: true,
            ttl: 20 * 60000
        });
    }

    Timer {
        interval: 60000
        repeat: true
        running: CalendarService.calendarAvailable
        triggeredOnStart: true
        onTriggered: root.check()
    }
}
