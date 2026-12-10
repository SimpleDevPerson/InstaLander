package com.simpledevperson.instalander

import android.accounts.Account
import android.app.Activity
import android.content.Context
import android.content.Intent
import com.google.android.gms.auth.api.identity.AuthorizationRequest
import com.google.android.gms.auth.api.identity.AuthorizationResult
import com.google.android.gms.auth.api.identity.ClearTokenRequest
import com.google.android.gms.auth.api.identity.Identity
import com.google.android.gms.auth.api.identity.RevokeAccessRequest
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.common.api.Scope
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Google manages token caching; credentials never go into Flutter preferences. */
internal class GoogleDriveAuthorization(context: Context) {
    private val activity = context as? Activity
    private val client = Identity.getAuthorizationClient(context)
    private var pending: MethodChannel.Result? = null

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "authorize" -> {
                if (pending != null) {
                    result.error("drive_busy", null, null)
                    return
                }
                pending = result
                val request = AuthorizationRequest.builder().setRequestedScopes(listOf(Scope(SCOPE)))
                call.argument<String>("email")?.takeIf { it.isNotBlank() }?.let {
                    request.setAccount(Account(it, "com.google"))
                }
                client.authorize(request.build())
                    .addOnSuccessListener { authorization ->
                        if (pending !== result) return@addOnSuccessListener
                        if (authorization.hasResolution()) {
                            if (activity == null || call.argument<Boolean>("interactive") == false) {
                                finishError("drive_interaction_required")
                                return@addOnSuccessListener
                            }
                            try {
                                activity.startIntentSenderForResult(
                                    authorization.pendingIntent!!.intentSender, REQUEST, null, 0, 0, 0,
                                )
                            } catch (_: Exception) {
                                finishError("drive_auth_failed")
                            }
                        } else complete(authorization)
                    }
                    .addOnFailureListener { error ->
                        if (pending === result) finishError(
                            if ((error as? ApiException)?.statusCode == 10) "drive_not_configured"
                            else "drive_auth_failed",
                        )
                    }
            }
            "clearToken" -> {
                val token = call.argument<String>("token")
                if (token.isNullOrBlank()) result.success(null)
                else client.clearToken(ClearTokenRequest.builder().setToken(token).build())
                    .addOnSuccessListener { result.success(null) }
                    .addOnFailureListener { result.error("drive_auth_failed", null, null) }
            }
            "disconnect" -> {
                val email = call.argument<String>("email")
                if (email.isNullOrBlank()) result.success(null)
                else client.revokeAccess(RevokeAccessRequest.builder()
                    .setAccount(Account(email, "com.google"))
                    .setScopes(listOf(Scope(SCOPE))).build())
                    .addOnSuccessListener { result.success(null) }
                    .addOnFailureListener { result.error("drive_disconnect_failed", null, null) }
            }
            else -> result.notImplemented()
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        if (resultCode != Activity.RESULT_OK || data == null) {
            finishError("drive_cancelled")
        } else {
            try { complete(client.getAuthorizationResultFromIntent(data)) }
            catch (_: ApiException) { finishError("drive_auth_failed") }
        }
        return true
    }

    private fun complete(authorization: AuthorizationResult) {
        val token = authorization.accessToken
        if (token.isNullOrBlank() || SCOPE !in authorization.grantedScopes) {
            finishError("drive_permission_denied")
            return
        }
        val result = pending
        pending = null
        result?.success(token)
    }

    private fun finishError(code: String) {
        val result = pending
        pending = null
        result?.error(code, null, null)
    }

    fun dispose() = finishError("drive_cancelled")

    companion object {
        private const val REQUEST = 4301
        private const val SCOPE = "https://www.googleapis.com/auth/drive.readonly"
    }
}
