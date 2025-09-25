# Guayaquil Tours App

Aplicación móvil desarrollada para Duckers y la Municipalidad de Guayaquil. Permite explorar recorridos turísticos, gestionar boletos, visualizar rutas en tiempo real y administrar el perfil del usuario.

## Estructura del Proyecto

```
frontend/
├── android/           # Proyecto nativo Android
├── ios/               # Proyecto nativo iOS
├── lib/               # Código fuente principal en Dart
│   ├── models/        # Modelos de datos (Tour, Usuario, etc.)
│   ├── screens/       # Pantallas principales de la app
│   ├── widgets/       # Componentes reutilizables
│   ├── services/      # Lógica de negocio y acceso a datos
│   ├── constants/     # Temas, colores y constantes globales
│   └── main.dart      # Punto de entrada de la aplicación
├── test/              # Pruebas unitarias y de widgets
├── pubspec.yaml       # Configuración de dependencias y assets
└── README.md          # Documentación del proyecto
```

## Requisitos

- **Flutter SDK:** >=3.10.0
- **Dart:** >=2.19.0
- Android Studio (Usar emulador o depurar con tu mobil fisico)

## Instalación y ejecución

1. **Instalar dependencias**

   ```
   flutter pub get
   ```

2. **Ejecutar la app en modo desarrollo**

   ```
   flutter run --debug
   ```

3. **Compilar para producción**
   ```sh
   flutter build apk    # Android
   flutter build ios    # iOS
   ```

## Dependencias principales

- **provider:** Gestión de estado reactiva y eficiente.
- **google_maps_flutter:** Integración de mapas y rutas.
- **location:** Acceso a la ubicación del dispositivo.
- **qr_flutter:** Generación de códigos QR para boletos.
- **cached_network_image:** Optimización de imágenes desde la red.
- **intl:** Formateo de fechas y textos.
- **carousel_slider:** Carruseles de imágenes y contenido.

Consulta el archivo [`pubspec.yaml`](pubspec.yaml) para ver todas las dependencias y sus versiones.

## Estructura de trabajo

- **Pantallas:** Cada pantalla está en `lib/screens/` y representa una vista principal (Inicio, Recorridos, Mi Boleto, Perfil, etc.).
- **Componentes:** Los widgets reutilizables están en `lib/widgets/`.
- **Modelos:** Los datos y entidades se definen en `lib/models/`.
- **Servicios:** Lógica de negocio y acceso a APIs en `lib/services/`.
- **Tema:** Colores, fuentes y estilos en `lib/constants/app_theme.dart`.

## Buenas prácticas

- Código modular y limpio.
- Uso de Provider para la gestión de estado.
- Separación clara entre UI y lógica de negocio.
- Optimización de imágenes y recursos.
- Navegación moderna con `Navigator` y rutas nombradas.

## Recursos útiles

- [Documentación oficial de Flutter](https://docs.flutter.dev/)
- [Guía de estilos de Dart](https://dart.dev/guides/language/effective-dart/style)
- [Depedencias de flutter] (https://pub.dev)

---
