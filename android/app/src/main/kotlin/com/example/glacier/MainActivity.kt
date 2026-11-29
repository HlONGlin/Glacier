package com.example.glacier

import android.content.pm.ActivityInfo
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.KeyEvent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
  companion object {
    private const val HARDWARE_KEY_EVENT_CHANNEL = "glacier/hardware_keys"
    private const val ORIENTATION_METHOD_CHANNEL = "glacier/orientation"
    private const val UPDATER_METHOD_CHANNEL = "glacier/updater"
  }

  private var hardwareKeySink: EventChannel.EventSink? = null

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            UPDATER_METHOD_CHANNEL,
        )
        .setMethodCallHandler { call, result ->
          when (call.method) {
            "supportedAbis" -> result.success(Build.SUPPORTED_ABIS.toList())
            "buildNumber" -> result.success(getString(R.string.glacier_build_number).toInt())
            "installApk" -> result.success(installApk(call.argument<String>("path")))
            else -> result.notImplemented()
          }
        }
    MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ORIENTATION_METHOD_CHANNEL,
        )
        .setMethodCallHandler { call, result ->
          when (call.method) {
            "enableSensorAutoRotate" -> {
              requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_FULL_SENSOR
              result.success(null)
            }
            "lockLandscape" -> {
              requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
              result.success(null)
            }

            "lockPortrait" -> {
              requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_SENSOR_PORTRAIT
              result.success(null)
            }

            "lockPortraitUpsideDown" -> {
              requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_REVERSE_PORTRAIT
              result.success(null)
            }

            "unlock" -> {
              requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
              result.success(null)
            }

            else -> result.notImplemented()
          }
        }
    EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            HARDWARE_KEY_EVENT_CHANNEL,
        )
        .setStreamHandler(
            object : EventChannel.StreamHandler {
              override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                hardwareKeySink = events
              }

              override fun onCancel(arguments: Any?) {
                hardwareKeySink = null
              }
            },
        )
  }

  override fun onKeyDown(keyCode: Int, event: KeyEvent): Boolean {
    val sink = hardwareKeySink
    if (sink != null && event.repeatCount == 0) {
      when (keyCode) {
        KeyEvent.KEYCODE_VOLUME_UP -> {
          sink.success("volume_up")
          return true
        }

        KeyEvent.KEYCODE_VOLUME_DOWN -> {
          sink.success("volume_down")
          return true
        }
      }
    }
    return super.onKeyDown(keyCode, event)
  }

  /** 调起系统安装器。尚未允许安装未知应用时先跳转授权页并返回 needs_permission。 */
  private fun installApk(path: String?): String {
    if (path == null) return "invalid_path"
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
      startActivity(
          Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName")),
      )
      return "needs_permission"
    }
    val uri = FileProvider.getUriForFile(this, "$packageName.updateprovider", File(path))
    val intent =
        Intent(Intent.ACTION_VIEW).apply {
          setDataAndType(uri, "application/vnd.android.package-archive")
          addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        }
    startActivity(intent)
    return "started"
  }
}
