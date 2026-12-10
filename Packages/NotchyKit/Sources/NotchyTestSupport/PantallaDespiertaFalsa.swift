import Foundation
import NotchyCore

/// Falso de `PuertoDePantallaDespierta` para pruebas sin crear aserciones de energía en macOS.
@MainActor
public final class PantallaDespiertaFalsa: PuertoDePantallaDespierta {
    public private(set) var activa = false
    public private(set) var activaciones = 0
    public private(set) var desactivaciones = 0
    public private(set) var ultimoMotivo: String?
    public var errorAlActivar: (any Error)?

    public init() {}

    public func activar(motivo: String) throws {
        if let errorAlActivar {
            throw errorAlActivar
        }
        guard !activa else { return }
        activa = true
        activaciones += 1
        ultimoMotivo = motivo
    }

    public func desactivar() {
        guard activa else { return }
        activa = false
        desactivaciones += 1
    }
}
