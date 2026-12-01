import Foundation
import INFOnlineLibrary

enum EventHelper {
  /// Tries to find the best matching predefined `IOLEvent` from the event name string.
  /// The event name string is expected to be `eventIdentifier + "." + eventState` (e.g., `"view.appeared"`).
  ///
  /// If no predefined event type matches, returns an `IOLCustomEvent`.
  static func getIOLEventFromString(
    eventname: String,
    category: String?,
    comment: String?,
    customParams: [String: String]?
  ) -> IOLEvent {
    switch eventname {
    case "advertisement.open":
      return IOLAdvertisementEvent(type: .open, category: category, comment: comment, parameter: customParams)
    case "advertisement.close":
      return IOLAdvertisementEvent(type: .close, category: category, comment: comment, parameter: customParams)

    case "audio.play":
      return IOLAudioEvent(type: .play, category: category, comment: comment, parameter: customParams)
    case "audio.pause":
      return IOLAudioEvent(type: .pause, category: category, comment: comment, parameter: customParams)
    case "audio.stop":
      return IOLAudioEvent(type: .stop, category: category, comment: comment, parameter: customParams)
    case "audio.next":
      return IOLAudioEvent(type: .next, category: category, comment: comment, parameter: customParams)
    case "audio.previous":
      return IOLAudioEvent(type: .previous, category: category, comment: comment, parameter: customParams)
    case "audio.replay":
      return IOLAudioEvent(type: .replay, category: category, comment: comment, parameter: customParams)
    case "audio.seekBack":
      return IOLAudioEvent(type: .seekBack, category: category, comment: comment, parameter: customParams)
    case "audio.seekForward":
      return IOLAudioEvent(type: .seekForward, category: category, comment: comment, parameter: customParams)

    case "background_task.start":
      return IOLBackgroundTaskEvent(type: .start, category: category, comment: comment, parameter: customParams)
    case "background_task.end":
      return IOLBackgroundTaskEvent(type: .end, category: category, comment: comment, parameter: customParams)

    case "data.cancelled":
      return IOLDataEvent(type: .cancelled, category: category, comment: comment, parameter: customParams)
    case "data.refresh":
      return IOLDataEvent(type: .refresh, category: category, comment: comment, parameter: customParams)
    case "data.succeeded":
      return IOLDataEvent(type: .succeeded, category: category, comment: comment, parameter: customParams)
    case "data.failed":
      return IOLDataEvent(type: .failed, category: category, comment: comment, parameter: customParams)

    case "device_orientation.changed":
      return IOLDeviceOrientationEvent(category: category, comment: comment, parameter: customParams)

    case "document.open":
      return IOLDocumentEvent(type: .open, category: category, comment: comment, parameter: customParams)
    case "document.edit":
      return IOLDocumentEvent(type: .edit, category: category, comment: comment, parameter: customParams)
    case "document.close":
      return IOLDocumentEvent(type: .close, category: category, comment: comment, parameter: customParams)

    case "download.cancelled":
      return IOLDownloadEvent(type: .cancelled, category: category, comment: comment, parameter: customParams)
    case "download.start":
      return IOLDownloadEvent(type: .start, category: category, comment: comment, parameter: customParams)
    case "download.succeeded":
      return IOLDownloadEvent(type: .succeeded, category: category, comment: comment, parameter: customParams)
    case "download.failed":
      return IOLDownloadEvent(type: .failed, category: category, comment: comment, parameter: customParams)

    case "game.action":
      return IOLGameEvent(type: .action, category: category, comment: comment, parameter: customParams)
    case "game.started":
      return IOLGameEvent(type: .started, category: category, comment: comment, parameter: customParams)
    case "game.finished":
      return IOLGameEvent(type: .finished, category: category, comment: comment, parameter: customParams)
    case "game.won":
      return IOLGameEvent(type: .won, category: category, comment: comment, parameter: customParams)
    case "game.lost":
      return IOLGameEvent(type: .lost, category: category, comment: comment, parameter: customParams)
    case "game.highscore":
      return IOLGameEvent(type: .newHighscore, category: category, comment: comment, parameter: customParams)
    case "game.achievement":
      return IOLGameEvent(type: .newAchievement, category: category, comment: comment, parameter: customParams)

    case "gesture.shake":
      return IOLGestureEvent(category: category, comment: comment, parameter: customParams)

    case "hardware_button.pushed":
      return IOLHardwareButtonEvent(category: category, comment: comment, parameter: customParams)

    case "iap.started":
      return IOLIAPEvent(type: .started, category: category, comment: comment, parameter: customParams)
    case "iap.finished":
      return IOLIAPEvent(type: .finished, category: category, comment: comment, parameter: customParams)
    case "iap.cancelled":
      return IOLIAPEvent(type: .cancelled, category: category, comment: comment, parameter: customParams)

    case "login.succeeded":
      return IOLLoginEvent(type: .succeeded, category: category, comment: comment, parameter: customParams)
    case "login.failed":
      return IOLLoginEvent(type: .failed, category: category, comment: comment, parameter: customParams)
    case "login.logout":
      return IOLLoginEvent(type: .logout, category: category, comment: comment, parameter: customParams)

    case "open_app.maps":
      return IOLOpenAppEvent(type: .maps, category: category, comment: comment, parameter: customParams)
    case "open_app.other":
      return IOLOpenAppEvent(type: .other, category: category, comment: comment, parameter: customParams)

    case "push.received":
      return IOLPushEvent(category: category, comment: comment, parameter: customParams)

    case "upload.cancelled":
      return IOLUploadEvent(type: .cancelled, category: category, comment: comment, parameter: customParams)
    case "upload.start":
      return IOLUploadEvent(type: .start, category: category, comment: comment, parameter: customParams)
    case "upload.succeeded":
      return IOLUploadEvent(type: .succeeded, category: category, comment: comment, parameter: customParams)
    case "upload.failed":
      return IOLUploadEvent(type: .failed, category: category, comment: comment, parameter: customParams)

    case "video.play":
      return IOLVideoEvent(type: .play, category: category, comment: comment, parameter: customParams)
    case "video.pause":
      return IOLVideoEvent(type: .pause, category: category, comment: comment, parameter: customParams)
    case "video.stop":
      return IOLVideoEvent(type: .stop, category: category, comment: comment, parameter: customParams)
    case "video.next":
      return IOLVideoEvent(type: .next, category: category, comment: comment, parameter: customParams)
    case "video.previous":
      return IOLVideoEvent(type: .previous, category: category, comment: comment, parameter: customParams)
    case "video.replay":
      return IOLVideoEvent(type: .replay, category: category, comment: comment, parameter: customParams)
    case "video.seekBack":
      return IOLVideoEvent(type: .seekBack, category: category, comment: comment, parameter: customParams)
    case "video.seekForward":
      return IOLVideoEvent(type: .seekForward, category: category, comment: comment, parameter: customParams)

    case "view.appeared":
      return IOLViewEvent(type: .appeared, category: category, comment: comment, parameter: customParams)
    case "view.refreshed":
      return IOLViewEvent(type: .refreshed, category: category, comment: comment, parameter: customParams)
    case "view.disappeared":
      return IOLViewEvent(type: .disappeared, category: category, comment: comment, parameter: customParams)

    default:
      return IOLCustomEvent(name: eventname, category: category, comment: comment, parameter: customParams)
    }
  }
}
