package tools.prayer.app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.CalendarContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tools.prayer.app/calendar")
            .setMethodCallHandler { call, result ->
                if (call.method != "newEvent") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                // The calendar app's own "new event" screen: the person saves it
                // there, so no calendar permission is needed
                // (lib/services/device_calendar.dart).
                val intent = Intent(Intent.ACTION_INSERT, CalendarContract.Events.CONTENT_URI)
                    .putExtra(CalendarContract.Events.TITLE, call.argument<String>("title"))
                    .putExtra(CalendarContract.Events.DESCRIPTION, call.argument<String>("notes"))
                    .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, call.argument<Number>("start")!!.toLong())
                    .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, call.argument<Number>("end")!!.toLong())
                    .putExtra(CalendarContract.Events.EVENT_TIMEZONE, call.argument<String>("timezone"))
                call.argument<String>("rule")?.let { intent.putExtra(CalendarContract.Events.RRULE, it) }
                try {
                    startActivity(intent)
                    result.success(true)
                } catch (_: ActivityNotFoundException) {
                    result.success(false)
                }
            }
    }
}
