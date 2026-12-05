# iTunes Search

App iOS para buscar canciones en la iTunes Search API. Busca mientras escribes, cancela la búsqueda anterior cuando cambias el texto, guarda los resultados en una caché en memoria durante 3 minutos y abre un detalle de cada canción. La interfaz está en español.

## API

Uso la [iTunes Search API](https://performance-partners.apple.com/search-api) con `entity=song` y `limit=25`. La elegí porque es gratuita, no necesita clave ni registro y devuelve bastantes datos por canción para el detalle: álbum, género, fecha de salida, duración y carátula.

## Cómo ejecutarla

Probado con Xcode 27. La app tiene como objetivo mínimo iOS 17.

1. Abre `iTunesSearch.xcodeproj`.
2. Elige el esquema `iTunesSearch` y un simulador de iPhone.
3. `⌘R` para ejecutarla y `⌘U` para lanzar los tests de las tres capas.

No hay dependencias de terceros, así que no hay que instalar nada más. El proyecto se genera con [XcodeGen](https://github.com/yonaskolb/XcodeGen) a partir de `project.yml`, pero el `.xcodeproj` está en el repositorio: solo hace falta XcodeGen si cambias la configuración (`xcodegen generate`).

## Arquitectura

El código está en un paquete local de Swift, `Packages/iTunesSearchKit`, con un módulo por capa:

- **Domain**: el modelo `Song`, el error `SearchError`, el protocolo `SongRepository` y el caso de uso `SearchSongsUseCase`. No depende de nada.
- **Data**: la petición a la API, los DTO, el mapper a `Song`, la caché y los repositorios. Depende de Domain.
- **Presentation**: las vistas en SwiftUI y el `SearchViewModel` (MVVM). Depende de Domain.

La app solo tiene el punto de entrada, que crea las piezas reales y las inyecta. Es el único sitio que conoce las tres capas. Usé módulos en vez de carpetas para que las dependencias queden declaradas en `Package.swift`: Presentation no depende de Data, y si un tipo de Data se cuela en una vista, el módulo deja de compilar por separado.

Los errores siguen el mismo camino. Data traduce los fallos de red y de decodificación a `SearchError` (sin conexión, servicio no disponible o respuesta inválida), y Presentation decide el texto que se ve.

Uso Swift 6 con comprobación estricta de concurrencia y sin `@unchecked Sendable`. El ViewModel es `@MainActor` y `@Observable`, y la caché es un `actor`.

## Cancelación

Busco mientras escribes, con una espera de 300 ms para no lanzar una petición por cada letra. El dueño de la búsqueda es el `SearchViewModel`: guarda la `Task` en curso y, cada vez que cambia el texto, la cancela antes de lanzar la siguiente. La espera es un `Task.sleep` dentro de esa misma tarea, así que una letra nueva la corta antes de llegar a la red.

Si la búsqueda ya estaba en la red, la cancelación llega hasta `URLSession`, que corta la petición. Aun así no me fío solo de eso: después de cada `await` compruebo que la tarea no está cancelada antes de tocar el estado. Así, aunque una respuesta antigua llegue tarde, nunca se pinta encima de la nueva. En cuanto cambias el texto la lista anterior desaparece y se muestra el indicador de carga.

Lo que decide si un error se muestra es `Task.isCancelled`, no el tipo de error. Una búsqueda cancelada porque escribiste otra cosa no toca la pantalla. Pero si la búsqueda vigente acaba con un `CancellationError` (porque algo ajeno cortó la petición), se muestra un error en vez de dejar la carga encendida.

Como el ViewModel controla la tarea de búsqueda, puedo probar que, al cambiar la consulta, se cancela la tarea anterior y su respuesta se descarta aunque llegue tarde.

## Caché

`DefaultSongRepository` pone una caché delante del repositorio remoto. La caché es un `actor`, `SongSearchCache`, que guarda en memoria los resultados de cada búsqueda durante 3 minutos:

- La clave es el texto sin espacios a los lados y en minúsculas: «Radiohead» y « radiohead » son la misma búsqueda.
- Si hay una entrada válida, se devuelve sin llamar a la red. Si ha caducado, se pide a la red y se sustituye.
- Una entrada vale mientras han pasado menos de 3 minutos. Justo a los 3 minutos ya ha caducado.
- Los errores no se guardan, ni tampoco la respuesta de una búsqueda que se canceló mientras llegaba. Una lista vacía sí, porque es una respuesta válida.

El reloj se inyecta (`now: @Sendable () -> Date`), así que los tests de caducidad avanzan el tiempo a mano, sin esperas. Solo la app pasa `Date.init`.

La petición de búsqueda ignora la caché HTTP de `URLSession` (`.reloadIgnoringLocalCacheData`). iTunes responde con `Cache-Control: max-age` de un día, y sin esto, al caducar mi caché, `URLSession` podría devolver la respuesta guardada sin salir a red.

## Tests

Hay 54 tests con Swift Testing, todos sin red: la API se sustituye por mocks y la respuesta real está guardada como fixture.

- **Domain**: el caso de uso con un repositorio mock (recorta el texto, no busca con una query vacía y propaga los errores y la cancelación).
- **Data**: la caché (acierto, caducidad, el límite exacto de los 3 minutos y la clave), el repositorio con caché, la traducción de errores, la petición y el mapper.
- **Presentation**: el ViewModel con un caso de uso que responde cuando el test quiere, para comprobar que una búsqueda sustituida nunca se pinta, y el formato del detalle.

## Qué dejé fuera

La caché vive solo en memoria: no se guarda en disco ni tiene límite de entradas, y dos búsquedas iguales a la vez hacen dos peticiones.

## Estructura

```
App/                         Punto de entrada y composición de dependencias
Packages/iTunesSearchKit/
├── Sources/Domain/          Modelo, error, protocolo del repositorio y caso de uso
├── Sources/Data/            Red, DTO, mapper, caché y repositorios
├── Sources/Presentation/    Vistas SwiftUI, ViewModel y modelos de vista
└── Tests/                   Tests de cada capa
```
