package com.mediaconvert.app

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.util.Size
import android.webkit.MimeTypeMap
import androidx.core.content.ContextCompat
import androidx.core.content.IntentCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileInputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Implements the `com.mediaconvert/native` method channel.
 *
 * Storage follows Scoped Storage rules: on Android 10+ files are published
 * through MediaStore (no storage permission), or into a folder the user
 * picked with the Storage Access Framework. Android 7–9 uses the public
 * directories with WRITE_EXTERNAL_STORAGE (declared with maxSdkVersion 28).
 * Blocking I/O never runs on the main thread.
 */
class NativeBridge(
    private val activity: Activity,
    private val channel: MethodChannel,
) : MethodChannel.MethodCallHandler {

    private val io: ExecutorService = Executors.newFixedThreadPool(2)
    private val main = Handler(Looper.getMainLooper())
    private val resolver get() = activity.contentResolver

    // Initial share (app launched through the share sheet).
    private var initialPayload: Map<String, Any?>? = null
    private var initialPending = false
    private val initialWaiters = mutableListOf<MethodChannel.Result>()

    private var pendingFolderResult: MethodChannel.Result? = null
    private val pendingPermission = mutableMapOf<Int, (Boolean) -> Unit>()

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        io.shutdown()
    }

    // ---------------------------------------------------------------- dispatch

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getInitialShare" -> getInitialShare(result)
            "saveToStorage" -> saveToStorage(call, result)
            "deleteUri" -> background(result) { deleteUri(call.arg("uri")) }
            "renameUri" -> background(result) { renameUri(call.arg("uri"), call.arg("name")) }
            "uriExists" -> background(result) { uriExists(call.arg("uri")) }
            "shareUris" -> shareUris(call, result)
            "thumbnail" -> background(result) { thumbnail(call.arg("uri"), call.argument<Int>("size") ?: 256) }
            "freeSpace" -> background(result) { freeSpace(call.arg("path")) }
            "pickFolder" -> pickFolder(result)
            "openUrl" -> result.success(openUrl(call.arg("url")))
            "requestNotificationPermission" -> requestNotificationPermission(result)
            "showNotification" -> {
                NotificationHelper.showEvent(
                    activity, call.argument<Int>("id") ?: 1, call.arg("title"), call.arg("body"),
                )
                result.success(null)
            }
            "startForegroundWork" -> {
                ForegroundWorkService.start(
                    activity, call.argument("title"), call.argument("text"), call.argument<Int>("progress"),
                )
                result.success(null)
            }
            "updateForegroundWork" -> {
                ForegroundWorkService.update(
                    activity, call.argument("title"), call.argument("text"), call.argument<Int>("progress"),
                )
                result.success(null)
            }
            "stopForegroundWork" -> {
                ForegroundWorkService.stop(activity)
                result.success(null)
            }
            "appInfo" -> result.success(appInfo())
            else -> result.notImplemented()
        }
    }

    private fun MethodCall.arg(name: String): String =
        argument<String>(name) ?: throw IllegalArgumentException("missing argument '$name'")

    /** Runs [block] off the main thread and replies on the main thread. */
    private fun background(result: MethodChannel.Result, block: () -> Any?) {
        try {
            io.execute {
                try {
                    val value = block()
                    main.post { result.success(value) }
                } catch (e: Exception) {
                    main.post { result.error(errorCode(e), e.message, null) }
                }
            }
        } catch (e: Exception) {
            result.error("executor", e.message, null)
        }
    }

    private fun errorCode(e: Exception): String = when (e) {
        is SecurityException -> "permission_denied"
        is IllegalArgumentException -> "bad_args"
        is java.io.IOException -> if (e.message?.contains("ENOSPC") == true) "no_space" else "io_error"
        else -> "error"
    }

    // ------------------------------------------------------------ share intent

    fun handleShareIntent(intent: Intent?, initial: Boolean) {
        if (intent == null) return
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val action = intent.action
        if (action != Intent.ACTION_SEND && action != Intent.ACTION_SEND_MULTIPLE) return
        // Mark consumed so a recreated activity does not process it twice.
        intent.action = null

        val type = intent.type
        val stream: Uri? = if (action == Intent.ACTION_SEND) {
            IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            IntentCompat.getParcelableArrayListExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)?.firstOrNull()
        }
        val text = intent.getStringExtra(Intent.EXTRA_TEXT)

        if (stream == null) {
            if (text.isNullOrBlank()) return
            deliverShare(mapOf("text" to text), initial)
            return
        }
        if (initial) initialPending = true
        io.execute {
            val payload: Map<String, Any?>? = try {
                copySharedStream(stream, type)
            } catch (e: Exception) {
                null
            }
            main.post { deliverShare(payload ?: text?.let { mapOf("text" to it) }, initial) }
        }
    }

    private fun deliverShare(payload: Map<String, Any?>?, initial: Boolean) {
        if (initial) {
            initialPayload = payload
            initialPending = false
            if (initialWaiters.isNotEmpty()) {
                // Already handed to Dart – do not deliver it a second time.
                initialWaiters.forEach { it.success(payload) }
                initialWaiters.clear()
                initialPayload = null
            }
        } else if (payload != null) {
            channel.invokeMethod("onShare", payload)
        }
    }

    private fun getInitialShare(result: MethodChannel.Result) {
        if (initialPending) {
            initialWaiters.add(result)
            return
        }
        result.success(initialPayload)
        initialPayload = null
    }

    /** Copies a shared content:// stream into the app cache (streamed). */
    private fun copySharedStream(uri: Uri, typeHint: String?): Map<String, Any?> {
        val mime = resolver.getType(uri) ?: typeHint ?: "application/octet-stream"
        val rawName = queryDisplayName(uri) ?: "shared"
        var name = sanitize(rawName)
        if (!name.contains('.')) {
            MimeTypeMap.getSingleton().getExtensionFromMimeType(mime)?.let { name = "$name.$it" }
        }
        val dir = File(activity.cacheDir, "shared").apply { mkdirs() }
        val target = uniqueFile(dir, name)
        resolver.openInputStream(uri)?.use { input ->
            target.outputStream().use { input.copyTo(it, BUFFER) }
        } ?: throw java.io.IOException("cannot open shared stream")
        return mapOf("path" to target.absolutePath, "mimeType" to mime)
    }

    // ------------------------------------------------------------------ storage

    private fun saveToStorage(call: MethodCall, result: MethodChannel.Result) {
        val path = call.arg("path")
        val displayName = sanitize(call.arg("displayName"))
        val mime = call.arg("mimeType")
        val collection = call.argument<String>("collection") ?: "download"
        val treeUri = call.argument<String>("treeUri")
        val run = {
            background(result) {
                val src = File(path)
                if (!src.isFile) throw java.io.FileNotFoundException(path)
                if (treeUri != null) {
                    saveToTree(src, Uri.parse(treeUri), displayName, mime)
                } else if (Build.VERSION.SDK_INT >= 29) {
                    saveToMediaStore(src, displayName, mime, collection)
                } else {
                    saveLegacy(src, displayName, mime, collection)
                }
            }
        }
        if (treeUri == null && Build.VERSION.SDK_INT < 29 && !hasPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE)) {
            requestPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE, REQ_STORAGE) { granted ->
                if (granted) run() else result.error("permission_denied", "storage permission denied", null)
            }
        } else {
            run()
        }
    }

    private fun relativeDir(collection: String): String = when (collection) {
        "audio" -> Environment.DIRECTORY_MUSIC
        "video" -> Environment.DIRECTORY_MOVIES
        "image" -> Environment.DIRECTORY_PICTURES
        else -> Environment.DIRECTORY_DOWNLOADS
    }

    private fun saveToMediaStore(src: File, name: String, mime: String, collection: String): Map<String, Any?> {
        if (Build.VERSION.SDK_INT < 29) throw IllegalStateException()
        val volume = MediaStore.VOLUME_EXTERNAL_PRIMARY
        val base = when (collection) {
            "audio" -> MediaStore.Audio.Media.getContentUri(volume)
            "video" -> MediaStore.Video.Media.getContentUri(volume)
            "image" -> MediaStore.Images.Media.getContentUri(volume)
            else -> MediaStore.Downloads.getContentUri(volume)
        }
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.RELATIVE_PATH, "${relativeDir(collection)}/$APP_FOLDER")
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = resolver.insert(base, values) ?: throw java.io.IOException("MediaStore insert failed")
        try {
            copyFileTo(src, uri)
            resolver.update(uri, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            runCatching { resolver.delete(uri, null, null) }
            throw e
        }
        return mapOf("uri" to uri.toString(), "displayName" to (queryDisplayName(uri) ?: name), "size" to src.length())
    }

    @Suppress("DEPRECATION")
    private fun saveLegacy(src: File, name: String, mime: String, collection: String): Map<String, Any?> {
        val dir = File(Environment.getExternalStoragePublicDirectory(relativeDir(collection)), APP_FOLDER)
        if (!dir.exists() && !dir.mkdirs()) throw java.io.IOException("cannot create $dir")
        val target = uniqueFile(dir, name)
        try {
            src.inputStream().use { input -> target.outputStream().use { input.copyTo(it, BUFFER) } }
        } catch (e: Exception) {
            target.delete()
            throw e
        }
        val base = when (collection) {
            "audio" -> MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
            "video" -> MediaStore.Video.Media.EXTERNAL_CONTENT_URI
            "image" -> MediaStore.Images.Media.EXTERNAL_CONTENT_URI
            else -> MediaStore.Files.getContentUri("external")
        }
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DATA, target.absolutePath)
            put(MediaStore.MediaColumns.DISPLAY_NAME, target.name)
            put(MediaStore.MediaColumns.TITLE, target.nameWithoutExtension)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.SIZE, target.length())
        }
        val uri = resolver.insert(base, values) ?: run {
            target.delete()
            throw java.io.IOException("MediaStore insert failed")
        }
        return mapOf("uri" to uri.toString(), "displayName" to target.name, "size" to target.length())
    }

    private fun saveToTree(src: File, tree: Uri, name: String, mime: String): Map<String, Any?> {
        val parent = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
        val doc = DocumentsContract.createDocument(resolver, parent, mime, name)
            ?: throw java.io.IOException("createDocument failed")
        try {
            copyFileTo(src, doc)
        } catch (e: Exception) {
            runCatching { DocumentsContract.deleteDocument(resolver, doc) }
            throw e
        }
        return mapOf("uri" to doc.toString(), "displayName" to (queryDisplayName(doc) ?: name), "size" to src.length())
    }

    private fun copyFileTo(src: File, uri: Uri) {
        val out = resolver.openOutputStream(uri, "w") ?: throw java.io.IOException("cannot open $uri")
        out.use { o -> FileInputStream(src).use { it.copyTo(o, BUFFER) } }
    }

    private fun deleteUri(raw: String): Boolean {
        val uri = Uri.parse(raw)
        return try {
            if (DocumentsContract.isDocumentUri(activity, uri)) {
                DocumentsContract.deleteDocument(resolver, uri)
            } else {
                resolver.delete(uri, null, null) > 0
            }
        } catch (e: SecurityException) {
            // e.g. the file was created by a previous installation.
            false
        } catch (e: Exception) {
            false
        }
    }

    @Suppress("DEPRECATION")
    private fun renameUri(raw: String, requested: String): Map<String, Any?>? {
        val uri = Uri.parse(raw)
        val name = sanitize(requested)
        return try {
            when {
                DocumentsContract.isDocumentUri(activity, uri) -> {
                    val newUri = DocumentsContract.renameDocument(resolver, uri, name) ?: return null
                    mapOf("uri" to newUri.toString(), "displayName" to (queryDisplayName(newUri) ?: name))
                }
                Build.VERSION.SDK_INT >= 29 -> {
                    val values = ContentValues().apply { put(MediaStore.MediaColumns.DISPLAY_NAME, name) }
                    if (resolver.update(uri, values, null, null) <= 0) return null
                    mapOf("uri" to raw, "displayName" to (queryDisplayName(uri) ?: name))
                }
                else -> {
                    val path = resolver.query(uri, arrayOf(MediaStore.MediaColumns.DATA), null, null, null)?.use {
                        if (it.moveToFirst()) it.getString(0) else null
                    } ?: return null
                    val file = File(path)
                    val target = uniqueFile(file.parentFile ?: return null, name)
                    if (!file.renameTo(target)) return null
                    val values = ContentValues().apply {
                        put(MediaStore.MediaColumns.DATA, target.absolutePath)
                        put(MediaStore.MediaColumns.DISPLAY_NAME, target.name)
                        put(MediaStore.MediaColumns.TITLE, target.nameWithoutExtension)
                    }
                    resolver.update(uri, values, null, null)
                    mapOf("uri" to raw, "displayName" to target.name)
                }
            }
        } catch (e: SecurityException) {
            null
        } catch (e: Exception) {
            null
        }
    }

    private fun uriExists(raw: String): Boolean {
        if (raw.startsWith("/")) return File(raw).isFile
        return try {
            resolver.openFileDescriptor(Uri.parse(raw), "r")?.use { true } ?: false
        } catch (e: Exception) {
            false
        }
    }

    private fun shareUris(call: MethodCall, result: MethodChannel.Result) {
        val uris = (call.argument<List<String>>("uris") ?: emptyList()).map { Uri.parse(it) }
        if (uris.isEmpty()) {
            result.success(null)
            return
        }
        val mime = call.argument<String>("mimeType") ?: "*/*"
        val send = if (uris.size == 1) {
            Intent(Intent.ACTION_SEND).putExtra(Intent.EXTRA_STREAM, uris[0])
        } else {
            Intent(Intent.ACTION_SEND_MULTIPLE).putParcelableArrayListExtra(Intent.EXTRA_STREAM, ArrayList(uris))
        }
        send.type = mime
        send.clipData = ClipData.newRawUri(null, uris[0]).apply { uris.drop(1).forEach { addItem(ClipData.Item(it)) } }
        send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        try {
            activity.startActivity(Intent.createChooser(send, null))
            result.success(null)
        } catch (e: ActivityNotFoundException) {
            result.error("no_activity", e.message, null)
        }
    }

    @Suppress("DEPRECATION")
    private fun thumbnail(raw: String, size: Int): ByteArray? {
        val px = size.coerceIn(32, 1024)
        val bitmap: Bitmap? = try {
            if (!raw.startsWith("/") && Build.VERSION.SDK_INT >= 29) {
                try {
                    resolver.loadThumbnail(Uri.parse(raw), Size(px, px), null)
                } catch (e: Exception) {
                    retrieverFrame(raw, px)
                }
            } else {
                retrieverFrame(raw, px)
            }
        } catch (e: Exception) {
            null
        }
        return bitmap?.let {
            val out = ByteArrayOutputStream()
            it.compress(Bitmap.CompressFormat.JPEG, 82, out)
            it.recycle()
            out.toByteArray()
        }
    }

    /** Fallback: image decode, embedded artwork or a video frame. */
    private fun retrieverFrame(raw: String, px: Int): Bitmap? {
        val mime = if (raw.startsWith("/")) {
            MimeTypeMap.getSingleton().getMimeTypeFromExtension(File(raw).extension.lowercase())
        } else {
            resolver.getType(Uri.parse(raw))
        } ?: ""
        if (mime.startsWith("image/")) {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            openStream(raw)?.use { BitmapFactory.decodeStream(it, null, bounds) }
            var sample = 1
            while (bounds.outWidth / (sample * 2) >= px && bounds.outHeight / (sample * 2) >= px) sample *= 2
            return openStream(raw)?.use {
                BitmapFactory.decodeStream(it, null, BitmapFactory.Options().apply { inSampleSize = sample })
            }
        }
        val r = MediaMetadataRetriever()
        try {
            if (raw.startsWith("/")) r.setDataSource(raw) else r.setDataSource(activity, Uri.parse(raw))
            r.embeddedPicture?.let { bytes ->
                return BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
            }
            val frame = r.getFrameAtTime(1_000_000) ?: r.frameAtTime ?: return null
            val scale = px.toFloat() / maxOf(frame.width, frame.height)
            if (scale >= 1f) return frame
            val scaled = Bitmap.createScaledBitmap(
                frame, (frame.width * scale).toInt().coerceAtLeast(1), (frame.height * scale).toInt().coerceAtLeast(1), true,
            )
            if (scaled != frame) frame.recycle()
            return scaled
        } finally {
            runCatching { r.release() }
        }
    }

    private fun openStream(raw: String) =
        if (raw.startsWith("/")) FileInputStream(raw) else resolver.openInputStream(Uri.parse(raw))

    private fun freeSpace(path: String): Long? {
        var f: File? = File(path)
        while (f != null && !f.exists()) f = f.parentFile
        return f?.let { StatFs(it.absolutePath).availableBytes }
    }

    // ------------------------------------------------------------- SAF folder

    @Suppress("DEPRECATION")
    private fun pickFolder(result: MethodChannel.Result) {
        if (pendingFolderResult != null) {
            result.error("busy", "folder picker already open", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
        }
        try {
            pendingFolderResult = result
            activity.startActivityForResult(intent, REQ_FOLDER)
        } catch (e: ActivityNotFoundException) {
            pendingFolderResult = null
            result.error("no_activity", e.message, null)
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQ_FOLDER) return
        val result = pendingFolderResult ?: return
        pendingFolderResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        try {
            resolver.takePersistableUriPermission(
                uri, Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION,
            )
            result.success(uri.toString())
        } catch (e: SecurityException) {
            result.error("permission_denied", e.message, null)
        }
    }

    // -------------------------------------------------------------- permissions

    private fun hasPermission(p: String) =
        ContextCompat.checkSelfPermission(activity, p) == PackageManager.PERMISSION_GRANTED

    private fun requestPermission(p: String, code: Int, callback: (Boolean) -> Unit) {
        if (hasPermission(p)) {
            callback(true)
            return
        }
        if (pendingPermission.containsKey(code)) {
            callback(false)
            return
        }
        pendingPermission[code] = callback
        activity.requestPermissions(arrayOf(p), code)
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        val callback = pendingPermission.remove(requestCode) ?: return
        callback(grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED)
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33) {
            result.success(androidx.core.app.NotificationManagerCompat.from(activity).areNotificationsEnabled())
            return
        }
        requestPermission(Manifest.permission.POST_NOTIFICATIONS, REQ_NOTIFICATIONS) { result.success(it) }
    }

    // ------------------------------------------------------------------- misc

    private fun openUrl(raw: String): Boolean {
        val uri = Uri.parse(raw)
        if (uri.scheme != "https" && uri.scheme != "http") return false
        return try {
            activity.startActivity(Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE))
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    @Suppress("DEPRECATION")
    private fun appInfo(): Map<String, String> {
        val info = activity.packageManager.getPackageInfo(activity.packageName, 0)
        val code = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else info.versionCode.toLong()
        return mapOf(
            "versionName" to (info.versionName ?: ""),
            "versionCode" to code.toString(),
            "sdkInt" to Build.VERSION.SDK_INT.toString(),
        )
    }

    private fun queryDisplayName(uri: Uri): String? = try {
        resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst() && !it.isNull(0)) it.getString(0) else null
        }
    } catch (e: Exception) {
        null
    }

    companion object {
        private const val APP_FOLDER = "MediaConvert"
        private const val BUFFER = 256 * 1024
        private const val REQ_FOLDER = 7101
        private const val REQ_NOTIFICATIONS = 7102
        private const val REQ_STORAGE = 7103

        private val ILLEGAL = Regex("[\\\\/:*?\"<>|\\u0000-\\u001F]")

        /** Defence in depth: Dart sanitises too. */
        fun sanitize(name: String): String {
            val cleaned = name.replace(ILLEGAL, "_").trim().trimStart('.').take(150)
            return cleaned.ifBlank { "file" }
        }

        fun uniqueFile(dir: File, name: String): File {
            var f = File(dir, name)
            if (!f.exists()) return f
            val dot = name.lastIndexOf('.')
            val base = if (dot > 0) name.substring(0, dot) else name
            val ext = if (dot > 0) name.substring(dot) else ""
            var i = 1
            while (f.exists()) f = File(dir, "$base ($i)$ext").also { i++ }
            return f
        }
    }
}
