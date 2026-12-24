// «Ahora suena»: Android solo deja ver las sesiones de música (MediaSessionManager) a un «oyente de
// notificaciones» habilitado por el usuario en sus ajustes. Este oyente NO lee ni guarda
// notificaciones: existe solo para que MainActivity pueda preguntar qué está sonando.
package com.boccanera.launcherjb

import android.service.notification.NotificationListenerService

class OyenteMusica : NotificationListenerService()
