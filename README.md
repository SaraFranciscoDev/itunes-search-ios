# iTunes Search

App iOS en SwiftUI que busca canciones en la iTunes Search API, con caché en memoria por búsqueda y cancelación de las peticiones anteriores.

> En desarrollo.

## Requisitos

- Probado con Xcode 27
- iOS 17 o superior

## Cómo ejecutarla

1. Abre `iTunesSearch.xcodeproj`.
2. Elige el esquema `iTunesSearch` y un simulador de iPhone.
3. `⌘R` para ejecutar y `⌘U` para lanzar los tests.

El proyecto se genera con [XcodeGen](https://github.com/yonaskolb/XcodeGen) a partir de `project.yml`. Si cambias la configuración, regenéralo con `xcodegen generate`.

## Estructura

```
App/                         Punto de entrada y composición de dependencias
Packages/iTunesSearchKit/
├── Sources/Domain/          Modelos, protocolos de repositorio y casos de uso
├── Sources/Data/            Red, DTOs, caché e implementación de repositorios
├── Sources/Presentation/    Vistas SwiftUI y ViewModels
└── Tests/                   Tests de cada capa
```
