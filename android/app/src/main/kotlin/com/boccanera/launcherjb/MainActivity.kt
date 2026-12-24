// ═══════════════════════════════════════════════════════════════════════════════════════════
//  LAUNCHER JB — la parte de Android (Kotlin)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  La app es Flutter (lib/). Acá está solo lo que Flutter no puede hacer solo:
//   · canal «launcherjb/sistema» (MethodChannel): listar las apps instaladas, su ícono, abrirlas,
//     su versión, «Información de la app», «Desinstalar», la próxima alarma, el navegador
//     predeterminado, la búsqueda de Google (texto, voz y Lens), bajar las notificaciones y el
//     WIDGET del Calendario JB (alojado con AppWidgetHost);
//   · canal «launcherjb/eventos» (EventChannel): avisa a Flutter cuando se instala, actualiza o
//     desinstala una app («apps») y cuando se toca el botón de inicio con el launcher abierto
//     («inicio»: vuelve a la pantalla del reloj).
//  Nada de esto lee datos de otras apps: solo lo que Android le muestra a cualquier launcher.
// ═══════════════════════════════════════════════════════════════════════════════════════════
package com.boccanera.launcherjb

import android.app.Activity
import android.app.AlarmManager
import android.app.role.RoleManager
import android.database.ContentObserver
import android.media.MediaMetadata
import android.media.session.MediaController
import android.media.browse.MediaBrowser
import android.media.session.PlaybackState
import android.os.Handler
import android.os.Looper
import android.appwidget.AppWidgetHost
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.View
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private var eventos: EventChannel.EventSink? = null
    private var receptor: BroadcastReceiver? = null
    private val hilo = Executors.newFixedThreadPool(2)

    // ── WIDGET DEL CALENDARIO (AppWidgetHost) ───────────────────────────────────────────
    private lateinit var widgetHost: AppWidgetHost
    private var resultadoWidget: MethodChannel.Result? = null
    private var idPendiente = -1

    // ── PANTALLA DE INICIO PREDETERMINADA ───────────────────────────────────────────────
    private var resultadoRol: MethodChannel.Result? = null

    // ── RESUMEN DE SERIE JB y «AHORA SUENA» ─────────────────────────────────────────────
    private var observador: ContentObserver? = null
    // «Ahora suena» SIN permisos especiales: el launcher se conecta al reproductor de Música JB y de
    // Música JB Nube (su «MediaBrowserService», el mismo que usan los autos y los relojes) y desde ahí
    // ve qué suena y lo controla. (Antes se usaba el «Acceso a notificaciones», pero Play Protect
    // bloquea instalar desde un APK cualquier app que lo declare: 24/12/2026.)
    private val navegadores = mutableMapOf<String, MediaBrowser>()
    private val controladores = mutableMapOf<String, MediaController>()
    private var controlador: MediaController? = null
    private val callbackMusica = object : MediaController.Callback() {
        override fun onPlaybackStateChanged(state: PlaybackState?) { eventos?.success("musica") }
        override fun onMetadataChanged(metadata: MediaMetadata?) { eventos?.success("musica") }
        override fun onSessionDestroyed() { eventos?.success("musica") }
    }

    // Transparente: detrás se ve el fondo del celular (Wallpaper Engine incluido).
    override fun getBackgroundMode(): BackgroundMode = BackgroundMode.transparent

    override fun onCreate(savedInstanceState: Bundle?) {
        widgetHost = AppWidgetHost(applicationContext, ID_HOST)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val m = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(m, "launcherjb/sistema").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "apps" -> hilo.execute { val l = listarApps(); runOnUiThread { result.success(l) } }
                    "icono" -> {
                        val p = call.argument<String>("paquete") ?: ""
                        val a = call.argument<String>("actividad")
                        val tam = call.argument<Int>("tam") ?: 144
                        hilo.execute { val b = icono(p, a, tam); runOnUiThread { result.success(b) } }
                    }
                    "abrir" -> result.success(abrir(call.argument<String>("paquete") ?: "", call.argument<String>("actividad")))
                    "version" -> result.success(version(call.argument<String>("paquete") ?: ""))
                    "info" -> result.success(lanzar(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + call.argument<String>("paquete")))))
                    "desinstalar" -> result.success(lanzar(Intent(Intent.ACTION_DELETE, Uri.parse("package:" + call.argument<String>("paquete")))))
                    "url" -> result.success(lanzar(Intent(Intent.ACTION_VIEW, Uri.parse(call.argument<String>("url")))))
                    "proximaAlarma" -> {
                        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        result.success(am.nextAlarmClock?.triggerTime)
                    }
                    "abrirAlarmas" -> result.success(lanzar(Intent(android.provider.AlarmClock.ACTION_SHOW_ALARMS)))
                    "navegador" -> result.success(navegador())
                    "busqueda" -> result.success(busqueda(call.argument<String>("tipo") ?: "texto"))
                    "notificaciones" -> result.success(bajarNotificaciones())
                    "ajustesInicio" -> result.success(lanzar(Intent(Settings.ACTION_HOME_SETTINGS)) || lanzar(Intent(Settings.ACTION_SETTINGS)))
                    "esInicio" -> result.success(esInicio())
                    "pedirInicio" -> pedirInicio(result)
                    "intentInicial" -> result.success(if (esAjustes(intent)) "ajustes" else "inicio")
                    "abrirCon" -> {
                        val i = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
                            .setComponent(ComponentName(call.argument<String>("paquete") ?: "", call.argument<String>("actividad") ?: ""))
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        (call.argument<Map<String, Any?>>("extras") ?: emptyMap()).forEach { (k, v) ->
                            when (v) {
                                is String -> i.putExtra(k, v)
                                is Boolean -> i.putExtra(k, v)
                                is Int -> i.putExtra(k, v)
                            }
                        }
                        result.success(lanzar(i))
                    }
                    "resumen" -> hilo.execute { val r = leerResumen(); runOnUiThread { result.success(r) } }
                    "musica" -> result.success(musica())
                    "musicaAccion" -> result.success(musicaAccion(call.argument<String>("accion") ?: ""))
                    "permisoMusica" -> result.success(false) // (ya no hace falta ningún permiso)
                    "widgetDisponible" -> result.success(proveedorCalendario() != null)
                    "widgetId" -> result.success(widgetListo())
                    "widgetPreparar" -> prepararWidget(result)
                    "widgetQuitar" -> {
                        val id = guardado()
                        if (id > 0) widgetHost.deleteAppWidgetId(id)
                        guardar(-1)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("error", e.message, null)
            }
        }
        EventChannel(m, "launcherjb/eventos").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                eventos = sink
                escucharApps()
                escucharResumen()
                escucharMusica()
            }
            override fun onCancel(arguments: Any?) {
                eventos = null
                receptor?.let { runCatching { unregisterReceiver(it) } }
                receptor = null
            }
        })
        flutterEngine.platformViewsController.registry.registerViewFactory("launcherjb/widget", FabricaWidget())
    }

    override fun onStart() {
        super.onStart()
        runCatching { widgetHost.startListening() }
        if (eventos != null) escucharMusica()
    }

    override fun onStop() {
        super.onStop()
        runCatching { widgetHost.stopListening() }
        // (con el launcher fuera de pantalla no se queda conectado al reproductor)
        soltarMusica()
    }

    // Botón de inicio con el launcher ya abierto: volver a la pantalla del reloj.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (esAjustes(intent)) eventos?.success("ajustes")
        else if (intent.action == Intent.ACTION_MAIN) eventos?.success("inicio")
    }

    /// ¿Se abrió con el ícono «Launcher JB» del cajón? (el alias .Ajustes del manifiesto)
    private fun esAjustes(i: Intent?): Boolean = i?.component?.className?.endsWith(".Ajustes") == true

    /// La ventana del sistema «¿Usar Launcher JB como app de inicio?» (Android 10 o más). Si el
    /// celular no la tiene (o ya se rechazó), abre los ajustes donde se elige a mano.
    private fun pedirInicio(result: MethodChannel.Result) {
        if (esInicio()) { result.success(true); return }
        if (Build.VERSION.SDK_INT >= 29) {
            val rm = getSystemService(RoleManager::class.java)
            if (rm != null && rm.isRoleAvailable(RoleManager.ROLE_HOME) && !rm.isRoleHeld(RoleManager.ROLE_HOME)) {
                try {
                    resultadoRol = result
                    @Suppress("DEPRECATION")
                    startActivityForResult(rm.createRequestRoleIntent(RoleManager.ROLE_HOME), PEDIR_ROL)
                    return
                } catch (e: Exception) {
                    resultadoRol = null
                }
            }
        }
        abrirAjustesDeInicio()
        result.success(false)
    }

    private fun abrirAjustesDeInicio(): Boolean =
        lanzar(Intent(Settings.ACTION_HOME_SETTINGS)) ||
            lanzar(Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS)) ||
            lanzar(Intent(Settings.ACTION_SETTINGS))

    // ── RESUMEN DE SERIE JB (solo lectura) ───────────────────────────────────────────────
    /// {estado: "ok" | "sinPermiso" | "noInstalada" | "error", json}
    private fun leerResumen(): Map<String, Any?> {
        if (runCatching { packageManager.getPackageInfo(PAQUETE_SERIE, 0) }.isFailure) return mapOf("estado" to "noInstalada")
        if (checkSelfPermission(PERMISO_RESUMEN) != PackageManager.PERMISSION_GRANTED) return mapOf("estado" to "sinPermiso")
        return try {
            contentResolver.query(URI_RESUMEN, null, null, null, null)?.use { c ->
                if (c.moveToFirst()) mapOf("estado" to "ok", "json" to c.getString(0)) else mapOf("estado" to "error")
            } ?: mapOf("estado" to "viejo") // Serie JB sin el resumen (versión anterior)
        } catch (e: SecurityException) {
            mapOf("estado" to "sinPermiso")
        } catch (e: Exception) {
            mapOf("estado" to "error")
        }
    }

    private fun escucharResumen() {
        if (observador != null) return
        val o = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) { eventos?.success("resumen") }
        }
        runCatching { contentResolver.registerContentObserver(URI_RESUMEN, true, o) }.onSuccess { observador = o }
    }

    // ── AHORA SUENA ──────────────────────────────────────────────────────────────────────
    /// Se conecta a los reproductores JB instalados (los que tienen su servicio de música).
    private fun escucharMusica() {
        for (p in PAQUETES_MUSICA) {
            if (navegadores.containsKey(p)) continue
            val s = runCatching {
                packageManager.queryIntentServices(Intent("android.media.browse.MediaBrowserService").setPackage(p), 0).firstOrNull()
            }.getOrNull() ?: continue
            val comp = ComponentName(s.serviceInfo.packageName, s.serviceInfo.name)
            lateinit var nav: MediaBrowser
            nav = MediaBrowser(this, comp, object : MediaBrowser.ConnectionCallback() {
                override fun onConnected() {
                    runCatching {
                        val c = MediaController(this@MainActivity, nav.sessionToken)
                        c.registerCallback(callbackMusica, Handler(Looper.getMainLooper()))
                        controladores[p] = c
                        elegir()
                        eventos?.success("musica")
                    }
                }
                override fun onConnectionFailed() { navegadores.remove(p) }
                override fun onConnectionSuspended() {
                    controladores.remove(p)?.unregisterCallback(callbackMusica)
                    elegir()
                    eventos?.success("musica")
                }
            }, null)
            navegadores[p] = nav
            runCatching { nav.connect() }.onFailure { navegadores.remove(p) }
        }
    }

    private fun soltarMusica() {
        controladores.values.forEach { runCatching { it.unregisterCallback(callbackMusica) } }
        controladores.clear()
        navegadores.values.forEach { runCatching { it.disconnect() } }
        navegadores.clear()
        controlador = null
    }

    /// El reproductor que importa: el que está sonando; si ninguno, el que tiene un tema cargado.
    private fun elegir() {
        val l = controladores.values
        controlador = l.firstOrNull { it.playbackState?.state == PlaybackState.STATE_PLAYING }
            ?: l.firstOrNull { it.metadata?.getString(MediaMetadata.METADATA_KEY_TITLE) != null }
    }

    private fun musica(): Map<String, Any?> {
        if (navegadores.isEmpty()) escucharMusica()
        elegir()
        val c = controlador ?: return mapOf("permiso" to true)
        val md = c.metadata
        val st = c.playbackState
        val arte = md?.getBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART) ?: md?.getBitmap(MediaMetadata.METADATA_KEY_ART)
        val bytes = arte?.let {
            val esc = Bitmap.createScaledBitmap(it, 192, (192f * it.height / it.width.coerceAtLeast(1)).toInt().coerceAtLeast(1), true)
            ByteArrayOutputStream().also { o -> esc.compress(Bitmap.CompressFormat.JPEG, 88, o) }.toByteArray()
        }
        val nombreApp = runCatching { packageManager.getApplicationLabel(packageManager.getApplicationInfo(c.packageName, 0)).toString() }.getOrNull()
        return mapOf(
            "permiso" to true,
            "paquete" to c.packageName,
            "app" to nombreApp,
            "titulo" to md?.getString(MediaMetadata.METADATA_KEY_TITLE),
            "artista" to (md?.getString(MediaMetadata.METADATA_KEY_ARTIST) ?: md?.getString(MediaMetadata.METADATA_KEY_ALBUM_ARTIST)),
            "album" to md?.getString(MediaMetadata.METADATA_KEY_ALBUM),
            "duracion" to md?.getLong(MediaMetadata.METADATA_KEY_DURATION),
            "posicion" to st?.position,
            "velocidad" to st?.playbackSpeed?.toDouble(),
            "actualizado" to st?.lastPositionUpdateTime,
            "reloj" to android.os.SystemClock.elapsedRealtime(),
            "sonando" to (st?.state == PlaybackState.STATE_PLAYING),
            "arte" to bytes,
        )
    }

    private fun musicaAccion(a: String): Boolean {
        val t = controlador?.transportControls ?: return false
        when (a) {
            "play" -> t.play()
            "pausa" -> t.pause()
            "siguiente" -> t.skipToNext()
            "anterior" -> t.skipToPrevious()
            "abrir" -> return controlador?.sessionActivity?.let { runCatching { it.send() }.isSuccess }
                ?: abrir(controlador!!.packageName, null)
            else -> return false
        }
        return true
    }

    override fun onDestroy() {
        receptor?.let { runCatching { unregisterReceiver(it) } }
        observador?.let { runCatching { contentResolver.unregisterContentObserver(it) } }
        soltarMusica()
        hilo.shutdown()
        super.onDestroy()
    }

    // ── APPS ─────────────────────────────────────────────────────────────────────────────
    private fun listarApps(): List<Map<String, String>> {
        val i = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val pm = packageManager
        return pm.queryIntentActivities(i, 0)
            .filter { it.activityInfo.packageName != packageName }
            .map {
                mapOf(
                    "paquete" to it.activityInfo.packageName,
                    "actividad" to it.activityInfo.name,
                    "nombre" to (it.loadLabel(pm)?.toString() ?: it.activityInfo.packageName),
                )
            }
    }

    private fun icono(paquete: String, actividad: String?, tam: Int): ByteArray? = runCatching {
        val pm = packageManager
        val d = if (actividad != null) pm.getActivityIcon(ComponentName(paquete, actividad)) else pm.getApplicationIcon(paquete)
        val bmp = Bitmap.createBitmap(tam, tam, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        d.setBounds(0, 0, tam, tam)
        d.draw(c)
        val out = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
        bmp.recycle()
        out.toByteArray()
    }.getOrNull()

    private fun abrir(paquete: String, actividad: String?): Boolean {
        val i = if (actividad != null) {
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER).setComponent(ComponentName(paquete, actividad))
        } else {
            packageManager.getLaunchIntentForPackage(paquete) ?: return false
        }
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
        return lanzar(i)
    }

    private fun lanzar(i: Intent): Boolean = try {
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(i)
        true
    } catch (e: ActivityNotFoundException) {
        false
    } catch (e: SecurityException) {
        false
    }

    /** Versión instalada: {codigo, nombre}, o null si la app no está. */
    private fun version(paquete: String): Map<String, Any>? = try {
        val p = packageManager.getPackageInfo(paquete, 0)
        val codigo = if (Build.VERSION.SDK_INT >= 28) p.longVersionCode else @Suppress("DEPRECATION") p.versionCode.toLong()
        mapOf("codigo" to codigo, "nombre" to (p.versionName ?: ""))
    } catch (e: PackageManager.NameNotFoundException) {
        null
    }

    private fun navegador(): Map<String, String>? {
        val r = packageManager.resolveActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com")), PackageManager.MATCH_DEFAULT_ONLY)
        val p = r?.activityInfo?.packageName ?: return null
        if (p == "android") return null // (no hay uno elegido: Android preguntaría)
        val l = packageManager.getLaunchIntentForPackage(p) ?: return null
        return mapOf("paquete" to p, "actividad" to (l.component?.className ?: ""))
    }

    private fun busqueda(tipo: String): Boolean = when (tipo) {
        "voz" -> lanzar(Intent("android.speech.action.WEB_SEARCH")) ||
            lanzar(Intent(Intent.ACTION_VOICE_COMMAND))
        "lens" -> lanzar(Intent(Intent.ACTION_VIEW, Uri.parse("googleapp://lens")).setPackage("com.google.android.googlequicksearchbox")) ||
            lanzar(Intent(Intent.ACTION_VIEW, Uri.parse("https://lens.google.com")))
        else -> lanzar(Intent("android.search.action.GLOBAL_SEARCH")) ||
            lanzar(Intent(Intent.ACTION_WEB_SEARCH)) ||
            lanzar(Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com")))
    }

    @Suppress("WrongConstant")
    private fun bajarNotificaciones(): Boolean = try {
        val sb = getSystemService("statusbar")
        sb.javaClass.getMethod("expandNotificationsPanel").invoke(sb)
        true
    } catch (e: Exception) {
        false
    }

    private fun esInicio(): Boolean {
        val r = packageManager.resolveActivity(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME), PackageManager.MATCH_DEFAULT_ONLY)
        return r?.activityInfo?.packageName == packageName
    }

    private fun escucharApps() {
        if (receptor != null) return
        val r = object : BroadcastReceiver() {
            override fun onReceive(c: Context?, i: Intent?) {
                eventos?.success("apps")
            }
        }
        val f = IntentFilter().apply {
            addAction(Intent.ACTION_PACKAGE_ADDED)
            addAction(Intent.ACTION_PACKAGE_REMOVED)
            addAction(Intent.ACTION_PACKAGE_REPLACED)
            addAction(Intent.ACTION_PACKAGE_CHANGED)
            addDataScheme("package")
        }
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(r, f, Context.RECEIVER_EXPORTED) else registerReceiver(r, f)
        receptor = r
    }

    // ── WIDGET DEL CALENDARIO JB ─────────────────────────────────────────────────────────
    //  El widget del mes de Serie JB (com.boccanera.seriejb.WidgetCalendario) se muestra DENTRO de
    //  la página del Calendario. Android pide permiso una sola vez («¿Permitir que Launcher JB cree
    //  widgets?»); el número del widget queda guardado y se reusa.
    private fun proveedorCalendario(): AppWidgetProviderInfo? =
        AppWidgetManager.getInstance(this).installedProviders.firstOrNull {
            it.provider.packageName == PAQUETE_SERIE && it.provider.className.endsWith("WidgetCalendario")
        }

    private fun guardado(): Int = getSharedPreferences("widget", MODE_PRIVATE).getInt("calendario", -1)
    private fun guardar(id: Int) = getSharedPreferences("widget", MODE_PRIVATE).edit().putInt("calendario", id).apply()

    /** El número del widget si ya está listo (permiso dado y de Serie JB), o -1. */
    private fun widgetListo(): Int {
        val id = guardado()
        if (id <= 0) return -1
        val info = AppWidgetManager.getInstance(this).getAppWidgetInfo(id) ?: return -1
        return if (info.provider.packageName == PAQUETE_SERIE) id else -1
    }

    private fun prepararWidget(result: MethodChannel.Result) {
        val ya = widgetListo()
        if (ya > 0) { result.success(ya); return }
        val prov = proveedorCalendario() ?: run { result.success(-1); return }
        val id = widgetHost.allocateAppWidgetId()
        if (AppWidgetManager.getInstance(this).bindAppWidgetIdIfAllowed(id, prov.provider)) {
            guardar(id)
            result.success(id)
            return
        }
        resultadoWidget = result
        idPendiente = id
        val i = Intent(AppWidgetManager.ACTION_APPWIDGET_BIND)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_PROVIDER, prov.provider)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(i, PEDIR_WIDGET)
        } catch (e: Exception) {
            widgetHost.deleteAppWidgetId(id)
            resultadoWidget = null
            result.success(-1)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == PEDIR_ROL) {
            val r = resultadoRol
            resultadoRol = null
            val ok = esInicio()
            // (rechazado, o HyperOS no mostró la ventana: los ajustes donde se elige a mano)
            if (!ok) abrirAjustesDeInicio()
            r?.success(ok)
            return
        }
        if (requestCode != PEDIR_WIDGET) return
        val r = resultadoWidget ?: return
        resultadoWidget = null
        if (resultCode == Activity.RESULT_OK) {
            guardar(idPendiente)
            r.success(idPendiente)
        } else {
            widgetHost.deleteAppWidgetId(idPendiente)
            r.success(-1)
        }
        idPendiente = -1
    }

    /** Dibuja el widget alojado adentro de Flutter (AndroidView «launcherjb/widget»). */
    private inner class FabricaWidget : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
        override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
            val id = ((args as? Map<*, *>)?.get("id") as? Number)?.toInt() ?: guardado()
            val info = AppWidgetManager.getInstance(this@MainActivity).getAppWidgetInfo(id)
            val vista: View = if (info != null) {
                widgetHost.createView(this@MainActivity, id, info).also { v ->
                    v.addOnLayoutChangeListener { _, l, t, r, b, _, _, _, _ ->
                        val d = resources.displayMetrics.density
                        val w = ((r - l) / d).toInt()
                        val h = ((b - t) / d).toInt()
                        if (w > 0 && h > 0) {
                            val o = Bundle().apply {
                                putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, w)
                                putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, w)
                                putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, h)
                                putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, h)
                            }
                            runCatching { AppWidgetManager.getInstance(this@MainActivity).updateAppWidgetOptions(id, o) }
                        }
                    }
                }
            } else {
                View(this@MainActivity)
            }
            return object : PlatformView {
                override fun getView(): View = vista
                override fun dispose() {}
            }
        }
    }

    companion object {
        private const val ID_HOST = 4126
        private const val PEDIR_WIDGET = 77
        private const val PAQUETE_SERIE = "com.boccanera.seriejb"
        private const val PEDIR_ROL = 78
        private val PAQUETES_MUSICA = listOf("app.musica.reproductor", "app.musica.nube")
        private const val PERMISO_RESUMEN = "com.boccanera.seriejb.permiso.RESUMEN"
        private val URI_RESUMEN: Uri = Uri.parse("content://com.boccanera.seriejb.resumen/todo")
    }
}
