package com.smokelaboratory.flutter_skeleton

import android.Manifest
import android.annotation.SuppressLint
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

class MainActivity: FlutterActivity() {
    companion object {
        private const val LOCATION_CHANNEL = "com.smartpool/location"
        private const val MESSAGING_CHANNEL = "com.smartpool/messaging"
        private const val LOCATION_PERMISSION_REQUEST_CODE = 1001
    }

    private var pendingLocationResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCATION_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getCurrentLocation" -> handleGetCurrentLocation(result)
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MESSAGING_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openSms" -> {
                        val phone = call.argument<String>("phone")
                        result.success(handleOpenSms(phone))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun normalizePhoneForSms(phone: String?): String {
        val raw = phone?.trim().orEmpty()
        if (raw.isEmpty()) return ""
        val withoutScheme = raw.replace(Regex("^(tel:|smsto:|sms:)", RegexOption.IGNORE_CASE), "").trim()
        val beforeExtension = withoutScheme.split(Regex("(?i)(?:ext\\.?|x|,|;|#)")).firstOrNull()?.trim().orEmpty()
        val hasLeadingPlus = beforeExtension.startsWith("+")
        val digitsOnly = beforeExtension.replace(Regex("[^0-9]"), "")
        if (digitsOnly.isEmpty()) return ""
        return if (hasLeadingPlus) "+$digitsOnly" else digitsOnly
    }

    private fun handleOpenSms(phone: String?): Boolean {
        val cleaned = normalizePhoneForSms(phone)
        if (cleaned.isEmpty()) return false

        val defaultSmsPkg = try {
            Telephony.Sms.getDefaultSmsPackage(this)
        } catch (_: Exception) {
            null
        }?.trim()?.takeIf { it.isNotEmpty() }

        val baseCandidates = listOf(
            Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:$cleaned")),
            Intent(Intent.ACTION_SENDTO, Uri.parse("sms:$cleaned")),
            Intent(Intent.ACTION_VIEW, Uri.parse("smsto:$cleaned")),
            Intent(Intent.ACTION_VIEW, Uri.parse("sms:$cleaned")),
            Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:$cleaned")).apply {
                putExtra("address", cleaned)
            },
            Intent(Intent.ACTION_SENDTO, Uri.parse("sms:$cleaned")).apply {
                putExtra("address", cleaned)
            },
        )

        val candidates = buildList {
            if (defaultSmsPkg != null) {
                for (base in baseCandidates) {
                    add(Intent(base).setPackage(defaultSmsPkg))
                }
            }
            addAll(baseCandidates)
        }

        for (intent in candidates) {
            try {
                startActivity(intent)
                return true
            } catch (_: ActivityNotFoundException) {
                // Try next intent candidate.
            } catch (_: SecurityException) {
                // Try next intent candidate.
            } catch (_: Exception) {
                // Retry with NEW_TASK only if Activity launch context rejects it.
                try {
                    val newTaskIntent = Intent(intent).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(newTaskIntent)
                    return true
                } catch (_: Exception) {
                    // Try next intent candidate.
                }
            }
        }
        return false
    }

    private fun handleGetCurrentLocation(result: MethodChannel.Result) {
        if (hasLocationPermission()) {
            fetchCurrentLocation(result)
            return
        }

        if (pendingLocationResult != null) {
            result.error("PERMISSION_IN_PROGRESS", "Permission request already in progress", null)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            pendingLocationResult = result
            requestPermissions(
                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                ),
                LOCATION_PERMISSION_REQUEST_CODE
            )
        } else {
            fetchCurrentLocation(result)
        }
    }

    private fun hasLocationPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            return true
        }
        val fine = checkSelfPermission(
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = checkSelfPermission(
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == LOCATION_PERMISSION_REQUEST_CODE) {
            val result = pendingLocationResult
            pendingLocationResult = null
            if (result != null) {
                val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED } || hasLocationPermission()
                if (granted) {
                    fetchCurrentLocation(result)
                } else {
                    result.error("PERMISSION_DENIED", "Location permission denied", null)
                }
            }
        }
    }

    @SuppressLint("MissingPermission")
    private fun fetchCurrentLocation(result: MethodChannel.Result) {
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (locationManager == null) {
            result.error("LOCATION_UNAVAILABLE", "LocationManager not available", null)
            return
        }

        val gpsEnabled = try {
            locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)
        } catch (_: Exception) {
            false
        }
        val networkEnabled = try {
            locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
        } catch (_: Exception) {
            false
        }

        if (!gpsEnabled && !networkEnabled) {
            val fallback = getBestLastKnownLocation(locationManager)
            if (fallback != null) {
                replyLocation(result, fallback)
            } else {
                result.error("LOCATION_UNAVAILABLE", "Location services are disabled", null)
            }
            return
        }

        val replied = AtomicBoolean(false)
        val mainHandler = Handler(Looper.getMainLooper())
        lateinit var listener: LocationListener

        val finishWithLocation: (Location?) -> Unit = { location ->
            if (replied.compareAndSet(false, true)) {
                mainHandler.removeCallbacksAndMessages(null)
                try {
                    locationManager.removeUpdates(listener)
                } catch (_: Exception) {
                }
                if (location != null) {
                    replyLocation(result, location)
                } else {
                    result.error("LOCATION_UNAVAILABLE", "Unable to acquire GPS fix", null)
                }
            }
        }

        listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                finishWithLocation(location)
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {
            }

            override fun onProviderEnabled(provider: String) {
            }

            override fun onProviderDisabled(provider: String) {
            }
        }

        try {
            if (gpsEnabled) {
                locationManager.requestLocationUpdates(
                    LocationManager.GPS_PROVIDER,
                    0L,
                    0f,
                    listener,
                    Looper.getMainLooper()
                )
            }
            if (networkEnabled) {
                locationManager.requestLocationUpdates(
                    LocationManager.NETWORK_PROVIDER,
                    0L,
                    0f,
                    listener,
                    Looper.getMainLooper()
                )
            }
        } catch (e: Exception) {
            val fallback = getBestLastKnownLocation(locationManager)
            finishWithLocation(fallback)
            return
        }

        mainHandler.postDelayed({
            val fallback = getBestLastKnownLocation(locationManager)
            finishWithLocation(fallback)
        }, 6000L)
    }

    @SuppressLint("MissingPermission")
    private fun getBestLastKnownLocation(locationManager: LocationManager): Location? {
        val providers = listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
            LocationManager.PASSIVE_PROVIDER
        )
        var best: Location? = null
        for (provider in providers) {
            val candidate = try {
                locationManager.getLastKnownLocation(provider)
            } catch (_: Exception) {
                null
            } ?: continue
            if (best == null || candidate.time > best.time) {
                best = candidate
            }
        }
        return best
    }

    private fun replyLocation(result: MethodChannel.Result, location: Location) {
        result.success(
            mapOf(
                "lat" to location.latitude,
                "lng" to location.longitude,
                "accuracyMeters" to location.accuracy.toDouble()
            )
        )
    }
}
