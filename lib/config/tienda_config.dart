/// Datos de contacto de la tienda que se muestran en el pie de página y en el
/// botón flotante de WhatsApp. Lo que se deje vacío simplemente no se muestra.
///
/// No son `const` para que las pruebas puedan cambiarlos; en la app nadie los
/// modifica.
class TiendaConfig {
  TiendaConfig._();

  /// Número de WhatsApp con el código del país y sin signos: 573001234567.
  static String whatsapp = '573167597373';

  /// Usuario de Instagram, sin la arroba.
  static String instagram = 'tinadeilatina';

  /// Usuario de TikTok, sin la arroba.
  static String tiktok = 'tinadeilatina';

  /// Dirección de la página de Facebook (completa), si la hay.
  static String facebook = '';

  /// El mensaje con el que se abre el chat de WhatsApp.
  static String mensajeWhatsapp = 'Hola Tina, quiero más información.';
}
