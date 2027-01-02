package fr.jmezes.kastideo

import android.app.NotificationChannel
import android.app.PendingIntent
import android.app.NotificationManager
import android.app.UiModeManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.graphics.Bitmap
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.Rational
import android.util.Size
import android.app.PictureInPictureParams
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.speech.RecognizerIntent
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.view.inputmethod.EditorInfo
import android.widget.EditText
import android.widget.FrameLayout
import android.text.InputType
import android.app.AlertDialog
import android.view.inputmethod.InputMethodManager
import androidx.core.app.NotificationCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

/// Pont entre Flutter et Android : détection du téléviseur, dossiers, luminosité, notifications,
/// installation des mises à jour (APK) et verrou multicast pour la recherche des appareils Cast.
class MainActivity : FlutterActivity() {
    private var multicastLock: WifiManager.MulticastLock? = null
    private var pendingGallery: MethodChannel.Result? = null
    private var pipArmed = false
    private var pendingDictation: MethodChannel.Result? = null

    companion object {
        private var channel: MethodChannel? = null

        /// Action de la notification de lecture (pause, arrêt) renvoyée à Flutter.
        fun deliver(action: String) {
            Handler(Looper.getMainLooper()).post { channel?.invokeMethod("playbackAction", action) }
        }
    }

    private fun enterPip(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            enterPictureInPictureMode(PictureInPictureParams.Builder().setAspectRatio(Rational(16, 9)).build())
        } catch (_: Exception) {
            false
        }
    }

    /// Quand la lecture vidéo est « armée », quitter l'application (bouton Accueil) ouvre l'image dans l'image.
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (pipArmed) enterPip()
    }

    override fun onPictureInPictureModeChanged(isInPictureInPictureMode: Boolean, newConfig: Configuration) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        channel?.invokeMethod("pipChanged", isInPictureInPictureMode)
    }

    /// Architecture de CE processus : sur un boîtier 64 bits qui fait tourner l'APK 32 bits, c'est armeabi-v7a
    /// (Build.SUPPORTED_ABIS donnerait arm64-v8a et la mise à jour téléchargerait le mauvais APK).
    private fun processAbi(): String {
        val abis = if (android.os.Process.is64Bit()) Build.SUPPORTED_64_BIT_ABIS else Build.SUPPORTED_32_BIT_ABIS
        return abis.firstOrNull() ?: Build.SUPPORTED_ABIS.firstOrNull() ?: ""
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fr.jmezes.kastideo/device")
        channel!!.setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "isTv" -> result.success(isTelevision())
                        "playbackStart" -> {
                            PlaybackService.start(this, call.argument<String>("title") ?: "", call.argument<Boolean>("playing") ?: true)
                            result.success(null)
                        }
                        "playbackStop" -> {
                            PlaybackService.stop(this)
                            result.success(null)
                        }
                        "pipArm" -> {
                            pipArmed = call.argument<Boolean>("armed") ?: false
                            result.success(null)
                        }
                        "pipEnter" -> result.success(enterPip())
                        "abi" -> result.success(processAbi())
                        "mediaFolder" -> {
                            val dir = getExternalFilesDir(Environment.DIRECTORY_MOVIES) ?: filesDir
                            dir.mkdirs()
                            result.success(dir.absolutePath)
                        }
                        "nativeLibraryDir" -> result.success(applicationInfo.nativeLibraryDir)
                        "brightness" -> {
                            val value = window.attributes.screenBrightness
                            result.success(if (value < 0) 0.5 else value.toDouble())
                        }
                        "setBrightness" -> {
                            val level = (call.argument<Double>("level") ?: -1.0).toFloat()
                            val params = window.attributes
                            params.screenBrightness = if (level < 0) -1f else level.coerceIn(0.02f, 1f)
                            window.attributes = params
                            result.success(null)
                        }
                        "canInstall" -> result.success(
                            Build.VERSION.SDK_INT < Build.VERSION_CODES.O || packageManager.canRequestPackageInstalls()
                        )
                        "openInstallSettings" -> {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName")
                            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(null)
                        }
                        "installApk" -> {
                            val path = call.argument<String>("path") ?: ""
                            result.success(installApk(path))
                        }
                        "openUrl" -> {
                            val url = call.argument<String>("url") ?: ""
                            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                            result.success(true)
                        }
                        "notify" -> {
                            notify(call.argument<String>("title") ?: "", call.argument<String>("body") ?: "")
                            result.success(null)
                        }
                        "requestNotifications" -> {
                            if (Build.VERSION.SDK_INT >= 33 &&
                                checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                            ) {
                                requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 1001)
                            }
                            result.success(null)
                        }
                        "showKeyboard" -> {
                            showKeyboard()
                            result.success(null)
                        }
                        "textInput" -> textInput(
                            call.argument<String>("title") ?: "",
                            call.argument<String>("text") ?: "",
                            call.argument<String>("hint") ?: "",
                            call.argument<String>("ok") ?: "OK",
                            call.argument<String>("cancel") ?: "Annuler",
                            call.argument<String>("keyboard") ?: "",
                            result
                        )
                        "voiceAvailable" -> result.success(voiceAvailable())
                        "dictate" -> dictate(call.argument<String>("language") ?: "", result)
                        "galleryStatus" -> result.success(galleryStatus())
                        "galleryRequest" -> requestGallery(result)
                        "galleryAlbums" -> inBackground(result) { galleryAlbums() }
                        "galleryVideos" -> {
                            val albums = call.argument<List<String>>("albums") ?: emptyList()
                            inBackground(result) { galleryVideos(albums) }
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("device", e.message, null)
                }
            }
        acquireMulticast()
    }

    /// Clavier virtuel forcé : sur Android TV, la télécommande compte comme un clavier physique et Android ignore la
    /// demande normale de Flutter (le clavier ne s'ouvre jamais sans clavier branché).
    private fun showKeyboard() {
        Handler(Looper.getMainLooper()).postDelayed({
            try {
                val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
                val view: View = currentFocus ?: window.decorView
                view.requestFocus()
                @Suppress("DEPRECATION")
                val shown = imm.showSoftInput(view, InputMethodManager.SHOW_FORCED)
                if (!shown) {
                    @Suppress("DEPRECATION")
                    imm.toggleSoftInput(InputMethodManager.SHOW_FORCED, 0)
                }
            } catch (_: Exception) {
            }
        }, 180)
    }

    /// Saisie de texte dans une fenêtre Android (champ natif) : sur Android TV, c'est le seul moyen sûr d'obtenir le
    /// clavier virtuel du boîtier (Gboard, Leanback, Fire TV…), qui s'ouvre avec le champ. Renvoie le texte, ou null si annulé.
    private fun textInput(title: String, text: String, hint: String, ok: String, cancel: String, keyboard: String, result: MethodChannel.Result) {
        var answered = false
        fun answer(value: String?) {
            if (answered) return
            answered = true
            result.success(value)
        }
        val edit = EditText(this).apply {
            setText(text)
            setSelection(text.length)
            this.hint = hint
            isSingleLine = true
            inputType = InputType.TYPE_CLASS_TEXT
            imeOptions = EditorInfo.IME_ACTION_DONE or EditorInfo.IME_FLAG_NO_EXTRACT_UI
        }
        val box = FrameLayout(this).apply {
            val pad = (20 * resources.displayMetrics.density).toInt()
            setPadding(pad, pad / 2, pad, 0)
            addView(edit)
        }
        val builder = AlertDialog.Builder(this, android.R.style.Theme_DeviceDefault_Dialog_Alert)
            .setTitle(title)
            .setView(box)
            .setPositiveButton(ok) { _, _ -> answer(edit.text.toString()) }
            .setNegativeButton(cancel) { _, _ -> answer(null) }
            .setOnCancelListener { answer(null) }
        // « Clavier Kastideo » : secours quand le clavier du boîtier ne s'ouvre pas (Kastideo affiche le sien).
        if (keyboard.isNotEmpty()) builder.setNeutralButton(keyboard) { _, _ -> answer("\u0001kastideo-keyboard\u0001" + edit.text.toString()) }
        val dialog = builder.create()
        edit.setOnEditorActionListener { _, _, _ ->
            answer(edit.text.toString())
            dialog.dismiss()
            true
        }
        dialog.window?.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE)
        dialog.setOnShowListener {
            edit.requestFocus()
            Handler(Looper.getMainLooper()).postDelayed({
                try {
                    val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
                    @Suppress("DEPRECATION")
                    if (!imm.showSoftInput(edit, InputMethodManager.SHOW_FORCED)) imm.toggleSoftInput(InputMethodManager.SHOW_FORCED, 0)
                } catch (_: Exception) {
                }
            }, 150)
        }
        dialog.setOnDismissListener { answer(null) }
        dialog.show()
    }

    // MARK: Dictée vocale (service de reconnaissance du système : Google, opérateur…)

    private fun speechIntent(language: String): Intent {
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_WEB_SEARCH)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
        if (language.isNotEmpty()) intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, language)
        return intent
    }

    private fun voiceAvailable(): Boolean = try {
        packageManager.queryIntentActivities(speechIntent(""), 0).isNotEmpty()
    } catch (_: Exception) {
        false
    }

    private fun dictate(language: String, result: MethodChannel.Result) {
        pendingDictation?.success(null)
        pendingDictation = result
        try {
            startActivityForResult(speechIntent(language), 1003)
        } catch (e: Exception) {
            pendingDictation = null
            result.success(null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 1003) {
            val text = if (resultCode == RESULT_OK) data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() else null
            pendingDictation?.success(text)
            pendingDictation = null
        }
    }

    /// Touche Recherche ou micro de la télécommande (quand le boîtier ne la réserve pas à son assistant).
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if ((event.keyCode == KeyEvent.KEYCODE_SEARCH || event.keyCode == KeyEvent.KEYCODE_VOICE_ASSIST) && isTelevision()) {
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) channel?.invokeMethod("voiceKey", null)
            return true
        }
        return super.dispatchKeyEvent(event)
    }

    override fun onSearchRequested(): Boolean {
        channel?.invokeMethod("voiceKey", null)
        return true
    }

    // MARK: Galerie (vidéos du téléphone, lues avec MediaStore)

    private fun galleryPermissions(): Array<String> = when {
        Build.VERSION.SDK_INT >= 34 -> arrayOf(
            android.Manifest.permission.READ_MEDIA_VIDEO,
            "android.permission.READ_MEDIA_VISUAL_USER_SELECTED"
        )
        Build.VERSION.SDK_INT >= 33 -> arrayOf(android.Manifest.permission.READ_MEDIA_VIDEO)
        else -> arrayOf(android.Manifest.permission.READ_EXTERNAL_STORAGE)
    }

    private fun granted(permission: String) =
        checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    /// granted : toutes les vidéos ; limited : seulement celles choisies (Android 14) ; denied : aucune.
    private fun galleryStatus(): String {
        if (Build.VERSION.SDK_INT >= 34) {
            if (granted(android.Manifest.permission.READ_MEDIA_VIDEO)) return "granted"
            if (granted("android.permission.READ_MEDIA_VISUAL_USER_SELECTED")) return "limited"
            return "denied"
        }
        return if (granted(galleryPermissions()[0])) "granted" else "denied"
    }

    private fun requestGallery(result: MethodChannel.Result) {
        pendingGallery?.success(galleryStatus())
        pendingGallery = result
        requestPermissions(galleryPermissions(), 1002)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 1002) {
            pendingGallery?.success(galleryStatus())
            pendingGallery = null
        }
    }

    private fun inBackground(result: MethodChannel.Result, work: () -> Any?) {
        Thread {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("gallery", e.message, null) }
            }
        }.start()
    }

    private fun videoCollection(): Uri =
        if (Build.VERSION.SDK_INT >= 29) MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        else MediaStore.Video.Media.EXTERNAL_CONTENT_URI

    private fun galleryAlbums(): List<Map<String, Any>> {
        if (galleryStatus() == "denied") return emptyList()
        val counts = LinkedHashMap<String, Pair<String, Int>>()
        val projection = arrayOf(MediaStore.Video.Media.BUCKET_ID, MediaStore.Video.Media.BUCKET_DISPLAY_NAME)
        contentResolver.query(videoCollection(), projection, null, null, null)?.use { cursor ->
            val idCol = cursor.getColumnIndexOrThrow(MediaStore.Video.Media.BUCKET_ID)
            val nameCol = cursor.getColumnIndexOrThrow(MediaStore.Video.Media.BUCKET_DISPLAY_NAME)
            while (cursor.moveToNext()) {
                val id = cursor.getString(idCol) ?: continue
                val name = cursor.getString(nameCol) ?: "?"
                val old = counts[id]
                counts[id] = Pair(name, (old?.second ?: 0) + 1)
            }
        }
        return counts.map { mapOf("id" to it.key, "name" to it.value.first, "count" to it.value.second) }
            .sortedBy { (it["name"] as String).lowercase() }
    }

    private fun galleryVideos(albums: List<String>): List<Map<String, Any?>> {
        if (galleryStatus() == "denied") return emptyList()
        val thumbs = File(cacheDir, "galerie").apply { mkdirs() }
        val projection = arrayOf(
            MediaStore.Video.Media._ID,
            MediaStore.Video.Media.DISPLAY_NAME,
            MediaStore.Video.Media.BUCKET_DISPLAY_NAME,
            MediaStore.Video.Media.DATE_TAKEN,
            MediaStore.Video.Media.DATE_ADDED,
            MediaStore.Video.Media.DURATION,
            MediaStore.Video.Media.DATA
        )
        var selection: String? = null
        var args: Array<String>? = null
        if (albums.isNotEmpty()) {
            selection = MediaStore.Video.Media.BUCKET_ID + " IN (" + albums.joinToString(",") { "?" } + ")"
            args = albums.toTypedArray()
        }
        val list = ArrayList<Map<String, Any?>>()
        contentResolver.query(videoCollection(), projection, selection, args, MediaStore.Video.Media.DATE_ADDED + " DESC")?.use { c ->
            val idCol = c.getColumnIndexOrThrow(MediaStore.Video.Media._ID)
            val nameCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.DISPLAY_NAME)
            val bucketCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.BUCKET_DISPLAY_NAME)
            val takenCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.DATE_TAKEN)
            val addedCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.DATE_ADDED)
            val durCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.DURATION)
            val dataCol = c.getColumnIndexOrThrow(MediaStore.Video.Media.DATA)
            while (c.moveToNext()) {
                val id = c.getLong(idCol)
                val uri = Uri.withAppendedPath(videoCollection(), id.toString())
                val taken = c.getLong(takenCol)
                val date = if (taken > 0) taken else c.getLong(addedCol) * 1000
                list.add(
                    mapOf(
                        "id" to id.toString(),
                        "name" to (c.getString(nameCol) ?: ""),
                        "bucket" to (c.getString(bucketCol) ?: ""),
                        "date" to date,
                        "duration" to c.getLong(durCol),
                        "path" to (c.getString(dataCol) ?: ""),
                        "uri" to uri.toString(),
                        "thumb" to thumbnail(uri, id, thumbs)
                    )
                )
            }
        }
        list.sortByDescending { (it["date"] as Long) }
        return list
    }

    /// Miniature JPEG gardée dans le cache de l'application (vide si Android n'en fournit pas).
    private fun thumbnail(uri: Uri, id: Long, folder: File): String {
        val file = File(folder, "$id.jpg")
        if (file.exists() && file.length() > 0) return file.absolutePath
        return try {
            val bitmap: Bitmap? = if (Build.VERSION.SDK_INT >= 29) {
                contentResolver.loadThumbnail(uri, Size(480, 480), null)
            } else {
                @Suppress("DEPRECATION")
                MediaStore.Video.Thumbnails.getThumbnail(contentResolver, id, MediaStore.Video.Thumbnails.MINI_KIND, null)
            }
            if (bitmap == null) "" else {
                file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 80, it) }
                file.absolutePath
            }
        } catch (_: Exception) {
            ""
        }
    }

    private fun isTelevision(): Boolean {
        val ui = getSystemService(Context.UI_MODE_SERVICE) as UiModeManager
        if (ui.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION) return true
        val pm = packageManager
        // Sans écran tactile : appareil commandé à la télécommande.
        if (!pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN)) return true
        return pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK) ||
            pm.hasSystemFeature("android.hardware.type.television") ||
            (!pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN) && pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK_ONLY))
    }

    /// Installe l'APK téléchargé avec l'installateur de paquets d'Android (session PackageInstaller : aucun
    /// fournisseur de fichiers, aucune application tierce) ; Android demande une confirmation à l'utilisateur.
    /// Renvoie "" si l'installation est lancée, sinon le motif de l'échec.
    private fun installApk(path: String): String {
        val file = File(path)
        if (!file.exists()) return "fichier introuvable : $path"
        try {
            val installer = packageManager.packageInstaller
            val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
            }
            val id = installer.createSession(params)
            installer.openSession(id).use { session ->
                FileInputStream(file).use { input ->
                    session.openWrite("kastideo.apk", 0, file.length()).use { out ->
                        input.copyTo(out)
                        session.fsync(out)
                    }
                }
                val intent = Intent(this, InstallReceiver::class.java).setAction(InstallReceiver.ACTION)
                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                    (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0)
                val pending = PendingIntent.getBroadcast(this, id, intent, flags)
                session.commit(pending.intentSender)
            }
            return ""
        } catch (e: Exception) {
            // Repli : ouverture classique de l'APK.
            return try {
                val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
                val intent = Intent(Intent.ACTION_VIEW)
                    .setDataAndType(uri, "application/vnd.android.package-archive")
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                ""
            } catch (e2: Exception) {
                "${e.javaClass.simpleName}: ${e.message} / ${e2.javaClass.simpleName}: ${e2.message}"
            }
        }
    }

    private fun notify(title: String, body: String) {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel("kastideo", "Kastideo", NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
        val open = PendingIntentHelper.open(this)
        val notification = NotificationCompat.Builder(this, "kastideo")
            .setSmallIcon(R.drawable.ic_stat)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setContentIntent(open)
            .build()
        manager.notify((System.currentTimeMillis() % Int.MAX_VALUE).toInt(), notification)
    }

    /// Android filtre les paquets multicast tant qu'un verrou n'est pas tenu : nécessaire pour trouver les Chromecast.
    private fun acquireMulticast() {
        try {
            val wifi = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            multicastLock = wifi.createMulticastLock("kastideo-mdns").apply {
                setReferenceCounted(false)
                acquire()
            }
        } catch (_: Exception) {
        }
    }

    override fun onDestroy() {
        try {
            multicastLock?.release()
        } catch (_: Exception) {
        }
        super.onDestroy()
    }
}

object PendingIntentHelper {
    fun open(context: Context): android.app.PendingIntent {
        val intent = Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return android.app.PendingIntent.getActivity(
            context, 0, intent,
            android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
        )
    }
}
