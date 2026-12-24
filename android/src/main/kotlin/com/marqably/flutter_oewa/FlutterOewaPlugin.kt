package com.marqably.flutter_oewa

import android.content.Context
import android.util.Log
import com.marqably.flutter_oewa.EventHelper.getIOLEventFromString
import de.infonline.lib.IOLEvent
import de.infonline.lib.IOLSession
import de.infonline.lib.IOLSessionPrivacySetting
import de.infonline.lib.IOLSessionType
import de.infonline.lib.iomb.IOLDebug
import de.infonline.lib.iomb.IOLViewEvent as ConsentFreeViewEvent // Both SDKs have an IOLViewEvent.
import de.infonline.lib.iomb.IOMB
import de.infonline.lib.iomb.measurements.Measurement
import de.infonline.lib.iomb.measurements.iombat.IOMBATSetup
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** FlutterOewaPlugin */
class FlutterOewaPlugin internal constructor(
  private val sessionProvider: () -> IOLSession,
  private val setDebugModeEnabledHandler: (Boolean) -> Unit,
  private val isDebugBuild: Boolean,
  /** Starts the session and returns the function that logs a page view (category, comment) to it. */
  private val startConsentFreeSession: (
    offerIdentifier: String,
    baseUrl: String,
  ) -> (String?, String?) -> Unit,
  private val terminateConsentFreeSession: () -> Unit,
) : FlutterPlugin, MethodCallHandler {
  constructor() : this(
    sessionProvider = { IOLSession.getSessionForType(IOLSessionType.OEWA) },
    setDebugModeEnabledHandler = { enable ->
      IOLSession.setDebugModeEnabled(enable)
      IOLDebug.debugMode = enable
    },
    isDebugBuild = BuildConfig.DEBUG,
    startConsentFreeSession = { offerIdentifier, baseUrl ->
      // Keep the argument names: swapped values compile, but the SDK then silently sends nothing.
      val measurement = IOMB.createBlocking(
        IOMBATSetup(baseUrl = baseUrl, offerIdentifier = offerIdentifier),
      );
      { category, comment ->
        measurement.logEvent(
          ConsentFreeViewEvent(ConsentFreeViewEvent.IOLViewEventType.Appeared, category, comment),
        )
      }
    },
    terminateConsentFreeSession = { IOMB.deleteBlocking(Measurement.Type.IOMB_AT) },
  )

  private lateinit var channel: MethodChannel
  private lateinit var applicationContext: Context
  private var logConsentFreePageView: ((String?, String?) -> Unit)? = null

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    attach(flutterPluginBinding.applicationContext, flutterPluginBinding.binaryMessenger)
  }

  internal fun attach(applicationContext: Context, binaryMessenger: BinaryMessenger) {
    this.applicationContext = applicationContext
    channel = MethodChannel(binaryMessenger, "flutter_oewa")
    channel.setMethodCallHandler(this)
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    when (call.method) {
      "initIOLSession" -> {
        val offerIdentifier = call.argument<String>("offerIdentifier")
        val debugMode = (call.argument<Boolean>("debugMode") == true) && isDebugBuild

        if (offerIdentifier != null) {
          result.success(initIOLSession(offerIdentifier, debugMode))
        } else {
          Log.e(TAG, "No offer identifier provided. Cannot start a session without it!")
          result.error(
            ERROR_INVALID_ARGUMENTS,
            "No offer identifier provided. Cannot start a session without it!",
            null,
          )
        }
      }

      "startSession" -> {
        result.success(startSession())
      }

      "terminateSession" -> {
        result.success(terminateSession())
      }

      "sendLoggedEvents" -> {
        result.success(sendLoggedEvents())
      }

      "setDebugModeEnabled" -> {
        val enable = call.argument<Boolean>("enable") ?: false
        result.success(setDebugModeEnabled(enable))
      }

      "logEvent" -> {
        val identifier = call.argument<String>("identifier")
        val state = call.argument<String>("state")
        val category = call.argument<String>("category")
        val comment = call.argument<String>("comment")
        val customParams = call.argument<Map<String?, String?>>("customParams")

        if (identifier != null) {
          result.success(logEvent(identifier, state, category, comment, customParams))
        } else {
          Log.e(TAG, "No event identifier provided. Cannot log an event without it!")
          result.error(
            ERROR_INVALID_ARGUMENTS,
            "No event identifier provided. Cannot log an event without it!",
            null,
          )
        }
      }

      "initConsentFreeSession" -> {
        val offerIdentifier = call.argument<String>("offerIdentifier")
        val baseUrl = call.argument<String>("baseUrl")

        if (offerIdentifier != null && baseUrl != null) {
          logConsentFreePageView = startConsentFreeSession(offerIdentifier, baseUrl)
          result.success("true")
        } else {
          Log.e(TAG, "Missing 'offerIdentifier' or 'baseUrl' argument.")
          result.error(
            ERROR_INVALID_ARGUMENTS,
            "Missing 'offerIdentifier' or 'baseUrl' argument.",
            null,
          )
        }
      }

      "terminateConsentFreeSession" -> {
        logConsentFreePageView = null
        terminateConsentFreeSession()
        result.success("true")
      }

      "logConsentFreePageView" -> {
        val log = logConsentFreePageView
        log?.invoke(call.argument<String>("category"), call.argument<String>("comment"))
        result.success(if (log != null) "true" else "")
      }

      else -> {
        result.notImplemented()
      }
    }
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    detach()
  }

  internal fun detach() {
    channel.setMethodCallHandler(null)
  }

  /* #########################################
     #########################################
                    SDK Methods
     #########################################
     ######################################### */

  /**
   * Initializes the OEWA SDK with the given offer identifier.
   */
  private fun initIOLSession(offerIdentifier: String, debugMode: Boolean): String {
    setDebugModeEnabledHandler(debugMode)

    sessionProvider()
      .initIOLSession(
        applicationContext,
        offerIdentifier,
        debugMode,
        IOLSessionPrivacySetting.LIN,
      )

    return "true"
  }

  /**
   * Starts a session to track and send events to the OEWA server.
   */
  private fun startSession(): String {
    sessionProvider().startSession()
    return "true"
  }

  /**
   * The IOLib controls sending of the measurement data independently and entirely transparently.
   * sendLoggedEvents may be accessed to force sending of the data. The IOLib then attempts to send
   * the measured data immediately or to resend it, as soon as a data connection has been
   * established.
   */
  private fun sendLoggedEvents(): String {
    sessionProvider().sendLoggedEvents()
    return "true"
  }

  /**
   * The measurement library can be put into debug mode. Various outputs in the log flow are
   * generated here (errors, warnings, information, events and requests).
   */
  private fun setDebugModeEnabled(enable: Boolean): String {
    setDebugModeEnabledHandler(enable)
    return "true"
  }

  /**
   * Terminates a session and stops tracking and sending events to the OEWA server.
   */
  private fun terminateSession(): String {
    sessionProvider().terminateSession()
    return "true"
  }

  /**
   * Logs/Tracks a user event.
   * This is the most important method in this package, because this allows us to set up the
   * tracking and analyse user actions.
   */
  private fun logEvent(
    identifier: String,
    state: String?,
    category: String?,
    comment: String?,
    customParams: Map<String?, String?>?,
  ): String {
    val eventInstance: IOLEvent? = getIOLEventFromString(
      "$identifier.$state",
      category,
      comment,
      customParams,
    )

    if (eventInstance != null) {
      sessionProvider().logEvent(eventInstance)
    } else {
      return ""
    }

    return "true"
  }

  private companion object {
    const val TAG = "Flutter OEWA"
    const val ERROR_INVALID_ARGUMENTS = "INVALID_ARGUMENTS"
  }
}
