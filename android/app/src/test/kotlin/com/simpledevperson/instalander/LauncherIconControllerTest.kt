package com.simpledevperson.instalander

import org.junit.Assert.*
import org.junit.Test

class LauncherIconControllerTest {
    private class Backend : LauncherIconController.Backend {
        var saved: String? = null
        val enabled = LauncherIconController.aliases.associateWith { it == "WhiteIconAlias" }.toMutableMap()
        val batches = mutableListOf<List<LauncherIconController.Change>>()
        var interrupt = false
        var ignore = false
        override fun requestedAlias() = saved
        override fun saveRequest(alias: String) { saved = alias }
        override fun isEnabled(alias: String) = enabled.getValue(alias)
        override fun apply(changes: List<LauncherIconController.Change>) {
            batches.add(changes)
            if (ignore) return
            for (change in changes) {
                enabled[change.alias] = change.enabled
                if (interrupt) throw IllegalStateException("Interrupted update")
            }
        }
    }

    @Test fun requestDoesNotDisableVisibleActivity() {
        val backend = Backend()
        val controller = LauncherIconController(backend)
        controller.request("glowDark")
        assertEquals("GlowDarkIconAlias", backend.saved)
        assertTrue(backend.isEnabled("WhiteIconAlias"))
        assertFalse(backend.isEnabled("GlowDarkIconAlias"))
        assertTrue(backend.batches.isEmpty())
        controller.onBackground()
        assertEquals(setOf("GlowDarkIconAlias"), backend.enabled.filterValues { it }.keys)
        assertEquals(LauncherIconController.Change("GlowDarkIconAlias", true), backend.batches.single().first())
    }

    @Test fun recreationPreservesRequestAndRepeatedExitsAreNoOps() {
        val backend = Backend()
        LauncherIconController(backend).request("glowDark")
        LauncherIconController(backend).onBackground()
        LauncherIconController(backend).onBackground()
        assertEquals(setOf("GlowDarkIconAlias"), backend.enabled.filterValues { it }.keys)
        assertEquals(1, backend.batches.size)
    }

    @Test fun latestChoiceBeforeLeavingWins() {
        val backend = Backend()
        val controller = LauncherIconController(backend)
        controller.request("glowDark")
        controller.request("white")
        controller.onBackground()
        assertTrue(backend.batches.isEmpty())
        assertEquals(setOf("WhiteIconAlias"), backend.enabled.filterValues { it }.keys)
    }

    @Test fun interruptedUpdateKeepsLaunchableIconAndRetriesAfterRecreation() {
        val backend = Backend()
        val controller = LauncherIconController(backend)
        controller.request("glowDark")
        backend.interrupt = true
        assertThrows(IllegalStateException::class.java) { controller.onBackground() }
        assertTrue(backend.enabled.values.any { it })
        assertEquals("GlowDarkIconAlias", backend.saved)
        backend.interrupt = false
        LauncherIconController(backend).onBackground()
        assertEquals(setOf("GlowDarkIconAlias"), backend.enabled.filterValues { it }.keys)
    }

    @Test fun ignoredUpdateIsDetectedAndRetried() {
        val backend = Backend()
        val controller = LauncherIconController(backend)
        controller.request("glowDark")
        backend.ignore = true
        assertThrows(IllegalStateException::class.java) { controller.onBackground() }
        backend.ignore = false
        controller.onBackground()
        assertEquals(setOf("GlowDarkIconAlias"), backend.enabled.filterValues { it }.keys)
    }

    @Test fun lightChoiceCleansUpLegacyAliasesAndInvalidRequestsLeaveSavedChoice() {
        val backend = Backend()
        backend.enabled.replaceAll { _, _ -> true }
        val controller = LauncherIconController(backend)
        controller.request("original")
        assertThrows(IllegalArgumentException::class.java) { controller.request("invalid") }
        controller.onBackground()
        assertEquals("WhiteIconAlias", backend.saved)
        assertEquals(setOf("WhiteIconAlias"), backend.enabled.filterValues { it }.keys)
        controller.request("dark")
        controller.onBackground()
        assertEquals(setOf("GlowDarkIconAlias"), backend.enabled.filterValues { it }.keys)
    }
}
