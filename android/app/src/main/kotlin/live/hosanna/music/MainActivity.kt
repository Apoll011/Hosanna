package live.hosanna.music

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import org.json.JSONObject
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "live.hosanna.music/widgets")
            .setMethodCallHandler { call, result ->
                if (call.method != "update") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val json = call.arguments as? String
                if (json == null) {
                    result.error("invalid_data", "Widget data is missing", null)
                    return@setMethodCallHandler
                }
                getSharedPreferences("hosanna_widgets", Context.MODE_PRIVATE)
                    .edit().putString("snapshot", json).apply()
                HosannaWidgetProvider.refreshAll(this)
                result.success(null)
            }
    }
}

abstract class HosannaWidgetProvider : android.appwidget.AppWidgetProvider() {
    abstract val kind: String

    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray
    ) {
        ids.forEach { manager.updateAppWidget(it, views(context, kind)) }
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            listOf(
                RecentSongsWidget::class.java,
                FavoriteSongsWidget::class.java,
                NextServiceWidget::class.java,
                MetronomeWidget::class.java,
                StageToolsWidget::class.java
            ).forEach { provider ->
                val component = ComponentName(context, provider)
                manager.getAppWidgetIds(component).forEach { id ->
                    manager.updateAppWidget(id, views(context, providerKind(provider)))
                }
            }
        }

        private fun providerKind(provider: Class<*>): String = when (provider) {
            RecentSongsWidget::class.java -> "recent"
            FavoriteSongsWidget::class.java -> "favorites"
            NextServiceWidget::class.java -> "service"
            MetronomeWidget::class.java -> "metronome"
            else -> "tools"
        }

        private fun views(context: Context, kind: String): RemoteViews {
            val remote = RemoteViews(context.packageName, R.layout.hosanna_widget)
            val data = runCatching {
                JSONObject(
                    context.getSharedPreferences("hosanna_widgets", Context.MODE_PRIVATE)
                        .getString("snapshot", "{}") ?: "{}"
                )
            }.getOrDefault(JSONObject())
            val title = when (kind) {
                "recent" -> context.getString(R.string.widget_recent_title)
                "favorites" -> context.getString(R.string.widget_favorites_title)
                "service" -> context.getString(R.string.widget_service_title)
                "metronome" -> context.getString(R.string.widget_metronome_title)
                else -> context.getString(R.string.widget_tools_title)
            }
            remote.setTextViewText(R.id.widget_title, title)
            for (index in 0..2) {
                val rowId = listOf(R.id.widget_row_1, R.id.widget_row_2, R.id.widget_row_3)[index]
                val entry = when (kind) {
                    "recent", "favorites" -> {
                        val list = data.optJSONArray(kind)
                        if (list != null && index < list.length()) list.optJSONObject(index) else null
                    }
                    "service" -> if (index == 0) data.optJSONObject("service") else null
                    "metronome" -> if (index == 0) {
                        JSONObject().put(
                            "title",
                            context.getString(R.string.widget_metronome_action)
                        )
                    } else null
                    else -> listOf(
                        context.getString(R.string.widget_tool_metronome),
                        context.getString(R.string.widget_tool_tuner),
                        context.getString(R.string.widget_tool_circle)
                    ).getOrNull(index)?.let { JSONObject().put("title", it) }
                }
                val label = when {
                    entry == null && index == 0 && kind == "service" ->
                        context.getString(R.string.widget_no_service)
                    entry == null -> ""
                    kind == "service" -> {
                        val date = entry.optString("date")
                        "${entry.optString("name")}${if (date.isNotEmpty()) "\n$date" else ""}"
                    }
                    else -> entry.optString("title")
                }
                remote.setTextViewText(rowId, label)
                remote.setViewVisibility(rowId, if (label.isEmpty()) android.view.View.GONE else android.view.View.VISIBLE)
                val uri = when (kind) {
                    "service" -> "hosanna://services/next"
                    "metronome" -> listOf("hosanna://metronome", "hosanna://tuner", "hosanna://circle-of-fifths")[index]
                    "tools" -> listOf("hosanna://metronome", "hosanna://tuner", "hosanna://circle-of-fifths")[index]
                    else -> if (entry == null) "hosanna://songs" else "hosanna://songs/${entry.optString("id")}"
                }
                remote.setOnClickPendingIntent(
                    rowId,
                    android.app.PendingIntent.getActivity(
                        context,
                        (kind.hashCode() * 31) + index,
                        Intent(Intent.ACTION_VIEW, Uri.parse(uri), context, MainActivity::class.java),
                        android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
                    )
                )
            }
            return remote
        }
    }
}

class RecentSongsWidget : HosannaWidgetProvider() { override val kind = "recent" }
class FavoriteSongsWidget : HosannaWidgetProvider() { override val kind = "favorites" }
class NextServiceWidget : HosannaWidgetProvider() { override val kind = "service" }
class MetronomeWidget : HosannaWidgetProvider() { override val kind = "metronome" }
class StageToolsWidget : HosannaWidgetProvider() { override val kind = "tools" }
