# PromptManager (macOS)

Aplicación nativa para macOS desarrollada con Swift 5 y SwiftUI. Proporciona un icono persistente en la barra de menú para gestionar y buscar prompts, con almacenamiento local mediante Core Data.

## Arquitectura
- Interfaz: SwiftUI para todas las vistas.
- Barra de menú: `NSStatusBar` con menú personalizado que integra una vista SwiftUI.
- Persistencia: Core Data (`NSPersistentContainer`) con una entidad `Prompt` (id, name, content, createdAt, updatedAt).
- Búsqueda: Filtrado en tiempo real por nombre y contenido (contains, case-insensitive).
- Portapapeles: Copia del contenido con confirmación visual dentro del menú.

## Estructura del proyecto
- `PromptManager.xcodeproj/`: Proyecto Xcode.
- `PromptManager/PromptManagerApp.swift`: Entrada de la app (SwiftUI `@main`).
- `PromptManager/AppDelegate.swift`: Configuración inicial y barra de menú.
- `PromptManager/StatusBarController.swift`: Controlador de `NSStatusBar` y menú.
- `PromptManager/MenuContentView.swift`: Vista SwiftUI incrustada en el menú (búsqueda y listado).
- `PromptManager/PromptManagerView.swift`: UI de gestión CRUD (ventana principal).
- `PromptManager/Persistence.swift`: Stack de Core Data.
- `PromptManager/Prompt.swift`: `NSManagedObject` y `PromptStore` (ViewModel/Store con CRUD y búsqueda).
- `PromptManager/PromptManager.xcdatamodeld`: Modelo de datos Core Data.
- `PromptManager/Assets.xcassets`: Catálogo de recursos (iconos opcionales).
- `PromptManagerTests/PromptManagerTests.swift`: Pruebas unitarias básicas.

## Requisitos
- macOS 12.0 o superior (compatible con 12, 13 y 14).
- Xcode 14+ con soporte Swift 5.

## Compilación y ejecución
1. Abrir `PromptManager.xcodeproj` en Xcode.
2. Seleccionar el esquema `PromptManager` y el destino `My Mac`.
3. Compilar y ejecutar.

Notas:
- La app está configurada como agente de barra de menú (`LSUIElement=true`), por lo que no muestra icono en el Dock.
- Para acceder a la gestión CRUD, usar el botón "Gestionar Prompts..." desde el menú.

## Despliegue
1. Cambiar el `PRODUCT_BUNDLE_IDENTIFIER` en ajustes del target si es necesario.
2. Generar build `Release` desde Xcode (`Product > Archive`) y firmar según tus certificados.
3. (Opcional) Notarizar y distribuir.

## Iconos de barra de menú
- Por defecto se usa un SF Symbol para el icono de la barra de menú.
- Si deseas iconos personalizados 1x/2x: añade imágenes a `Assets.xcassets` y asigna la imagen en `StatusBarController` (`button.image = NSImage(named: "MenuBarIcon")`).

## Pruebas
- Abrir el esquema de `PromptManagerTests` y ejecutar las pruebas.
- Incluye validación de longitud de nombre y filtro de búsqueda.

## Pruebas de interfaz (UI Tests)
- Se añadió un target de UI Tests con `PromptManagerUITests`.
- La app soporta el argumento de lanzamiento `--ui-tests-open-manager` para abrir la ventana principal durante pruebas.
- Los campos clave tienen identificadores de accesibilidad: `nameField`, `contentEditor`, `promptList`, `searchField`, `newButton`.
- Ejecutar UI Tests desde Xcode en el esquema correspondiente.

## Calidad y rendimiento
- Lista y búsqueda están optimizadas para cientos de prompts usando filtros de Core Data y actualización en memoria.
- La interfaz es responsive dentro del tamaño del menú; la ventana de gestión se adapta al tamaño disponible.

## Decisiones técnicas y alcance actual
- Enfoque de agente de barra de menú (`LSUIElement`) para quedarse fuera del Dock.
- `WindowHelper.openManagerWindow()` permite abrir la ventana de gestión desde el menú y durante pruebas.
- Identificadores de accesibilidad añadidos para facilitar automatización UI.

## Optimización de rendimiento pospuesta
- Paginación o `NSFetchedResultsController` para grandes listados.
- Indexación de búsqueda (precomputar tokens o usar FTS externa si se migra a SQLite pura).
- Virtualización de listas y diferidos de renderizado en vistas muy largas.
- Contextos en background para operaciones masivas (import/export).
- Medición con instrumentos y perfiles de memoria antes de ajustar `fetchBatchSize`.

## Verificación de entorno (Xcode)
- Actualmente el sistema tiene activo `CommandLineTools` y no se detecta Xcode instalado.
- Para instalar y configurar:
  - Instalar Xcode desde App Store.
  - Seleccionar el developer directory: `sudo xcode-select -switch /Applications/Xcode.app/Contents/Developer`.
  - Confirmar: `xcode-select -p` y `xcodebuild -version`.
