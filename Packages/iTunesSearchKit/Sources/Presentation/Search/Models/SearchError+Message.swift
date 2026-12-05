import Domain

extension SearchError {
    var message: String {
        switch self {
        case .noConnection:
            "Revisa tu conexión a internet y vuelve a intentarlo."
        case .serviceUnavailable:
            "El servicio de búsqueda no está disponible ahora mismo. Vuelve a intentarlo en un momento."
        case .invalidResponse:
            "El servicio de búsqueda ha enviado una respuesta inesperada. Vuelve a intentarlo en un momento."
        }
    }
}
