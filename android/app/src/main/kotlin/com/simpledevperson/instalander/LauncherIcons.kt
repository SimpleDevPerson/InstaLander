package com.simpledevperson.instalander

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log

internal object LauncherIcons {
    fun request(context: Context, style: String) = controller(context).request(style)

    fun onBackground(context: Context) {
        try {
            controller(context).onBackground()
        } catch (error: Exception) {
            // The request stays saved and will be retried on the next exit.
            Log.w("InstaLanderIcons", "Unable to apply pending launcher icon", error)
        }
    }

    private fun controller(context: Context) = LauncherIconController(object : LauncherIconController.Backend {
        private val preferences = context.getSharedPreferences("launcher_icon", Context.MODE_PRIVATE)
        private val manager = context.packageManager

        override fun requestedAlias(): String? = preferences.getString("requested_alias", null)

        override fun saveRequest(alias: String) {
            // commit(), not apply(): survive an OEM activity/process restart.
            check(preferences.edit().putString("requested_alias", alias).commit())
        }

        override fun isEnabled(alias: String): Boolean = when (manager.getComponentEnabledSetting(component(alias))) {
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> alias == "WhiteIconAlias"
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            else -> false
        }

        override fun apply(changes: List<LauncherIconController.Change>) {
            if (Build.VERSION.SDK_INT >= 33) {
                manager.setComponentEnabledSettings(changes.map { change ->
                    PackageManager.ComponentEnabledSetting(component(change.alias), state(change.enabled), PackageManager.DONT_KILL_APP)
                })
            } else {
                for (change in changes) manager.setComponentEnabledSetting(
                    component(change.alias), state(change.enabled), PackageManager.DONT_KILL_APP,
                )
            }
        }

        private fun component(alias: String) = ComponentName(context, "${context.packageName}.$alias")
        private fun state(enabled: Boolean) = if (enabled)
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
    })
}
