package com.example.cldadmin

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.core.content.FileProvider
import com.jakewharton.processphoenix.ProcessPhoenix
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterActivity() {
    private val TAG = "MainActivity"
    private val CHANNEL = "com.example.cldadmin/channel"

    private lateinit var versionManager: AppVersionManager

    private val PICK_IMAGES = 1001
    private val PICK_PDFS = 1002
    private val PICK_FOLDER = 1003
    private var pendingResult: MethodChannel.Result? = null
    private var pendingRequestCode: Int? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        versionManager = AppVersionManager(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call,
                result ->
            when (call.method) {
                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    if (!filePath.isNullOrEmpty()) {
                        installApk(filePath)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "File path is null or empty", null)
                    }
                }
                "get-app-version" -> {
                    val updateInfo = versionManager.checkForUpdate()
                    when (updateInfo) {
                        is UpdateInfo.FirstInstall -> {
                            result.success(
                                    mapOf(
                                            "status" to "first_install",
                                            "version" to updateInfo.version,
                                            "versionCode" to updateInfo.versionCode
                                    )
                            )
                        }
                        is UpdateInfo.Updated -> {
                            result.success(
                                    mapOf(
                                            "status" to "updated",
                                            "version" to updateInfo.version,
                                            "versionCode" to updateInfo.versionCode,
                                            "oldVersionCode" to updateInfo.oldVersionCode
                                    )
                            )
                        }
                        is UpdateInfo.SameVersion -> {
                            result.success(
                                    mapOf(
                                            "status" to "same_version",
                                            "version" to updateInfo.version,
                                            "versionCode" to updateInfo.versionCode
                                    )
                            )
                        }
                    }
                }
                "restart_app" -> {
                    ProcessPhoenix.triggerRebirth(context)
                    result.success(null)
                }
                "save-key-value" -> {
                    val argumentKey = call.argument<String>("key")
                    val value = call.argument<String>("value")

                    if (!argumentKey.isNullOrEmpty() && value != null) {
                        val sharedPref = getSharedPreferences("cldadmin", Context.MODE_PRIVATE)
                        with(sharedPref.edit()) {
                            putString(argumentKey, value)
                            apply()
                        }
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "Key or value is null or empty", null)
                    }
                }
                "get-key-value" -> {
                    val argumentKey = call.argument<String>("key")

                    if (!argumentKey.isNullOrEmpty()) {
                        val sharedPref = getSharedPreferences("cldadmin", Context.MODE_PRIVATE)
                        val value = sharedPref.getString(argumentKey, null)
                        result.success(value)
                    } else {
                        result.error("INVALID_ARGUMENT", "Key is null or empty", null)
                    }
                }
                "showNotification" -> {
                    try {
                        val title = call.argument<String>("title") ?: "cldadmin"
                        val message = call.argument<String>("message") ?: ""
                        val channelId = call.argument<String>("channelId") ?: "default_channel_id"
                        val success =
                                NotificationHelper.showNotification(this, title, message, channelId)
                        if (success) {
                            result.success(null)
                        } else {
                            result.error(
                                    "NOTIFICATION_ERROR",
                                    "No se pudo mostrar la notificación (posible falta de permiso)",
                                    null
                            )
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "Error showing notification", e)
                        result.error("NOTIFICATION_ERROR", e.message ?: "Unknown error", null)
                    }
                }
                "pickMultipleImages" -> {
                    pendingResult = result
                    pendingRequestCode = PICK_IMAGES
                    pickMultipleImagesFromGallery()
                }
                "pickMultiplePDFs" -> {
                    pendingResult = result
                    pendingRequestCode = PICK_PDFS
                    pickMultiplePDFsFromStorage()
                }
                "setExecutable" -> {
                    val filePath = call.argument<String>("path")
                    val success = FileUtils.setExecutable(filePath)
                    result.success(success)
                }
                "pickFolder" -> {
                    pendingResult = result
                    pendingRequestCode = PICK_FOLDER
                    pickFolder()
                }
                "getBytesFromUri" -> {
                    val uriString = call.argument<String>("uri")
                    val bytes = UriHelper.getBytesFromUri(this, uriString)
                    result.success(bytes)
                }
                "loadThumbnailsBatch" -> {
                    val uriList = call.argument<List<String>>("uris") ?: emptyList()
                    val configs =
                            call.argument<List<Map<String, Any>>>("configs")
                                    ?: uriList.map { mapOf("maxSize" to 200, "quality" to 80) }

                    val byteArrays = mutableListOf<ByteArray>()

                    uriList.forEachIndexed { index, uriString ->
                        try {
                            val config =
                                    configs.getOrNull(index)
                                            ?: mapOf("maxSize" to 200, "quality" to 80)
                            val maxSize = (config["maxSize"] as? Int) ?: 200
                            val quality = (config["quality"] as? Int) ?: 80

                            val imageUri = Uri.parse(uriString)

                            val imageBytes =
                                    contentResolver.openInputStream(imageUri)?.use {
                                        it.readBytes()
                                    }

                            if (imageBytes != null && imageBytes.isNotEmpty()) {
                                val options =
                                        BitmapFactory.Options().apply {
                                            inJustDecodeBounds = true
                                            BitmapFactory.decodeByteArray(
                                                    imageBytes,
                                                    0,
                                                    imageBytes.size,
                                                    this
                                            )
                                            inSampleSize =
                                                    ImageProcessor.calculateInSampleSize(
                                                            this,
                                                            maxSize,
                                                            maxSize
                                                    )
                                            inJustDecodeBounds = false
                                        }

                                val bitmap =
                                        BitmapFactory.decodeByteArray(
                                                imageBytes,
                                                0,
                                                imageBytes.size,
                                                options
                                        )
                                if (bitmap != null) {
                                    val stream = ByteArrayOutputStream()
                                    bitmap.compress(Bitmap.CompressFormat.JPEG, quality, stream)
                                    byteArrays.add(stream.toByteArray())
                                    bitmap.recycle()
                                } else {
                                    byteArrays.add(ByteArray(0))
                                }
                            } else {
                                byteArrays.add(ByteArray(0))
                            }
                        } catch (e: Exception) {
                            Log.e("THUMBNAIL", "Error loading thumbnail for $uriString", e)
                            byteArrays.add(ByteArray(0))
                        }
                    }
                    result.success(byteArrays.map { it.toList() })
                }
                "getFileNamesBatch" -> getFileNamesBatch(call, result)
                else -> result.notImplemented()
            }
        }
    }

    private fun pickMultipleImagesFromGallery() {
        val intent = Intent(Intent.ACTION_GET_CONTENT)
        intent.type = "image/*"
        intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        startActivityForResult(Intent.createChooser(intent, "Seleccionar imágenes"), PICK_IMAGES)
    }

    private fun pickMultiplePDFsFromStorage() {
        val intent = Intent(Intent.ACTION_GET_CONTENT)
        intent.type = "application/pdf"
        intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        startActivityForResult(Intent.createChooser(intent, "Seleccionar PDFs"), PICK_PDFS)
    }

    private fun pickFolder() {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        intent.addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
        startActivityForResult(intent, PICK_FOLDER)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Unit {
        super.onActivityResult(requestCode, resultCode, data)

        val result = pendingResult
        val expectedCode = pendingRequestCode

        if (result == null || expectedCode == null || requestCode != expectedCode) {
            return
        }

        when (requestCode) {
            PICK_IMAGES, PICK_PDFS -> {
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val uris = mutableListOf<String>()
                    val clipData = data.clipData

                    if (clipData != null) {
                        for (i in 0 until clipData.itemCount) {
                            val uri = clipData.getItemAt(i).uri
                            uris.add(uri.toString())
                        }
                    } else {
                        val uri = data.data
                        if (uri != null) uris.add(uri.toString())
                    }

                    result.success(uris)
                } else {
                    result.success(emptyList<String>())
                }
            }
            PICK_FOLDER -> {
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val folderUri: Uri? = data.data

                    if (folderUri != null) {
                        contentResolver.takePersistableUriPermission(
                                folderUri,
                                Intent.FLAG_GRANT_READ_URI_PERMISSION
                        )

                        result.success(folderUri.toString())
                    } else {
                        result.success(null)
                    }
                } else {
                    result.success(null)
                }
            }
        }

        pendingResult = null
        pendingRequestCode = null
    }

    private fun installApk(filePath: String) {
        val apkFile = File(filePath)

        if (!apkFile.exists()) {
            return
        }

        val intent = Intent(Intent.ACTION_VIEW)

        val apkUri: Uri =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    FileProvider.getUriForFile(this, "$packageName.fileprovider", apkFile).also {
                        intent.flags = Intent.FLAG_GRANT_READ_URI_PERMISSION
                    }
                } else {
                    Uri.fromFile(apkFile)
                }

        intent.setDataAndType(apkUri, "application/vnd.android.package-archive")
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    private fun getFileNamesBatch(call: MethodCall, result: MethodChannel.Result) {
        val uriList = call.argument<List<String>>("uris") ?: emptyList<String>()
        val fileNames = mutableListOf<String>()

        try {
            uriList.forEachIndexed { index, uriString ->
                try {
                    val pdfUri = Uri.parse(uriString)
                    val fileName = UriHelper.getPDFFileName(this, pdfUri)
                    fileNames.add(fileName)
                } catch (e: Exception) {
                    Log.w(TAG, "Error getting name for URI: $uriString", e)
                    fileNames.add("document_${index + 1}.pdf")
                }
            }
            Log.d(TAG, "Nombres de PDFs: ${fileNames.size}")
            result.success(fileNames)
        } catch (e: Exception) {
            Log.e(TAG, "PDF names error", e)
            result.error("NAMES_ERROR", e.message, null)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
    }
}
