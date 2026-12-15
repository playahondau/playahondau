# Comidas · widget + recordatorios (iPhone y Mac)

Recordatorios diarios: 08:00 desayuno · 12:30 almuerzo · 16:30 merienda · 21:00 cena.
El widget muestra la próxima comida con degradé de color según el momento del día.

## Armarlo en Xcode (necesitás una Mac)
1. Xcode → File → New → Project → **Multiplatform → App**. Nombre: `Comidas`. Interfaz SwiftUI.
2. Borrá el `ComidasApp.swift` y `ContentView.swift` que genera y arrastrá `App/ComidasApp.swift`.
3. Arrastrá `Shared/Meal.swift` al proyecto (target: app **y** widget).
4. File → New → Target → **Widget Extension** (desmarcá "Include Live Activity" y "Configuration Intent"). Reemplazá su código por `Widget/ComidasWidget.swift` y marcá `Meal.swift` también en este target.
5. En el target de la app, Signing & Capabilities: elegí tu Apple ID (equipo personal gratis sirve).
6. Run en tu iPhone (cable) y en "My Mac". Abrí la app una vez para aceptar las notificaciones.
7. Agregar el widget: iPhone → mantené apretada la pantalla de inicio → "+" → Comidas. Mac → clic derecho en el escritorio → Editar widgets → Comidas.

Con cuenta gratis la app expira a los 7 días (hay que volver a correrla desde Xcode); con cuenta de desarrollador paga ($99/año) no.
