import Quickshell

import qs.components

Pill {
    text: Qt.formatDateTime(clock.date, "hh:mm • ddd, MMM d")

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
