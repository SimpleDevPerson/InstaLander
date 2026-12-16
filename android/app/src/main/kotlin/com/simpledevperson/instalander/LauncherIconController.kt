package com.simpledevperson.instalander

/** Durable requests are applied only after the foreground activity is hidden. */
internal class LauncherIconController(private val backend: Backend) {
    interface Backend {
        fun requestedAlias(): String?
        fun saveRequest(alias: String)
        fun isEnabled(alias: String): Boolean
        fun apply(changes: List<Change>)
    }

    data class Change(val alias: String, val enabled: Boolean)

    fun request(style: String) {
        val alias = when (style) {
            "white", "original" -> "WhiteIconAlias"
            "glowDark", "dark" -> "GlowDarkIconAlias"
            else -> throw IllegalArgumentException("Unknown app icon option")
        }
        backend.saveRequest(alias)
    }

    fun onBackground() {
        val selected = backend.requestedAlias() ?: return
        require(selected == "WhiteIconAlias" || selected == "GlowDarkIconAlias")
        // Enable the replacement first on platforms without a batch API.
        val ordered = listOf(selected) + aliases.filter { it != selected }
        val changes = ordered.mapNotNull { alias ->
            val enabled = alias == selected
            if (backend.isEnabled(alias) == enabled) null else Change(alias, enabled)
        }
        if (changes.isEmpty()) return
        backend.apply(changes)
        check(aliases.all { backend.isEnabled(it) == (it == selected) }) {
            "Launcher icon state was not applied"
        }
        // Keep the durable request so a later background transition can repair
        // interrupted updates or component states changed by a restore.
    }

    companion object {
        val aliases = listOf("OriginalIconAlias", "DarkIconAlias", "WhiteIconAlias", "GlowDarkIconAlias")
    }
}
