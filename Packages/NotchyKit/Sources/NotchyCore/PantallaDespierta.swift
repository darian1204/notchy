import Foundation
import OSLog
import Observation

/// Puerto de plataforma para evitar que la pantalla se apague por inactividad.
@MainActor
public protocol PuertoDePantallaDespierta: AnyObject {
    var activa: Bool { get }
    func activar(motivo: String) throws
    func desactivar()
}

/// Controla el estado de "mantener la pantalla encendida" en la isla (sin persistir entre reinicios).
@Observable
@MainActor
public final class ModeloDePantallaDespierta {
    public private(set) var activa = false

    /// Avisa cuando cambia `activa`, para que el coordinador pida o retire el estado compacto.
    @ObservationIgnored public var alCambiar: (@MainActor (Bool) -> Void)?
    @ObservationIgnored private let puerto: any PuertoDePantallaDespierta
    @ObservationIgnored private let log = Registro.de(.isla)

    public init(puerto: any PuertoDePantallaDespierta) {
        self.puerto = puerto
    }

    public func alternar() {
        if activa {
            desactivar()
        } else {
            activar()
        }
    }

    public func activar(motivo: String = "Notchy: pantalla despierta") {
        guard !activa else { return }
        do {
            try puerto.activar(motivo: motivo)
            activa = true
            alCambiar?(true)
        } catch {
            activa = false
            log.error("No se pudo mantener la pantalla encendida: \(error.localizedDescription, privacy: .public)")
        }
    }

    public func desactivar() {
        guard activa || puerto.activa else { return }
        puerto.desactivar()
        let cambio = activa
        activa = false
        if cambio {
            alCambiar?(false)
        }
    }
}
