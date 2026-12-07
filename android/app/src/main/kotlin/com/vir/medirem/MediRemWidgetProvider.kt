package com.vir.medirem

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class MediRemWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val nextLabel = widgetData.getString("medirem_widget_next_label", "All caught up today")
            ?: "All caught up today"
        val title = widgetData.getString("medirem_widget_title", "Your next pill")
            ?: "Your next pill"
        val colorHex = widgetData.getString("medirem_widget_color_hex", "#E6A23C")
            ?: "#E6A23C"
        val doseIds = widgetData.getString("medirem_widget_dose_ids", "") ?: ""
        val hasDose = widgetData.getBoolean("medirem_widget_has_dose", false)
        val personLabel = widgetData.getString("medirem_widget_person_label", "") ?: ""

        val parsedColor = try {
            Color.parseColor(colorHex)
        } catch (_: IllegalArgumentException) {
            Color.parseColor("#E6A23C")
        }

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_medirem).apply {
                setTextViewText(R.id.tv_widget_next, nextLabel)
                setTextViewText(R.id.tv_widget_title, title)
                setInt(R.id.iv_widget_pill, "setColorFilter", parsedColor)

                if (personLabel.isNotEmpty()) {
                    setTextViewText(R.id.tv_widget_person, "· $personLabel")
                    setViewVisibility(R.id.tv_widget_person, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.tv_widget_person, View.GONE)
                }

                // Tapping person badge cycles configured person on the widget itself.
                val cycleIntent = HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("medirem://widget/cycle_person"),
                )
                setOnClickPendingIntent(R.id.tv_widget_person, cycleIntent)

                // Tapping the card opens MediRem.
                val openIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                )
                setOnClickPendingIntent(R.id.widget_root, openIntent)

                if (hasDose && doseIds.isNotEmpty()) {
                    setViewVisibility(R.id.btn_widget_taken, View.VISIBLE)
                    val takeIntent = HomeWidgetBackgroundIntent.getBroadcast(
                        context,
                        Uri.parse("medirem://widget/take?ids=$doseIds"),
                    )
                    setOnClickPendingIntent(R.id.btn_widget_taken, takeIntent)
                } else {
                    setViewVisibility(R.id.btn_widget_taken, View.GONE)
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}

