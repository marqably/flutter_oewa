package com.marqably.flutter_oewa

import android.util.Log
import de.infonline.lib.IOLAdvertisementEvent
import de.infonline.lib.IOLAdvertisementEvent.IOLAdvertisementEventType
import de.infonline.lib.IOLAudioEvent
import de.infonline.lib.IOLAudioEvent.IOLAudioEventType
import de.infonline.lib.IOLBackgroundTaskEvent
import de.infonline.lib.IOLBackgroundTaskEvent.IOLBackgroundTaskEventType
import de.infonline.lib.IOLCustomEvent
import de.infonline.lib.IOLDataEvent
import de.infonline.lib.IOLDataEvent.IOLDataEventType
import de.infonline.lib.IOLDeviceOrientationEvent
import de.infonline.lib.IOLDeviceOrientationEvent.IOLDeviceOrientationEventType
import de.infonline.lib.IOLDocumentEvent
import de.infonline.lib.IOLDocumentEvent.IOLDocumentEventType
import de.infonline.lib.IOLDownloadEvent
import de.infonline.lib.IOLDownloadEvent.IOLDownloadEventType
import de.infonline.lib.IOLEvent
import de.infonline.lib.IOLGameEvent
import de.infonline.lib.IOLGameEvent.IOLGameEventType
import de.infonline.lib.IOLGestureEvent
import de.infonline.lib.IOLGestureEvent.IOLGestureEventType
import de.infonline.lib.IOLHardwareButtonEvent
import de.infonline.lib.IOLHardwareButtonEvent.IOLHardwareButtonEventType
import de.infonline.lib.IOLIAPEvent
import de.infonline.lib.IOLIAPEvent.IOLIAPEventType
import de.infonline.lib.IOLLoginEvent
import de.infonline.lib.IOLLoginEvent.IOLLoginEventType
import de.infonline.lib.IOLOpenAppEvent
import de.infonline.lib.IOLOpenAppEvent.IOLOpenAppEventType
import de.infonline.lib.IOLPushEvent
import de.infonline.lib.IOLPushEvent.IOLPushEventType
import de.infonline.lib.IOLUploadEvent
import de.infonline.lib.IOLUploadEvent.IOLUploadEventType
import de.infonline.lib.IOLVideoEvent
import de.infonline.lib.IOLVideoEvent.IOLVideoEventType
import de.infonline.lib.IOLViewEvent
import de.infonline.lib.IOLViewEvent.IOLViewEventType

/**
 * Based on the EventHelper.java example code from the OEWA SDK Demo by Lars Heinze (20.11.17).
 */
object EventHelper {
    /**
     * Takes a combined identifier + state string (separated by ".") and returns the corresponding IOLEvent instance.
     */
    fun getIOLEventFromString(
        eventname: String,
        category: String?,
        comment: String?,
        customParams: Map<String?, String?>?,
    ): IOLEvent? {
        val eventSplit = eventname.split('.', limit = 2)
        if (eventSplit.size < 2) {
            Log.e("OEWA EventHelper", "invalid event name format (expected '<identifier>.<state>'): $eventname")
            return null
        }
        val eventIdentifier = eventSplit[0]
        val eventState = eventSplit[1]

        when (eventIdentifier) {
            IOLAdvertisementEvent.eventIdentifier ->
                for (type in IOLAdvertisementEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLAdvertisementEvent(type, category, comment, customParams)
                    }
                }
            IOLAudioEvent.eventIdentifier ->
                for (type in IOLAudioEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLAudioEvent(type, category, comment, customParams)
                    }
                }
            IOLBackgroundTaskEvent.eventIdentifier ->
                for (type in IOLBackgroundTaskEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLBackgroundTaskEvent(type, category, comment, customParams)
                    }
                }
            IOLDataEvent.eventIdentifier ->
                for (type in IOLDataEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLDataEvent(type, category, comment, customParams)
                    }
                }
            IOLDeviceOrientationEvent.eventIdentifier ->
                for (type in IOLDeviceOrientationEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLDeviceOrientationEvent(type, category, comment, customParams)
                    }
                }
            IOLDocumentEvent.eventIdentifier ->
                for (type in IOLDocumentEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLDocumentEvent(type, category, comment, customParams)
                    }
                }
            IOLDownloadEvent.eventIdentifier ->
                for (type in IOLDownloadEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLDownloadEvent(type, category, comment, customParams)
                    }
                }
            IOLGameEvent.eventIdentifier ->
                for (type in IOLGameEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLGameEvent(type, category, comment, customParams)
                    }
                }
            IOLGestureEvent.eventIdentifier ->
                for (type in IOLGestureEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLGestureEvent(type, category, comment, customParams)
                    }
                }
            IOLHardwareButtonEvent.eventIdentifier ->
                for (type in IOLHardwareButtonEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLHardwareButtonEvent(type, category, comment, customParams)
                    }
                }
            IOLIAPEvent.eventIdentifier ->
                for (type in IOLIAPEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLIAPEvent(type, category, comment, customParams)
                    }
                }
            IOLLoginEvent.eventIdentifier ->
                for (type in IOLLoginEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLLoginEvent(type, category, comment, customParams)
                    }
                }
            IOLOpenAppEvent.eventIdentifier ->
                for (type in IOLOpenAppEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLOpenAppEvent(type, category, comment, customParams)
                    }
                }
            IOLPushEvent.eventIdentifier ->
                for (type in IOLPushEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLPushEvent(type, category, comment, customParams)
                    }
                }
            IOLUploadEvent.eventIdentifier ->
                for (type in IOLUploadEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLUploadEvent(type, category, comment, customParams)
                    }
                }
            IOLViewEvent.eventIdentifier ->
                for (type in IOLViewEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLViewEvent(type, category, comment, customParams)
                    }
                }
            IOLVideoEvent.eventIdentifier ->
                for (type in IOLVideoEventType.entries) {
                    if (type.state.equals(eventState, ignoreCase = true)) {
                        return IOLVideoEvent(type, category, comment, customParams)
                    }
                }
            IOLCustomEvent.eventIdentifier ->
                return IOLCustomEvent(eventState, category, comment, customParams)

            else ->
                return IOLCustomEvent(eventState, category, comment, customParams)
        }

        Log.e("OEWA EventHelper", "unknown state for identifier: $eventname")
        return null
    }
}
