package com.paramjal

import android.app.NotificationManager
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothHeadset
import android.bluetooth.BluetoothProfile
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.yourapp.dnd"
    private val AUDIO_CHANNEL = "com.yourapp.audio"
    private val VOLUME_CHANNEL = "com.yourapp.volume" // NEW: Volume control channel
    private var originalInterruptionFilter: Int? = null
    private var bluetoothHeadset: BluetoothHeadset? = null
    private var bluetoothAdapter: BluetoothAdapter? = null
    private var audioManager: AudioManager? = null // NEW: Audio manager for volume control

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize Bluetooth adapter
        bluetoothAdapter = BluetoothAdapter.getDefaultAdapter()

        // NEW: Initialize Audio Manager
        audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager

        // DND MethodChannel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "checkDndPermission" -> {
                    val hasPermission = checkDndPermission()
                    result.success(hasPermission)
                }
                "requestDndPermission" -> {
                    requestDndPermission()
                    result.success(null)
                }
                "getDndState" -> {
                    val isEnabled = getDndState()
                    result.success(isEnabled)
                }
                "enableDnd" -> {
                    enableDnd(call, result)
                }
                "disableDnd" -> {
                    disableDnd(result)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // Audio MethodChannel for detecting actual audio connection
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isBluetoothAudioConnected" -> {
                    val isConnected = isBluetoothAudioConnected()
                    result.success(isConnected)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // NEW: Volume Control MethodChannel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOLUME_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getCurrentVolume" -> {
                    try {
                        val currentVolume = audioManager?.getStreamVolume(AudioManager.STREAM_MUSIC) ?: 0
                        val maxVolume = audioManager?.getStreamMaxVolume(AudioManager.STREAM_MUSIC) ?: 1
                        val volumePercent = currentVolume.toDouble() / maxVolume.toDouble()

                        android.util.Log.d("VolumeControl", "Current: $currentVolume, Max: $maxVolume, Percent: $volumePercent")
                        result.success(volumePercent)
                    } catch (e: Exception) {
                        android.util.Log.e("VolumeControl", "Error getting volume: ${e.message}")
                        result.error("VOLUME_ERROR", "Could not get volume: ${e.message}", null)
                    }
                }

                "setVolume" -> {
                    try {
                        val volumePercent = call.argument<Double>("volume") ?: 0.7
                        val maxVolume = audioManager?.getStreamMaxVolume(AudioManager.STREAM_MUSIC) ?: 15
                        val targetVolume = (maxVolume * volumePercent).toInt()

                        // Set volume without showing UI (flag = 0)
                        audioManager?.setStreamVolume(
                            AudioManager.STREAM_MUSIC,
                            targetVolume,
                            0 // No UI flags - silent operation
                        )

                        android.util.Log.d("VolumeControl", "Volume set to $targetVolume/$maxVolume (${(volumePercent * 100).toInt()}%)")
                        result.success(true)
                    } catch (e: Exception) {
                        android.util.Log.e("VolumeControl", "Error setting volume: ${e.message}")
                        result.error("VOLUME_ERROR", "Could not set volume: ${e.message}", null)
                    }
                }

                "getMaxVolume" -> {
                    try {
                        val maxVolume = audioManager?.getStreamMaxVolume(AudioManager.STREAM_MUSIC) ?: 15
                        result.success(maxVolume)
                    } catch (e: Exception) {
                        result.error("VOLUME_ERROR", "Could not get max volume: ${e.message}", null)
                    }
                }

                else -> {
                    result.notImplemented()
                }
            }
        }

        // Setup Bluetooth profile listener
        setupBluetoothProfileListener()
    }

    // Setup Bluetooth profile listener for headset
    private fun setupBluetoothProfileListener() {
        bluetoothAdapter?.getProfileProxy(this, object : BluetoothProfile.ServiceListener {
            override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
                if (profile == BluetoothProfile.HEADSET) {
                    bluetoothHeadset = proxy as BluetoothHeadset
                }
            }

            override fun onServiceDisconnected(profile: Int) {
                if (profile == BluetoothProfile.HEADSET) {
                    bluetoothHeadset = null
                }
            }
        }, BluetoothProfile.HEADSET)
    }

    // Check if Bluetooth audio is actually connected and active
    private fun isBluetoothAudioConnected(): Boolean {
        try {
            val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager

            // Check if audio is routing through Bluetooth
            val isBluetoothScoOn = audioManager.isBluetoothScoOn
            val isBluetoothA2dpOn = audioManager.isBluetoothA2dpOn

            // Check if Bluetooth headset is connected
            val hasConnectedHeadset = bluetoothHeadset?.connectedDevices?.isNotEmpty() == true

            // Check audio mode
            val isMusicActive = audioManager.isMusicActive

            android.util.Log.d("BluetoothAudio", "SCO: $isBluetoothScoOn, A2DP: $isBluetoothA2dpOn, Headset: $hasConnectedHeadset, Music: $isMusicActive")

            // Return true only if Bluetooth audio is actually routing
            return (isBluetoothScoOn || isBluetoothA2dpOn) && hasConnectedHeadset
        } catch (e: Exception) {
            android.util.Log.e("BluetoothAudio", "Error checking audio connection: ${e.message}")
            return false
        }
    }

    override fun provideFlutterEngine(context: Context): FlutterEngine? {
        return super.provideFlutterEngine(context)
    }

    override fun getCachedEngineId(): String? {
        return super.getCachedEngineId()
    }

    private fun checkDndPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.isNotificationPolicyAccessGranted
        } else {
            true
        }
    }

    private fun requestDndPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            startActivity(intent)
        }
    }

    private fun getDndState(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALL
        } else {
            false
        }
    }

    private fun enableDnd(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (!notificationManager.isNotificationPolicyAccessGranted) {
                result.error("PERMISSION_DENIED", "DND permission not granted", null)
                return
            }

            try {
                if (originalInterruptionFilter == null) {
                    originalInterruptionFilter = notificationManager.currentInterruptionFilter
                }

                val mode = call.argument<String>("mode") ?: "alarms"

                val interruptionFilter = when (mode) {
                    "alarms" -> NotificationManager.INTERRUPTION_FILTER_ALARMS
                    "priority" -> NotificationManager.INTERRUPTION_FILTER_PRIORITY
                    "total_silence" -> NotificationManager.INTERRUPTION_FILTER_NONE
                    "normal" -> NotificationManager.INTERRUPTION_FILTER_ALL
                    else -> NotificationManager.INTERRUPTION_FILTER_ALARMS
                }

                notificationManager.setInterruptionFilter(interruptionFilter)
                result.success(true)
            } catch (e: Exception) {
                result.error("DND_ERROR", "Failed to enable DND: ${e.message}", null)
            }
        } else {
            result.error("VERSION_ERROR", "DND requires Android 6.0+", null)
        }
    }

    private fun disableDnd(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (!notificationManager.isNotificationPolicyAccessGranted) {
                result.error("PERMISSION_DENIED", "DND permission not granted", null)
                return
            }

            try {
                val filterToSet = originalInterruptionFilter ?: NotificationManager.INTERRUPTION_FILTER_ALL
                notificationManager.setInterruptionFilter(filterToSet)
                originalInterruptionFilter = null
                result.success(true)
            } catch (e: Exception) {
                result.error("DND_ERROR", "Failed to disable DND: ${e.message}", null)
            }
        } else {
            result.error("VERSION_ERROR", "DND requires Android 6.0+", null)
        }
    }

    override fun onDestroy() {
        bluetoothAdapter?.closeProfileProxy(BluetoothProfile.HEADSET, bluetoothHeadset)
        super.onDestroy()
    }
}