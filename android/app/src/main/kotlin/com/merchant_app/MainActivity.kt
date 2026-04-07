package com.chothongminh.merchant

import android.app.AlertDialog
import android.content.Intent
import android.media.MediaScannerConnection
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import vn.zalopay.sdk.Environment
import vn.zalopay.sdk.ZaloPayError
import vn.zalopay.sdk.ZaloPaySDK
import vn.zalopay.sdk.listeners.PayOrderListener
class MainActivity: FlutterActivity() {
	override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ZaloPaySDK.init(66529, Environment.SANDBOX); // Merchant AppID
    }

	override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        Log.d("newIntent", intent.toString())
        ZaloPaySDK.getInstance().onResult(intent)
    }

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)
		val channelPayOrder = "flutter.native/channelPayOrder"
		val channelMediaScanner = "com.chothongminh.merchant/media_scanner"

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelPayOrder)
			.setMethodCallHandler { call, result ->
				if (call.method == "doZaloPay") {
					// Reset SDK before init again
					ZaloPaySDK.tearDown()

					val zaloAppId = call.argument<Int>("appid") ?: 66529
					val zaloIsProduction = call.argument<Boolean>("isProduction") ?: false
					val deeplink = call.argument<String>("deepLink").orEmpty()
					val token = call.argument<String>("zptoken").orEmpty()

					ZaloPaySDK.init(
						zaloAppId,
						if (zaloIsProduction) Environment.PRODUCTION else Environment.SANDBOX
					)

					ZaloPaySDK.getInstance().payOrder(
						this@MainActivity,
						token,
						deeplink,
						object : PayOrderListener {
							override fun onPaymentCanceled(zpTransToken: String?, appTransID: String?) {
								result.success(
									mapOf(
										"errorCode" to 4,
										"zpTranstoken" to zpTransToken,
										"appTransId" to appTransID
									)
								)
							}

							override fun onPaymentError(
								zaloPayErrorCode: ZaloPayError?,
								zpTransToken: String?,
								appTransID: String?
							) {
								val errorMessage = if (zaloPayErrorCode == ZaloPayError.PAYMENT_APP_NOT_FOUND) {
									"ZaloPay app not installed"
								} else {
									"Payment failed"
								}

								result.success(
									mapOf(
										"errorCode" to -1,
										"zpTranstoken" to zpTransToken,
										"appTransId" to appTransID,
										"message" to errorMessage
									)
								)
							}

							override fun onPaymentSucceeded(
								transactionId: String,
								transToken: String,
								appTransID: String?
							) {
								result.success(
									mapOf(
										"errorCode" to 1,
										"transactionId" to transactionId,
										"zpTranstoken" to transToken,
										"appTransId" to appTransID
									)
								)
							}
						}
					)
				} else {
					result.notImplemented()
				}
			}

		// Media scanner channel to refresh gallery entries for saved files
		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelMediaScanner)
			.setMethodCallHandler { call, result ->
				if (call.method == "scanFile") {
					val path = call.argument<String>("path")
					if (path.isNullOrEmpty()) {
						result.error("INVALID_PATH", "File path is null or empty", null)
						return@setMethodCallHandler
					}
					MediaScannerConnection.scanFile(
						this,
						arrayOf(path),
						null
					) { _, _ -> }
					result.success(true)
				} else {
					result.notImplemented()
				}
			}
	}
}
