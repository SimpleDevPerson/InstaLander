// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get driveTitle => 'Google Drive';

  @override
  String get driveDescription =>
      'Encuentra e importa las exportaciones que Instagram guarda en Google Drive. Puedes usar carpetas con archivos JSON o archivos ZIP.';

  @override
  String get driveConnect => 'Conectar Google Drive';

  @override
  String get driveDisconnect => 'Desconectar Google Drive';

  @override
  String get driveRefresh => 'Buscar nuevas exportaciones';

  @override
  String get driveRoot => 'Mi unidad';

  @override
  String get driveImportFolder => 'Importar esta exportación';

  @override
  String get driveImportModeTitle => '¿Cómo quieres importar la exportación?';

  @override
  String get driveEmpty =>
      'No hay carpetas, archivos ZIP ni listas de seguidores y seguidos aquí. Actualiza cuando la exportación de Instagram esté lista.';

  @override
  String get driveImportComplete => 'Exportación importada desde Google Drive.';

  @override
  String get driveChooseFolder =>
      'Selecciona una carpeta más específica que contenga una sola exportación de Instagram.';

  @override
  String get driveNotConfigured =>
      'La conexión con Google Drive aún no está configurada para esta versión de la app.';

  @override
  String get driveError =>
      'No se puede leer Google Drive. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get driveNoFiles =>
      'No se encontraron listas de seguidores. Abre la carpeta que contiene followers_*.json o selecciona su ZIP.';

  @override
  String get driveMultipleExports =>
      'Esta carpeta contiene varias exportaciones. Abre la subcarpeta de la exportación que quieres importar.';

  @override
  String get driveTooLarge =>
      'La exportación supera el límite de 128 MB. Elige una carpeta o ZIP con solo seguidores y seguidos.';

  @override
  String get drivePermission =>
      'El acceso a Drive no está autorizado. Comprueba los permisos de la conexión e inténtalo de nuevo.';

  @override
  String get driveNotFound =>
      'La carpeta o el archivo ya no está disponible. Vuelve a Mi unidad y selecciónalo de nuevo.';

  @override
  String get driveRateLimited =>
      'Google Drive ha limitado temporalmente las solicitudes. Inténtalo en unos minutos.';

  @override
  String get timelineHelpTitle => 'Cómo leer la Timeline';

  @override
  String timelineNewFollowers(int count) {
    return '$count nuevos';
  }

  @override
  String timelineLostFollowers(int count) {
    return '$count perdidos';
  }

  @override
  String get archiveImportTitle => '¿Cómo quieres importar el ZIP?';

  @override
  String get archiveFollowersOnly => 'Solo seguidores';

  @override
  String get archiveFollowersOnlyDescription =>
      'Actualiza los seguidores y conserva los seguidos, el historial y la lista blanca.';

  @override
  String get archiveRestart => 'Empezar de cero';

  @override
  String get archiveRestartDescription =>
      'Importa seguidores y seguidos, eliminando el historial y la lista blanca anteriores.';

  @override
  String get archiveRestartRequiresBoth =>
      'Para empezar de cero, el ZIP debe contener tanto seguidores como seguidos.';

  @override
  String timelineFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos importados',
      one: '1 archivo importado',
    );
    return '$_temp0';
  }

  @override
  String get duplicateFollowerTitle => 'Archivo de seguidores ya importado';

  @override
  String duplicateFollowerDescription(String arg0) {
    return 'Ya has importado «$arg0». Se ha bloqueado la importación. Selecciona archivos de una nueva exportación.';
  }

  @override
  String get timelineProfilesView => 'Perfiles';

  @override
  String get timelineFilesView => 'Archivos importados';

  @override
  String get timelineFilesEmpty => 'Todavía no has importado archivos.';

  @override
  String get timelineLegacyImport => 'Importación anterior';

  @override
  String get timelineRemoveFile => 'Eliminar importación';

  @override
  String timelineRemoveFileDescription(String arg0) {
    return '¿Quieres quitar «$arg0» del historial? El Informe y la Cronología se volverán a calcular con los archivos restantes.';
  }

  @override
  String get timelineRemoveFileError => 'No se pudo eliminar la importación.';

  @override
  String get exportArtifacts => 'Artefactos de la exportación de Instagram';

  @override
  String get addToWhitelist => 'Añadir a la lista blanca';

  @override
  String get pickInstagramFilesTitle =>
      'Selecciona archivos JSON o un ZIP de Instagram';

  @override
  String get pickOneArchiveOrJson =>
      'Selecciona un archivo ZIP o uno o varios archivos JSON.';

  @override
  String get followerWhitelistTitle => 'Filtro por número de seguidores';

  @override
  String get followerWhitelistDescription =>
      'Añade automáticamente a la lista blanca todos los perfiles con más seguidores que el umbral establecido. Puede tardar unos minutos.';

  @override
  String get followerWhitelistThreshold => 'Umbral de seguidores';

  @override
  String get followerWhitelistStart => 'Comprobar y añadir';

  @override
  String followerWhitelistProgress(String arg0, String arg1) {
    return 'Perfiles comprobados: $arg0 de $arg1';
  }

  @override
  String followerWhitelistResult(String arg0, String arg1) {
    return 'Añadidos a la lista blanca: $arg0. Recuento no disponible: $arg1.';
  }

  @override
  String get followerWhitelistRateLimited =>
      'Instagram limitó las solicitudes. La comprobación se detuvo y guardó las coincidencias encontradas.';

  @override
  String get sortDateDescendingLong =>
      'Fecha descendente (más recientes primero)';

  @override
  String get sortDateAscendingLong => 'Fecha ascendente (más antiguos primero)';

  @override
  String get sortAlphabeticalAscending => 'Alfabético (A–Z)';

  @override
  String get sortAlphabeticalDescending => 'Alfabético (Z–A)';

  @override
  String get cannotSavePreference => 'No se pudo guardar la preferencia';

  @override
  String initializationError(String arg0) {
    return 'Error de inicialización: $arg0';
  }

  @override
  String deleteDataError(String arg0) {
    return 'No se pudieron eliminar los datos: $arg0';
  }

  @override
  String loadFilesError(String arg0) {
    return 'No se pudieron cargar los archivos: $arg0';
  }

  @override
  String loadArchiveError(String arg0) {
    return 'No se pudo cargar el archivo ZIP: $arg0';
  }

  @override
  String saveWhitelistError(String arg0) {
    return 'No se pudo guardar la lista blanca: $arg0';
  }

  @override
  String get originalIcon => 'Instander claro';

  @override
  String get darkIcon => 'Instander oscuro';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get cannotOpenProfile => 'No se pudo abrir el perfil.';

  @override
  String get report => 'Informe';

  @override
  String get timeline => 'Cronología';

  @override
  String get whitelist => 'Lista blanca';

  @override
  String get settings => 'Ajustes';

  @override
  String get reportTitlePrefix => 'Quién ';

  @override
  String get reportTitleEmphasis => 'no te sigue';

  @override
  String get reportTitleSuffix => ' de vuelta';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Reintentar';

  @override
  String get followersFileLabel => 'seguidores';

  @override
  String get followingFileLabel => 'seguidos';

  @override
  String get missingFile => 'Falta un archivo';

  @override
  String loadMissingFile(String arg0) {
    return 'Cargar archivo\n$arg0';
  }

  @override
  String get orLoadZip => 'O cargar un archivo ZIP';

  @override
  String get allDone => '¡Todo listo!';

  @override
  String get sortDateDescending => 'Fecha descendente';

  @override
  String get sortDateAscending => 'Fecha ascendente';

  @override
  String get newestFirst => '(Más recientes primero)';

  @override
  String get oldestFirst => '(Más antiguos primero)';

  @override
  String get newest => 'Más recientes';

  @override
  String get oldest => 'Más antiguos';

  @override
  String get nameAscending => 'Nombre A–Z';

  @override
  String get nameDescending => 'Nombre Z–A';

  @override
  String selectFilesError(String arg0) {
    return 'No se pudieron seleccionar los archivos: $arg0';
  }

  @override
  String selectArchiveError(String arg0) {
    return 'No se pudo seleccionar el archivo ZIP: $arg0';
  }

  @override
  String get exportDateHelp =>
      'Fecha de exportación de Instagram (no de cada seguimiento)';

  @override
  String get cancel => 'Cancelar';

  @override
  String get importAction => 'Importar';

  @override
  String get everyoneFollowsBack => '¡Todos te siguen de vuelta! 🎉';

  @override
  String get noProfilesToReview => 'No hay perfiles pendientes de revisar.';

  @override
  String get onboardingStep1of4 => 'PASO 1 DE 4';

  @override
  String get privateReportTitle => 'Tu informe, privado.';

  @override
  String get privateReportDescription =>
      'InstaLander compara seguidores y seguidos para mostrarte quién no te sigue de vuelta. La comparación se realiza en tu dispositivo, sin iniciar sesión en Instagram ni pedirte la contraseña. Usa archivos locales o elige conectar Google Drive.';

  @override
  String get onboardingStep2of4 => 'PASO 2 DE 4';

  @override
  String get loadReportTitle => 'Carga y consulta tu informe';

  @override
  String get loadReportDescription =>
      'Importa archivos JSON o un ZIP de Instagram desde tu dispositivo sin conectar ninguna cuenta. También puedes recibir exportaciones periódicas en Google Drive y activar la importación automática en Ajustes. La guía de exportación explica ambos métodos. En el Informe puedes ordenar las cuentas y abrir sus perfiles de Instagram.';

  @override
  String get onboardingStep3of4 => 'PASO 3 DE 4';

  @override
  String get chooseWhitelistTitle =>
      'Elige a quién mantener en tu lista blanca';

  @override
  String get chooseWhitelistDescription =>
      '¿Quieres seguir a alguien que no te sigue de vuelta? Añádelo a tu lista blanca para excluirlo del Informe. Tus elecciones se mantienen cuando importas nuevos datos desde tu dispositivo o Google Drive. Puedes revisarlas y eliminarlas en la pestaña Lista blanca.';

  @override
  String get onboardingStep4of4 => 'PASO 4 DE 4';

  @override
  String get timelineIntroTitle => 'Consulta los cambios en la cronología';

  @override
  String get timelineIntroDescription =>
      'Con cada nueva importación, manual o automática desde Google Drive, la Cronología compara las exportaciones y muestra los seguidores nuevos y perdidos. Consulta los intervalos y archivos importados, identificando los que proceden de Drive. La fecha exacta en la que alguien dejó de seguirte no está disponible.';

  @override
  String get exportStep1of6 => 'PASO 1 DE 6';

  @override
  String get accountsCenterTitle => 'Abre el Centro de cuentas';

  @override
  String get accountsCenterDescription =>
      'Abre Instagram, ve a tu perfil y toca el menú ≡ de la parte superior. Abre el Centro de cuentas.';

  @override
  String get exportStep2of6 => 'PASO 2 DE 6';

  @override
  String get requestDataTitle => 'Solicita una copia de tus datos';

  @override
  String get requestDataDescription =>
      'Abre «Tu información y permisos» y elige «Exportar tu información» y después «Crear exportación». Selecciona tu cuenta de Instagram.';

  @override
  String get exportStep3of6 => 'PASO 3 DE 6';

  @override
  String get chooseJsonTitle => 'Elige el formato JSON';

  @override
  String get chooseJsonDescription =>
      'En las opciones de exportación, elige el formato JSON y envía la solicitud.';

  @override
  String get exportStep4of6 => 'PASO 4 DE 6';

  @override
  String get exportDateRangeTitle =>
      'Elige «Desde el principio» como intervalo';

  @override
  String get exportDateRangeDescription =>
      'Selecciona «Exportar al dispositivo». En las opciones de exportación, abre «Intervalo de fechas» y selecciona «Desde el principio». Así se incluyen las listas completas de seguidores y cuentas seguidas.';

  @override
  String get downloadArchiveTitle => 'Descarga y extrae el archivo';

  @override
  String get downloadArchiveDescription =>
      'Cuando Instagram te avise de que la exportación está lista, descarga el ZIP. Cárgalo directamente en la app o extráelo y selecciona todos los archivos followers_*.json y following_*.json, normalmente en la carpeta followers_and_following.';

  @override
  String saveOnboardingError(String arg0) {
    return 'No se pudo guardar la finalización: $arg0';
  }

  @override
  String get back => 'Atrás';

  @override
  String get backToReport => 'Volver al informe';

  @override
  String get startApp => 'Continuar a la app';

  @override
  String get next => 'Siguiente';

  @override
  String get oneTapToDeveloper =>
      'Un toque más para activar el modo de desarrollador';

  @override
  String tapsToDeveloper(String arg0) {
    return '$arg0 toques más para activar el modo de desarrollador';
  }

  @override
  String get enablingDeveloper => 'Activando el modo de desarrollador…';

  @override
  String get developerEnabled => 'Modo de desarrollador activado';

  @override
  String get developerEnableError =>
      'No se pudo activar el modo de desarrollador. Inténtalo de nuevo.';

  @override
  String get appearance => 'Apariencia';

  @override
  String get materialThemeDescription => 'Diseño y componentes de Material 3';

  @override
  String get oneUiThemeDescription =>
      'Interfaz One UI con navegación en forma de píldora';

  @override
  String get brightness => 'Tema claro u oscuro';

  @override
  String get brightnessDescription =>
      'Elige un tema fijo o sigue el del dispositivo.';

  @override
  String get system => 'Sistema';

  @override
  String get appIcon => 'Icono de la app';

  @override
  String get lightIcon => 'Instander claro';

  @override
  String get lightIconDescription => 'Una cara familiar.';

  @override
  String get darkIconTitle => 'Instander oscuro';

  @override
  String get darkIconDescription => 'Black is the new black';

  @override
  String get behavior => 'Comportamiento';

  @override
  String get openProfilesInBrowser => 'Abrir perfiles en el navegador';

  @override
  String get showProfilePhotos => 'Mostrar fotos de perfil';

  @override
  String get showProfilePhotosDescription =>
      'Busca fotos en las páginas públicas de Instagram. Si no hay foto disponible, muestra las iniciales.';

  @override
  String get openBrowserDescription =>
      'Usa el navegador predeterminado del dispositivo.';

  @override
  String get openInstagramDescription =>
      'Usa la app de Instagram o el navegador si no está instalada.';

  @override
  String get savePreferenceError => 'No se pudo guardar la preferencia.';

  @override
  String get autoWhitelist => 'Lista blanca automática al importar';

  @override
  String get autoWhitelistDescription =>
      'Desde la segunda exportación de seguidores, añade las cuentas que ya seguías y que nunca han aparecido entre tus seguidores importados. Las cuentas que dejan de seguirte permanecen en el Informe.';

  @override
  String get followerTrackingNotifications => 'Notificaciones';

  @override
  String get followerTrackingAutomatic => 'Comprobación automática';

  @override
  String get followerTrackingDescription =>
      'Comprueba el número de seguidores al activarlo y luego una vez al día. Solo recibirás un aviso si el número disminuye. Los aumentos se registran sin notificaciones. Si desactivas esta opción, la app no se ejecuta en segundo plano para comprobar los seguidores.';

  @override
  String get followerTrackingChooseProfile =>
      'Añade un perfil para activar el seguimiento.';

  @override
  String get followerTrackingAdd => 'Añadir perfil seguido';

  @override
  String get followerTrackingEdit => 'Editar perfil seguido';

  @override
  String get followerTrackingRemove => 'Quitar perfil seguido';

  @override
  String get followerTrackingUsername => 'Nombre de usuario de Instagram';

  @override
  String get followerTrackingInvalidUsername =>
      'Introduce un nombre de usuario de Instagram válido.';

  @override
  String get followerTrackingSave => 'Guardar';

  @override
  String get followerTrackingUnavailable =>
      'No se pudo activar el seguimiento. Comprueba que las notificaciones estén permitidas en los ajustes de Android.';

  @override
  String get followerTrackingError =>
      'No se pudieron actualizar los ajustes de seguimiento.';

  @override
  String get instagramReminder => 'Recordatorio de Instagram';

  @override
  String get reminderDescription =>
      'Recuerda solicitar una descarga de tu información. Notificación local; no hace falta mantener la app abierta.';

  @override
  String get androidOnly => 'Disponible en la app para Android.';

  @override
  String get allowReminderNotifications =>
      'Permite las notificaciones en los ajustes del sistema para activar los recordatorios.';

  @override
  String setReminderError(String arg0) {
    return 'No se pudo configurar el recordatorio: $arg0';
  }

  @override
  String saveReminderFrequencyError(String arg0) {
    return 'No se pudo guardar la frecuencia: $arg0';
  }

  @override
  String get about => 'Información';

  @override
  String get version => 'Versión';

  @override
  String get project => 'Proyecto';

  @override
  String get advertisingPrivacy => 'Privacidad publicitaria';

  @override
  String get manageConsent => 'Gestionar las preferencias de consentimiento';

  @override
  String get noConsentOptions =>
      'Las opciones de consentimiento publicitario no están disponibles en este momento.';

  @override
  String get cannotOpenRepository => 'No se pudo abrir el repositorio';

  @override
  String get testNotificationScheduled => 'Notificación de prueba programada.';

  @override
  String get testNotificationSent => 'Notificación de prueba enviada.';

  @override
  String get allowTestNotifications =>
      'Permite las notificaciones de InstaLander en los ajustes del sistema.';

  @override
  String get testNotificationError =>
      'No se pudo enviar o programar la notificación de prueba.';

  @override
  String testDataAdded(String arg0) {
    return 'Datos de prueba añadidos: $arg0';
  }

  @override
  String get buildMode => 'Modo de compilación';

  @override
  String get debugDataDescription =>
      'Genera perfiles aleatorios con el prefijo debug_. Los datos de prueba son temporales: desaparecen al reiniciar o importar nuevos JSON. Se conservan los datos importados.';

  @override
  String get advertising => 'Publicidad';

  @override
  String get advertisingDescription =>
      'Mostrar anuncios tras obtener el consentimiento necesario.';

  @override
  String get populateTimeline => 'Rellenar la cronología';

  @override
  String get populateTimelineDescription =>
      'Añadir intervalos y bajas de seguidores de ejemplo';

  @override
  String get populateWhitelist => 'Rellenar la lista blanca';

  @override
  String get populateWhitelistDescription =>
      'Añadir perfiles de ejemplo a la lista blanca';

  @override
  String get populateReport => 'Rellenar el informe';

  @override
  String get populateReportDescription =>
      'Generar seguidores y seguidos aleatorios';

  @override
  String get sendTestNotification => 'Enviar una notificación de prueba';

  @override
  String get sendTestNotificationDescription =>
      'Mostrar una notificación ahora en el dispositivo';

  @override
  String get scheduleTestNotification => 'Programar una notificación de prueba';

  @override
  String get scheduleTestNotificationDescription =>
      'Elegir el tiempo de espera';

  @override
  String get clearAllData => 'Borrar todos los datos';

  @override
  String get clearAllDataDescription =>
      'Eliminar archivos importados, cronología, lista blanca, recordatorios y preferencias';

  @override
  String changeIconError(String arg0) {
    return 'No se pudo cambiar el icono: $arg0';
  }

  @override
  String get clearAllDataTitle => '¿Borrar todos los datos?';

  @override
  String get clearAllDataConfirmation =>
      'Se eliminarán los archivos importados, la cronología, el recordatorio, la lista blanca, los perfiles revisados y las preferencias. Esta acción no se puede deshacer.';

  @override
  String get clearEverything => 'Borrar todo';

  @override
  String clearAllDataError(String arg0) {
    return 'No se pudieron borrar los datos: $arg0';
  }

  @override
  String get timelineDescription =>
      'La Timeline compara dos exportaciones de seguidores y muestra los cambios del intervalo, sin indicar el momento exacto en que alguien dejó de seguirte.\n\nLa etiqueta verde indica nuevos seguidores y la roja, perfiles que ya no aparecen. Los recuentos suman primero los nuevos y restan después los perdidos. El total intermedio explica el saldo; no es una medición en un momento concreto.\n\nLos cambios de nombre confirmados no cuentan como seguidores nuevos ni perdidos. Un perfil que tampoco aparece en una lista actualizada de seguidos podría haber sido eliminado.\n\nEn “Archivos importados” puedes ver y eliminar importaciones. El Informe y la Timeline se recalculan con los archivos restantes.';

  @override
  String get populateProfileChanges => 'Añadir cambios de perfil de prueba';

  @override
  String get populateProfileChangesDescription =>
      'Añade a la cronología perfiles renombrados y posiblemente eliminados';

  @override
  String get timelineRenamed => 'Nombre de usuario cambiado';

  @override
  String get timelinePossiblyDeleted => 'Posible eliminación';

  @override
  String timelinePreviousUsername(String arg0) {
    return 'Antes: $arg0';
  }

  @override
  String get timelineEmpty =>
      'Carga dos exportaciones de seguidores para iniciar la cronología.';

  @override
  String get noUnfollows => 'Nadie ha dejado de seguirte';

  @override
  String get oneLostFollower => '1 perfil ya no te sigue';

  @override
  String lostFollowers(String arg0) {
    return '$arg0 perfiles ya no te siguen';
  }

  @override
  String get exportComparison => 'Comparación de exportaciones';

  @override
  String get estimatedDate =>
      'Fecha inicial estimada a partir del antiguo archivo JSON.';

  @override
  String dateInterval(String arg0, String arg1) {
    return 'Del $arg0 al $arg1';
  }

  @override
  String get from => 'del';

  @override
  String get to => 'al';

  @override
  String get whitelistCountLabel => 'Perfiles en la lista blanca:';

  @override
  String get whitelistCountSemantics => 'Perfiles en la lista blanca';

  @override
  String get listView => 'Lista';

  @override
  String get gridView => 'Cuadrícula';

  @override
  String get clearWhitelist => 'Vaciar la lista blanca';

  @override
  String get searchProfile => 'Buscar perfiles';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get noProfilesFound => 'No se encontraron perfiles';

  @override
  String get emptyWhitelist => 'Tu lista blanca está vacía';

  @override
  String get emptyWhitelistDescription =>
      'Añade perfiles a tu lista blanca para excluirlos\nde la lista de quienes no te siguen.\n\nPuedes añadirlos desde el Informe\ntocando el corazón\nen la tarjeta de un perfil.';

  @override
  String get openProfile => 'Abrir perfil';

  @override
  String get removeFromWhitelist => 'Eliminar de la lista blanca';

  @override
  String get remove => 'Eliminar';

  @override
  String get excludedFromReport => 'Excluido del informe';

  @override
  String get openInstagramProfile => 'Abrir perfil de Instagram';

  @override
  String get clearWhitelistConfirmation =>
      '¿Quieres eliminar todos los perfiles de tu lista blanca? Esta acción no se puede deshacer.';

  @override
  String get clearWhitelistAction => 'Vaciar lista';

  @override
  String duplicateArchiveFile(String arg0) {
    return 'Nombre de archivo duplicado en el ZIP: $arg0';
  }

  @override
  String unreadableArchiveFile(String arg0) {
    return 'No se pudo leer $arg0 en el ZIP';
  }

  @override
  String get noArchiveFiles =>
      'No se encontraron archivos followers*.json ni following*.json en el ZIP';

  @override
  String get pickJsonTitle =>
      'Selecciona los JSON de Instagram (followers_*.json, following_*.json)';

  @override
  String get pickArchiveTitle => 'Selecciona el archivo ZIP de Instagram';

  @override
  String get selectValidFiles => 'Selecciona followers*.json o following*.json';

  @override
  String get chronologicalImportError =>
      'La fecha debe ser igual o posterior a la de la última importación.';

  @override
  String get invalidProfileMatch =>
      'Coincidencia de perfiles no válida o duplicada.';

  @override
  String invalidInstagramFormat(String arg0) {
    return 'Formato de Instagram no válido: $arg0';
  }

  @override
  String unrecognizedProfiles(String arg0) {
    return 'No se reconocieron perfiles en $arg0';
  }

  @override
  String get notificationDelay => 'Tiempo de espera';

  @override
  String get invalidNotificationDelay =>
      'Introduce un tiempo de espera positivo válido.';

  @override
  String get timeUnit => 'Unidad de tiempo';

  @override
  String get milliseconds => 'Milisegundos';

  @override
  String get seconds => 'Segundos';

  @override
  String get minutes => 'Minutos';

  @override
  String get hours => 'Horas';

  @override
  String get days => 'Días';

  @override
  String get notificationDelayDescription =>
      'Se admiten valores decimales. Una nueva programación sustituye a la notificación de prueba anterior. Android puede retrasar la entrega para ahorrar batería.';

  @override
  String get schedule => 'Programar';

  @override
  String get ghostProfilesTitle => 'Posibles perfiles «fantasma»';

  @override
  String get ghostProfilesDescription =>
      'Las exportaciones JSON de Instagram pueden contener perfiles «fantasma»: cuentas que ya no sigues o que se han eliminado.\n\nEstas incoherencias proceden de los datos de Instagram, no de un error de la app. InstaLander procesa la información de los archivos que cargas.';

  @override
  String get gotIt => 'Entendido';

  @override
  String get ad => 'Anuncio';

  @override
  String get adUnavailable => 'Anuncio no disponible';

  @override
  String get everyMonth => 'Cada mes';

  @override
  String get everyThreeMonths => 'Cada 3 meses';

  @override
  String get everySixMonths => 'Cada 6 meses';

  @override
  String get required => 'Obligatorio';

  @override
  String get setUpReport => 'Configura tu informe';

  @override
  String get setUpReportDescription =>
      'Para empezar, añade los archivos JSON de Instagram con tus seguidores y las cuentas que sigues.';

  @override
  String get requiredFiles => 'ARCHIVOS NECESARIOS';

  @override
  String get standardJson => 'Formato JSON estándar';

  @override
  String get exportGuide => 'Cómo exportar tu información de Instagram';

  @override
  String get loadJson => 'Cargar JSON';

  @override
  String get loadZip => 'Cargar archivo ZIP';

  @override
  String get reviewCountLabel => 'Por revisar:';

  @override
  String get reviewCountSemantics => 'Perfiles por revisar';

  @override
  String get possibleUsernameChanges => 'Posibles cambios de nombre de usuario';

  @override
  String get usernameChangesDescription =>
      'Estos perfiles tienen la misma fecha y hora de inicio del seguimiento. Podrían ser la misma persona, pero no es seguro. Selecciona solo las coincidencias que reconozcas; el resto se mantendrá por separado.';

  @override
  String followDate(String arg0) {
    return 'Seguido: $arg0';
  }

  @override
  String get newUsername => 'Nuevo nombre de usuario';

  @override
  String get noMatch => 'No vincular';

  @override
  String get cancelImport => 'Cancelar importación';

  @override
  String get ignoreAll => 'Ignorar todo';

  @override
  String get confirmImport => 'Confirmar e importar';

  @override
  String get unknownDate => 'Fecha desconocida';

  @override
  String get profileDetails => 'Detalles del perfil';

  @override
  String get followedOn => 'Seguido el';

  @override
  String get doesNotFollowBack => 'No te sigue de vuelta';

  @override
  String get dragToSelect =>
      'Desliza el dedo sobre una acción para seleccionarla';

  @override
  String get manageWhitelist => '📋 Gestionar lista blanca';

  @override
  String get yourWhitelist => 'Tu lista blanca';

  @override
  String get whitelistIsEmpty => 'La lista blanca está vacía.';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Sistema (automático)';

  @override
  String get languageDescription =>
      'Elige el idioma de la app o sigue el del teléfono.';

  @override
  String missingFileDescription(String arg0, String arg1, String arg2) {
    return 'Hemos encontrado el archivo $arg0. Para crear el informe, carga también $arg1 ($arg2).';
  }

  @override
  String removeWhitelistConfirmation(String arg0) {
    return '¿Eliminar a \"$arg0\" de la lista blanca?\nVolverá a aparecer en la lista de quienes no te siguen.';
  }

  @override
  String get hideDebug => 'Ocultar opciones de depuración';

  @override
  String get hideDebugDescription =>
      'Puedes volver a mostrarlas tocando la versión 10 veces.';

  @override
  String get debugHidden => 'Opciones de depuración ocultas.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicyDescription =>
      'Cómo se utilizan y conservan los datos';

  @override
  String get cannotOpenPrivacyPolicy =>
      'No se pudo abrir la política de privacidad.';

  @override
  String get whiteIcon => 'Smiley face claro';

  @override
  String get whiteIconDescription => 'Sonreír sienta bien.';

  @override
  String get glowDarkIcon => 'Smiley face oscuro';

  @override
  String get glowDarkIconDescription => 'Pásate al lado oscuro.';

  @override
  String get exportStep5of6 => 'PASO 5 DE 6';

  @override
  String get exportStep6of6 => 'PASO 6 DE 6';

  @override
  String get selectFollowDataTitle => 'Selecciona solo seguidores y seguidos';

  @override
  String get selectFollowDataDescription =>
      'Desmarca todas las categorías y selecciona solo la de seguidores y seguidos. No necesitas mensajes, fotos, vídeos ni otra información: InstaLander solo utiliza estas listas para crear tu informe.';

  @override
  String get skip => 'Omitir';

  @override
  String get driveDiscover => 'Tus exportaciones';

  @override
  String get driveDiscoverDescription =>
      'Las exportaciones de Instagram aparecen de más reciente a más antigua. Toca una tarjeta para importarla.';

  @override
  String get driveNoExports =>
      'Es posible que Instagram aún esté transfiriendo la exportación. Comprueba más tarde o busca los archivos en Drive.';

  @override
  String get driveSyncTitle => 'Importación automática de Drive';

  @override
  String get driveSyncDescription =>
      'Comprueba Drive al abrir la app y actualiza los seguidores conservando el historial. Usa exportaciones de un solo perfil de Instagram en la cuenta de Drive conectada.';

  @override
  String get driveSyncSetup =>
      'Conecta Google Drive y completa una primera importación de seguidores y seguidos. Si falla el guardado, comprueba la conexión a Drive.';

  @override
  String get driveSyncBackground => 'Comprobar también con la app cerrada';

  @override
  String get driveSyncBackgroundDescription =>
      'Android realiza una comprobación breve cuando hay conexión y batería suficiente. La frecuencia es aproximada: el sistema puede aplazarla.';

  @override
  String get driveSyncDaily => 'Cada día';

  @override
  String get driveSyncWeekly => 'Cada semana';

  @override
  String get driveSyncMonthly => 'Cada mes';

  @override
  String get driveSyncPending =>
      'Exportación pendiente de verificación: los archivos deben permanecer sin cambios entre dos comprobaciones. Se realizan como máximo dos comprobaciones adicionales con la app cerrada.';

  @override
  String get driveSyncAttention =>
      'Abre Google Drive en la app para completar la importación o volver a conectar. Los cambios de nombre requieren confirmación.';

  @override
  String get driveSettingsDescription => 'Cuenta, exportaciones e importación';

  @override
  String get driveIntroTitle => 'Tus exportaciones, al alcance';

  @override
  String get driveReadOnly => 'Solo lectura';

  @override
  String get driveConnectedAccount => 'Cuenta conectada';

  @override
  String get driveAccountOptions => 'Opciones de la cuenta';

  @override
  String get driveExports => 'Exportaciones';

  @override
  String get driveBrowse => 'Explorar Drive';

  @override
  String get driveBrowseDescription =>
      'Abre una carpeta para explorarla o selecciona un ZIP. Para archivos JSON, importa la carpeta de la exportación e incluye todas las partes.';

  @override
  String get driveLatest => 'Más reciente';

  @override
  String get driveFolder => 'Carpeta';

  @override
  String get driveZip => 'Archivo ZIP';

  @override
  String driveExportDate(String date) {
    return 'Exportación del $date';
  }

  @override
  String get driveConnecting => 'Conectando con Google Drive…';

  @override
  String get driveLoading => 'Buscando tus archivos…';

  @override
  String get driveImporting => 'Importando…';

  @override
  String get driveErrorTitle => 'Algo ha salido mal';

  @override
  String get driveNoExportsTitle => 'No hay exportaciones disponibles';

  @override
  String get driveEmptyTitle => 'No hay archivos para importar';

  @override
  String get replayOnboarding => 'Volver a ver la introducción';

  @override
  String get replayOnboardingDescription =>
      'Muestra de nuevo la presentación de la app';

  @override
  String get replayExportGuide => 'Volver a ver la guía de exportación';

  @override
  String get replayExportGuideDescription =>
      'Repasa los pasos para exportar tus datos de Instagram';

  @override
  String get backToSettings => 'Volver a ajustes';

  @override
  String get stateExport => 'Exportar estado de la app';

  @override
  String get stateExportDescription =>
      'Guarda datos, preferencias y datos de depuración en un ZIP';

  @override
  String get stateImport => 'Importar estado de la app';

  @override
  String get stateImportDescription =>
      'Restaura datos, preferencias y datos de depuración desde un ZIP';

  @override
  String get stateImportTitle => '¿Restaurar el estado de la app?';

  @override
  String get stateImportConfirmation =>
      'El estado actual se sustituirá por el del archivo seleccionado. Es posible que debas volver a conectar Google Drive.';

  @override
  String get stateRestore => 'Restaurar';

  @override
  String get stateRestoring => 'Restaurando el estado…';

  @override
  String get stateExported => 'Estado de la app exportado.';

  @override
  String get stateImported => 'Estado de la app restaurado.';

  @override
  String get stateInvalid =>
      'El archivo no es un estado de InstaLander válido o compatible.';

  @override
  String get stateTooLarge =>
      'El archivo de estado supera el límite de 128 MB.';

  @override
  String get stateTransferError =>
      'La operación ha fallado. Reintenta; si se interrumpió la restauración, vuelve a abrir la app para recuperar el estado anterior.';

  @override
  String get exportMethodTitle => '¿Cómo quieres exportar tus datos?';

  @override
  String get exportMethodDescription =>
      'Elige dónde guardar tu información de Instagram. Te guiaremos por los pasos del método elegido.';

  @override
  String get exportDriveDescription =>
      'Programa exportaciones automáticas diarias, semanales o mensuales a Google Drive. Conecta tu cuenta de Google a InstaLander para importarlas.';

  @override
  String get exportLocalTitle => 'Local';

  @override
  String get exportLocalDescription =>
      'No necesitas conectar ninguna cuenta a InstaLander. Descarga la exportación de Instagram en tu dispositivo e importa los archivos manualmente.';

  @override
  String get exportChangeMethod => 'Cambiar método';

  @override
  String get driveGuideDestinationTitle => 'Elige Google Drive y la frecuencia';

  @override
  String get driveGuideDestinationDescription =>
      'Selecciona «Exportar a un servicio externo», elige Google Drive y configura una frecuencia diaria, semanal o mensual. Si se solicita, elige también la duración de las exportaciones. Conecta la cuenta de Google donde quieras recibir los archivos.';

  @override
  String get driveGuideDataTitle => 'Incluye solo seguidores y seguidos';

  @override
  String get driveGuideDataDescription =>
      'En la pantalla de confirmación, abre «Personalizar información». Desmarca todo y conserva solo seguidores y seguidos. Elige «Desde el principio» como intervalo de fechas y JSON como formato para que InstaLander pueda leer las listas completas.';

  @override
  String get driveGuideStartTitle => 'Inicia la exportación a Drive';

  @override
  String get driveGuideStartDescription =>
      'Revisa la cuenta, el destino y la frecuencia e inicia la exportación. Confirma con tu contraseña si Instagram lo solicita. Espera a que Meta complete la transferencia: los archivos pueden tardar en aparecer en Google Drive.';

  @override
  String get driveGuideImportTitle => 'Conecta Drive a InstaLander';

  @override
  String get driveGuideImportDescription =>
      'Vuelve a InstaLander y abre Ajustes → Google Drive. Conecta la misma cuenta de Google e importa la exportación disponible. Después puedes activar la importación automática y elegir la frecuencia de comprobación, incluso con la app cerrada. Este ajuste es independiente de la frecuencia de exportación elegida en Instagram.';

  @override
  String get appIconChangeNotice =>
      'El icono cambia cuando vuelves a la pantalla de inicio del teléfono.';

  @override
  String get storageTitle => 'Almacenamiento e historial';

  @override
  String get storageHighTitle => 'Libera espacio en la app';

  @override
  String storageUsage(String size) {
    return 'Los datos del informe y la cronología ocupan $size MB.';
  }

  @override
  String storageCleanupDescription(int count) {
    return 'Importaciones de hace más de 12 meses que se pueden eliminar: $count. Se conservarán las últimas dos importaciones de seguidores, los datos de comparación, el informe actual y la lista blanca. No se modificarán los archivos originales del teléfono ni de Google Drive.';
  }

  @override
  String get storageNothingOld =>
      'No hay importaciones antiguas que eliminar. Siempre se conservan el informe actual y las últimas dos importaciones.';

  @override
  String get storageAutomatic => 'Limpieza automática del historial';

  @override
  String get storageAutomaticDescription =>
      'Al abrir la app o después de importar, si los datos superan los 50 MB, elimina el historial de hace más de 12 meses. Conserva el informe, la lista blanca y las últimas dos importaciones de seguidores.';

  @override
  String get storageCleanAction => 'Limpiar datos antiguos';

  @override
  String get storageSave => 'Guardar';

  @override
  String storageCleaned(int count) {
    return 'Limpieza completada. Importaciones eliminadas: $count.';
  }

  @override
  String get storageCleanupError =>
      'No se pudo completar la limpieza. Inténtalo más tarde.';

  @override
  String get storageSection => 'Almacenamiento';

  @override
  String get storageSettingsDescription =>
      'Gestiona archivos importados, caché e imágenes temporales.';

  @override
  String get storageDiskTotal => 'Archivos y caché en este dispositivo';

  @override
  String get storageFiles => 'Archivos importados';

  @override
  String get storageFilesDescription =>
      'Exportaciones cargadas e historial del informe. Se conservan la lista blanca y los ajustes.';

  @override
  String get storageDeleteFiles => 'Eliminar archivos importados';

  @override
  String get storageDeleteFilesConfirmation =>
      'Se eliminarán los datos importados y el historial de la cronología. Importa una exportación para crear el informe de nuevo. Se pausará la sincronización automática de Drive. Se conservarán la lista blanca, los ajustes y los archivos originales del teléfono y de Google Drive.';

  @override
  String get storageCache => 'Caché de datos';

  @override
  String get storageCacheDescription =>
      'Datos temporales que aceleran la carga del informe. Se pueden recrear sin perder el historial.';

  @override
  String get storageClearCache => 'Vaciar caché';

  @override
  String get storagePhotos => 'Vistas previas e imágenes';

  @override
  String get storagePhotosDescription =>
      'Fotos de perfil e imágenes de la interfaz guardadas temporalmente en memoria. Eliminarlas no afecta a los seguidores ni a los archivos importados.';

  @override
  String get storageClearPhotos => 'Eliminar vistas previas';

  @override
  String get storageMemoryBadge => 'RAM';

  @override
  String get storageScopeNote =>
      'El total incluye archivos importados y caché de datos, no la instalación de la app. Las imágenes son una caché temporal en RAM y se cuentan por separado.';

  @override
  String get storageMaintenance => 'Mantenimiento';

  @override
  String get storageOldDataDescription =>
      'Conserva los últimos 12 meses y los datos necesarios para comparar.';

  @override
  String get storageCategoryCleared => 'Categoría vaciada.';
}
