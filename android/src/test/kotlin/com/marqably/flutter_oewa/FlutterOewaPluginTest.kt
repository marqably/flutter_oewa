package com.marqably.flutter_oewa

import android.content.Context
import android.content.ContextWrapper
import de.infonline.lib.IOLEvent
import de.infonline.lib.IOLSession
import de.infonline.lib.IOLSessionPrivacySetting
import de.infonline.lib.IOLSessionType
import de.infonline.lib.IOLViewEvent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.nio.ByteBuffer
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertSame
import kotlin.test.assertTrue

internal class FlutterOewaPluginTest {
    private class FakeBinaryMessenger : BinaryMessenger {
        val handlers = mutableMapOf<String, BinaryMessenger.BinaryMessageHandler?>()

        override fun send(channel: String, message: ByteBuffer?) = Unit

        override fun send(
            channel: String,
            message: ByteBuffer?,
            callback: BinaryMessenger.BinaryReply?,
        ) = Unit

        override fun setMessageHandler(
            channel: String,
            handler: BinaryMessenger.BinaryMessageHandler?,
        ) {
            handlers[channel] = handler
        }
    }

    private class FakeIOLSession : IOLSession() {
        var initContext: Context? = null
        var initOfferIdentifier: String? = null
        var initDebugMode: Boolean? = null
        var initPrivacySetting: IOLSessionPrivacySetting? = null
        var initCallCount = 0
        var startSessionCallCount = 0
        var terminateSessionCallCount = 0
        var sendLoggedEventsCallCount = 0
        val loggedEvents = mutableListOf<IOLEvent>()

        override fun getType(): IOLSessionType = IOLSessionType.OEWA

        override fun initIOLSession(
            offerIdentifier: String,
            debugMode: Boolean,
            privacySetting: IOLSessionPrivacySetting,
        ) {
            initCallCount++
            initOfferIdentifier = offerIdentifier
            initDebugMode = debugMode
            initPrivacySetting = privacySetting
        }

        override fun initIOLSession(
            offerIdentifier: String,
            hybridIdentifier: String?,
            customerData: String?,
            debugMode: Boolean,
            privacySetting: IOLSessionPrivacySetting,
        ) {
            initIOLSession(offerIdentifier, debugMode, privacySetting)
        }

        override fun initIOLSession(
            offerIdentifier: String,
            hybridIdentifier: String?,
            customerData: String?,
            debugMode: Boolean,
            automaticProcess: Boolean,
            privacySetting: IOLSessionPrivacySetting,
        ) {
            initIOLSession(offerIdentifier, debugMode, privacySetting)
        }

        override fun initIOLSession(
            context: Context?,
            offerIdentifier: String,
            debugMode: Boolean,
            privacySetting: IOLSessionPrivacySetting,
        ) {
            initCallCount++
            initContext = context
            initOfferIdentifier = offerIdentifier
            initDebugMode = debugMode
            initPrivacySetting = privacySetting
        }

        override fun initIOLSession(
            context: Context?,
            offerIdentifier: String,
            hybridIdentifier: String?,
            customerData: String?,
            debugMode: Boolean,
            privacySetting: IOLSessionPrivacySetting,
        ) {
            initIOLSession(context, offerIdentifier, debugMode, privacySetting)
        }

        override fun initIOLSession(
            context: Context?,
            offerIdentifier: String,
            hybridIdentifier: String?,
            customerData: String?,
            debugMode: Boolean,
            automaticProcess: Boolean,
            privacySetting: IOLSessionPrivacySetting,
        ) {
            initIOLSession(context, offerIdentifier, debugMode, privacySetting)
        }

        override fun startSession() {
            startSessionCallCount++
        }

        override fun terminateSession() {
            terminateSessionCallCount++
        }

        override fun sendLoggedEvents() {
            sendLoggedEventsCallCount++
        }

        override fun logEvent(event: IOLEvent) {
            loggedEvents.add(event)
        }
    }

    private class RecordingResult : MethodChannel.Result {
        var successValue: Any? = null
        var successCalled = false
        var errorCode: String? = null
        var errorMessage: String? = null
        var errorDetails: Any? = null
        var errorCalled = false
        var notImplementedCalled = false

        override fun success(result: Any?) {
            successCalled = true
            successValue = result
        }

        override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
            errorCalled = true
            this.errorCode = errorCode
            this.errorMessage = errorMessage
            this.errorDetails = errorDetails
        }

        override fun notImplemented() {
            notImplementedCalled = true
        }
    }

    private data class AttachedPlugin(
        val plugin: FlutterOewaPlugin,
        val context: Context,
        val messenger: FakeBinaryMessenger,
    )

    private fun createAttachedPlugin(
        session: FakeIOLSession = FakeIOLSession(),
        isDebugBuild: Boolean = true,
        debugModeCalls: MutableList<Boolean> = mutableListOf(),
    ): AttachedPlugin {
        val context = ContextWrapper(null)
        val messenger = FakeBinaryMessenger()

        val plugin = FlutterOewaPlugin(
            sessionProvider = { session },
            setDebugModeEnabledHandler = { enabled -> debugModeCalls.add(enabled) },
            isDebugBuild = isDebugBuild,
        )
        plugin.attach(context, messenger)
        return AttachedPlugin(plugin, context, messenger)
    }

    @Test
    fun initIOLSession_respectsDebugModeFalseInDebugBuild() {
        val session = FakeIOLSession()
        val debugModeCalls = mutableListOf<Boolean>()
        val attached = createAttachedPlugin(
            session = session,
            isDebugBuild = true,
            debugModeCalls = debugModeCalls,
        )
        val result = RecordingResult()

        attached.plugin.onMethodCall(
            MethodCall("initIOLSession", mapOf("offerIdentifier" to "at_test_offer", "debugMode" to false)),
            result,
        )

        assertTrue(result.successCalled)
        assertEquals("true", result.successValue)
        assertEquals(listOf(false), debugModeCalls)
        assertEquals(1, session.initCallCount)
        assertSame(attached.context, session.initContext)
        assertEquals("at_test_offer", session.initOfferIdentifier)
        assertEquals(false, session.initDebugMode)
        assertEquals(IOLSessionPrivacySetting.LIN, session.initPrivacySetting)
    }

    @Test
    fun initIOLSession_enablesDebugModeWhenRequestedInDebugBuild() {
        val session = FakeIOLSession()
        val debugModeCalls = mutableListOf<Boolean>()
        val attached = createAttachedPlugin(
            session = session,
            isDebugBuild = true,
            debugModeCalls = debugModeCalls,
        )
        val result = RecordingResult()

        attached.plugin.onMethodCall(
            MethodCall("initIOLSession", mapOf("offerIdentifier" to "at_test_offer", "debugMode" to true)),
            result,
        )

        assertTrue(result.successCalled)
        assertEquals("true", result.successValue)
        assertEquals(listOf(true), debugModeCalls)
        assertEquals(true, session.initDebugMode)
    }

    @Test
    fun initIOLSession_forcesDebugModeOffInReleaseBuild() {
        val session = FakeIOLSession()
        val debugModeCalls = mutableListOf<Boolean>()
        val attached = createAttachedPlugin(
            session = session,
            isDebugBuild = false,
            debugModeCalls = debugModeCalls,
        )
        val result = RecordingResult()

        attached.plugin.onMethodCall(
            MethodCall("initIOLSession", mapOf("offerIdentifier" to "at_test_offer", "debugMode" to true)),
            result,
        )

        assertTrue(result.successCalled)
        assertEquals("true", result.successValue)
        assertEquals(listOf(false), debugModeCalls)
        assertEquals(false, session.initDebugMode)
    }

    @Test
    fun initIOLSession_defaultsDebugModeToFalseWhenOmitted() {
        val session = FakeIOLSession()
        val debugModeCalls = mutableListOf<Boolean>()
        val attached = createAttachedPlugin(
            session = session,
            isDebugBuild = true,
            debugModeCalls = debugModeCalls,
        )
        val result = RecordingResult()

        attached.plugin.onMethodCall(
            MethodCall("initIOLSession", mapOf("offerIdentifier" to "at_test_offer")),
            result,
        )

        assertTrue(result.successCalled)
        assertEquals(listOf(false), debugModeCalls)
        assertEquals(false, session.initDebugMode)
    }

    @Test
    fun initIOLSession_returnsErrorWhenOfferIdentifierMissing() {
        val session = FakeIOLSession()
        val debugModeCalls = mutableListOf<Boolean>()
        val attached = createAttachedPlugin(
            session = session,
            isDebugBuild = true,
            debugModeCalls = debugModeCalls,
        )
        val result = RecordingResult()

        attached.plugin.onMethodCall(MethodCall("initIOLSession", mapOf("debugMode" to true)), result)

        assertFalse(result.successCalled)
        assertTrue(result.errorCalled)
        assertEquals("INVALID_ARGUMENTS", result.errorCode)
        assertEquals(0, session.initCallCount)
        assertTrue(debugModeCalls.isEmpty())
    }

    @Test
    fun sessionLifecycleMethods_delegateToIOLSessionAndDetachChannelHandler() {
        val session = FakeIOLSession()
        val attached = createAttachedPlugin(session = session)
        assertNotNull(attached.messenger.handlers["flutter_oewa"])

        val startResult = RecordingResult()
        attached.plugin.onMethodCall(MethodCall("startSession", null), startResult)
        assertEquals("true", startResult.successValue)
        assertEquals(1, session.startSessionCallCount)

        val sendResult = RecordingResult()
        attached.plugin.onMethodCall(MethodCall("sendLoggedEvents", null), sendResult)
        assertEquals("true", sendResult.successValue)
        assertEquals(1, session.sendLoggedEventsCallCount)

        val terminateResult = RecordingResult()
        attached.plugin.onMethodCall(MethodCall("terminateSession", null), terminateResult)
        assertEquals("true", terminateResult.successValue)
        assertEquals(1, session.terminateSessionCallCount)

        attached.plugin.detach()
        assertNull(attached.messenger.handlers["flutter_oewa"])
    }

    @Test
    fun setDebugModeEnabled_togglesSdkDebugFlagViaDefaultConstructor() {
        val plugin = FlutterOewaPlugin()
        val previous = IOLSession.isDebugModeEnabled()
        try {
            val enableResult = RecordingResult()
            plugin.onMethodCall(MethodCall("setDebugModeEnabled", mapOf("enable" to true)), enableResult)
            assertEquals("true", enableResult.successValue)
            assertTrue(IOLSession.isDebugModeEnabled())

            val disableResult = RecordingResult()
            plugin.onMethodCall(MethodCall("setDebugModeEnabled", mapOf("enable" to false)), disableResult)
            assertEquals("true", disableResult.successValue)
            assertFalse(IOLSession.isDebugModeEnabled())

            val defaultResult = RecordingResult()
            plugin.onMethodCall(MethodCall("setDebugModeEnabled", null), defaultResult)
            assertEquals("true", defaultResult.successValue)
            assertFalse(IOLSession.isDebugModeEnabled())
        } finally {
            IOLSession.setDebugModeEnabled(previous)
        }
    }

    @Test
    fun logEvent_logsValidEventAndReturnsTrue() {
        val session = FakeIOLSession()
        val attached = createAttachedPlugin(session = session)
        val result = RecordingResult()

        attached.plugin.onMethodCall(
            MethodCall(
                "logEvent",
                mapOf(
                    "identifier" to "view",
                    "state" to "appeared",
                    "category" to "home",
                    "comment" to "launch",
                    "customParams" to mapOf("k" to "v"),
                ),
            ),
            result,
        )

        assertTrue(result.successCalled)
        assertEquals("true", result.successValue)
        assertEquals(1, session.loggedEvents.size)
        val logged = assertIs<IOLViewEvent>(session.loggedEvents.single())
        assertEquals("appeared", logged.state)
        assertEquals("home", logged.category)
        assertEquals("launch", logged.comment)
    }

    @Test
    fun logEvent_returnsEmptyStringForUnknownState() {
        val session = FakeIOLSession()
        val attached = createAttachedPlugin(session = session)
        val result = RecordingResult()

        attached.plugin.onMethodCall(
            MethodCall(
                "logEvent",
                mapOf("identifier" to "view", "state" to "invalid_state"),
            ),
            result,
        )

        assertTrue(result.successCalled)
        assertEquals("", result.successValue)
        assertTrue(session.loggedEvents.isEmpty())
    }

    @Test
    fun logEvent_returnsErrorWhenIdentifierMissing() {
        val session = FakeIOLSession()
        val attached = createAttachedPlugin(session = session)
        val result = RecordingResult()

        attached.plugin.onMethodCall(
            MethodCall("logEvent", mapOf("state" to "appeared", "category" to "home")),
            result,
        )

        assertFalse(result.successCalled)
        assertTrue(result.errorCalled)
        assertEquals("INVALID_ARGUMENTS", result.errorCode)
        assertNull(result.errorDetails)
        assertTrue(session.loggedEvents.isEmpty())
    }

    @Test
    fun unknownMethod_callsNotImplemented() {
        val attached = createAttachedPlugin()
        val result = RecordingResult()

        attached.plugin.onMethodCall(MethodCall("unknownMethod", null), result)

        assertTrue(result.notImplementedCalled)
        assertFalse(result.successCalled)
        assertFalse(result.errorCalled)
    }
}
