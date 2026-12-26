/**
 * Datos del titular y de los textos legales. Un único sitio para cambiarlos.
 * BORRADOR: los textos legales están pendientes de revisión por un abogado.
 */
export const LEGAL = {
  ownerName: 'Matti Johannes Ahola Rivas',
  // Sin actividad económica no se publican NIF ni domicilio (LSSI art. 10). Si llegan anuncios o
  // ingresos, hay que añadirlos al aviso legal. No los pongas aquí: el repositorio es público.
  contactEmail: 'premagegg.app@gmail.com',
  siteName: 'PremadeGG',
  siteUrl: 'https://premade-gg.vercel.app',
  /** Edad mínima para usar el servicio */
  minAge: 16,
  /** Versión vigente de términos y privacidad. Debe coincidir con la RPC current_terms_version() */
  termsVersion: '2026-12-26',
  /** Fecha de la última actualización, tal como se muestra en las páginas */
  updatedAt: '26 de diciembre de 2026',
  /** Última actualización de la política de privacidad, si cambia sin cambiar los términos */
  privacyUpdatedAt: '26 de diciembre de 2026',
} as const;
