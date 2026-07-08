String get kApiBaseUrl {
  // Si se especifica manualmente, usar esa
  const envUrl = String.fromEnvironment('API_URL');
  if (envUrl.isNotEmpty) {
    return envUrl;
  }

  // Backend remoto en Render
  // URL: https://project-backend-4-ir3p.onrender.com/api
  return 'https://proyecto-backend-web-1.onrender.com/api';
}

// Ruta del endpoint de productos
// Como la baseUrl ya incluye /api, aquí solo va la ruta después de /api
// Ejemplo: si la ruta completa es /api/productos/public, aquí va /productos/public
const String kBaseUrl = 'https://proyecto-backend-web-1.onrender.com/api';
const String kProductosEndpoint = '/movil/productos';

// Habilita uso de productos locales (modo diseño/offline)
const bool kUseLocalProducts = false;
