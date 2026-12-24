// «AHORA SUENA»: recibe el aviso que mandan Música JB y Música JB Nube cada vez que cambia la
// canción o se pausa (AvisoLauncher.kt en esos repos). Lo guarda (sobrevive a que el launcher se
// cierre) y avisa a la pantalla. No hace falta ningún permiso: es un mensaje directo de esas apps a
// este paquete. Como cualquier app podría mandarlo, solo se acepta de los paquetes de música JB,
// con textos cortos y una carátula chica; lo peor que puede pasar es que se vea otro título.
package com.boccanera.launcherjb

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Base64

class ReceptorMusica : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        if (i.action != ACCION) return
        val paquete = i.getStringExtra("paquete") ?: return
        if (paquete !in PAQUETES) return
        fun corto(k: String) = i.getStringExtra(k)?.take(200)
        val arte = i.getByteArrayExtra("arte")?.takeIf { it.size <= 300_000 }
        c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString("paquete", paquete)
            .putBoolean("hay", i.getBooleanExtra("hay", true))
            .putString("titulo", corto("titulo"))
            .putString("artista", corto("artista"))
            .putString("album", corto("album"))
            .putBoolean("sonando", i.getBooleanExtra("sonando", false))
            .putLong("pos", i.getLongExtra("pos", 0L).coerceAtLeast(0L))
            .putLong("dur", i.getLongExtra("dur", 0L).coerceAtLeast(0L))
            .putLong("cuando", System.currentTimeMillis())
            .putString("arte", arte?.let { Base64.encodeToString(it, Base64.NO_WRAP) })
            .apply()
        alCambiar?.invoke()
    }

    companion object {
        const val ACCION = "com.boccanera.launcherjb.AHORA_SUENA"
        const val PREFS = "ahora_suena"
        val PAQUETES = setOf("app.musica.reproductor", "app.musica.nube")

        /** La pantalla abierta, para refrescar la tarjeta al instante. */
        @JvmStatic var alCambiar: (() -> Unit)? = null
    }
}
