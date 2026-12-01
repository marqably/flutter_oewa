package com.marqably.flutter_oewa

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
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs
import kotlin.test.assertNull

internal class EventHelperTest {
    @Test
    fun getIOLEventFromString_mapsAllPredefinedEventTypes() {
        val params = mapOf<String?, String?>("key" to "value")

        val cases = listOf(
            Triple("${IOLAdvertisementEvent.eventIdentifier}.${IOLAdvertisementEventType.Open.state}", IOLAdvertisementEvent::class.java, IOLAdvertisementEventType.Open.state),
            Triple("${IOLAudioEvent.eventIdentifier}.${IOLAudioEventType.Play.state}", IOLAudioEvent::class.java, IOLAudioEventType.Play.state),
            Triple("${IOLBackgroundTaskEvent.eventIdentifier}.${IOLBackgroundTaskEventType.Start.state}", IOLBackgroundTaskEvent::class.java, IOLBackgroundTaskEventType.Start.state),
            Triple("${IOLDataEvent.eventIdentifier}.${IOLDataEventType.Succeeded.state}", IOLDataEvent::class.java, IOLDataEventType.Succeeded.state),
            Triple("${IOLDeviceOrientationEvent.eventIdentifier}.${IOLDeviceOrientationEventType.Changed.state}", IOLDeviceOrientationEvent::class.java, IOLDeviceOrientationEventType.Changed.state),
            Triple("${IOLDocumentEvent.eventIdentifier}.${IOLDocumentEventType.Open.state}", IOLDocumentEvent::class.java, IOLDocumentEventType.Open.state),
            Triple("${IOLDownloadEvent.eventIdentifier}.${IOLDownloadEventType.Start.state}", IOLDownloadEvent::class.java, IOLDownloadEventType.Start.state),
            Triple("${IOLGameEvent.eventIdentifier}.${IOLGameEventType.Started.state}", IOLGameEvent::class.java, IOLGameEventType.Started.state),
            Triple("${IOLGestureEvent.eventIdentifier}.${IOLGestureEventType.Shake.state}", IOLGestureEvent::class.java, IOLGestureEventType.Shake.state),
            Triple("${IOLHardwareButtonEvent.eventIdentifier}.${IOLHardwareButtonEventType.Pushed.state}", IOLHardwareButtonEvent::class.java, IOLHardwareButtonEventType.Pushed.state),
            Triple("${IOLIAPEvent.eventIdentifier}.${IOLIAPEventType.Finished.state}", IOLIAPEvent::class.java, IOLIAPEventType.Finished.state),
            Triple("${IOLLoginEvent.eventIdentifier}.${IOLLoginEventType.Succeeded.state}", IOLLoginEvent::class.java, IOLLoginEventType.Succeeded.state),
            Triple("${IOLOpenAppEvent.eventIdentifier}.${IOLOpenAppEventType.Maps.state}", IOLOpenAppEvent::class.java, IOLOpenAppEventType.Maps.state),
            Triple("${IOLPushEvent.eventIdentifier}.${IOLPushEventType.Received.state}", IOLPushEvent::class.java, IOLPushEventType.Received.state),
            Triple("${IOLUploadEvent.eventIdentifier}.${IOLUploadEventType.Start.state}", IOLUploadEvent::class.java, IOLUploadEventType.Start.state),
            Triple("${IOLViewEvent.eventIdentifier}.${IOLViewEventType.Appeared.state}", IOLViewEvent::class.java, IOLViewEventType.Appeared.state),
            Triple("${IOLVideoEvent.eventIdentifier}.${IOLVideoEventType.Play.state}", IOLVideoEvent::class.java, IOLVideoEventType.Play.state),
        )

        for ((eventName, expectedClass, expectedState) in cases) {
            val event = EventHelper.getIOLEventFromString(eventName, "cat", "cmt", params)
            assertEquals<Class<*>?>(expectedClass, event?.javaClass, "Unexpected event class for $eventName")
            assertEquals(expectedState, event?.state, "Unexpected state for $eventName")
            assertEquals("cat", event?.category, "Unexpected category for $eventName")
            assertEquals("cmt", event?.comment, "Unexpected comment for $eventName")
        }
    }

    @Test
    fun getIOLEventFromString_matchesStateCaseInsensitively() {
        val event = EventHelper.getIOLEventFromString("view.APPEARED", "news", "home", null)
        assertIs<IOLViewEvent>(event)
        assertEquals(IOLViewEventType.Appeared.state, event.state)
        assertEquals("news", event.category)
        assertEquals("home", event.comment)
    }

    @Test
    fun getIOLEventFromString_createsCustomEventForCustomOrUnknownIdentifier() {
        val explicitCustom = EventHelper.getIOLEventFromString(
            "${IOLCustomEvent.eventIdentifier}.myState.extra",
            "customCat",
            "customComment",
            mapOf("a" to "b"),
        )
        assertIs<IOLCustomEvent>(explicitCustom)
        assertEquals("myState.extra", explicitCustom.state)
        assertEquals("customCat", explicitCustom.category)
        assertEquals("customComment", explicitCustom.comment)

        val unknownIdentifier = EventHelper.getIOLEventFromString(
            "unknownType.someAction",
            "otherCat",
            null,
            null,
        )
        assertIs<IOLCustomEvent>(unknownIdentifier)
        assertEquals("someAction", unknownIdentifier.state)
        assertEquals("otherCat", unknownIdentifier.category)
    }

    @Test
    fun getIOLEventFromString_returnsNullForUnknownStateOnKnownIdentifier() {
        val event = EventHelper.getIOLEventFromString("view.nonExistentState", "cat", null, null)
        assertNull(event)
    }

    @Test
    fun getIOLEventFromString_returnsNullWhenDotSeparatorMissing() {
        val event = EventHelper.getIOLEventFromString("view", "cat", null, null)
        assertNull(event)
    }
}
