import Foundation
import IOKit.pwr_mgt
import NotchyCore

/// Lo que las apps le piden a macOS sobre la energía.
public enum AsercionesDeEnergia {
    /// `true` si alguna app pide que la pantalla no se apague por inactividad. Es lo que hacen los
    /// reproductores mientras corre un video (Safari, QuickTime, IINA…), así que sirve para seguir
    /// contando tiempo de uso aunque no se toque el teclado ni el ratón.
    public static func pantallaRetenidaPorUnaApp(excluyendo propias: Int = 0) -> Bool {
        var estado: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsStatus(&estado) == kIOReturnSuccess,
            let diccionario = estado?.takeRetainedValue() as? [String: Any]
        else { return false }
        let cuenta = diccionario[kIOPMAssertPreventUserIdleDisplaySleep as String] as? Int ?? 0
        return (cuenta - max(0, propias)) > 0
    }
}

/// Mantiene la pantalla encendida con una aserción de IOKit (cerrar la tapa sí bloquea el Mac).
@MainActor
public final class AdaptadorDePantallaDespierta: PuertoDePantallaDespierta {
    nonisolated(unsafe) private var asercionID: IOPMAssertionID?

    public init() {}

    public var activa: Bool {
        asercionID != nil
    }

    public func activar(motivo: String) throws {
        guard asercionID == nil else { return }
        var id: IOPMAssertionID = 0
        let texto = motivo.isEmpty ? "Notchy: pantalla despierta" : motivo
        let resultado = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            texto as CFString,
            &id
        )
        guard resultado == kIOReturnSuccess else {
            throw NotchyError.noDisponible("No se pudo crear la aserción de energía (\(resultado)).")
        }
        asercionID = id
    }

    public func desactivar() {
        guard let id = asercionID else { return }
        IOPMAssertionRelease(id)
        asercionID = nil
    }

    deinit {
        if let id = asercionID {
            IOPMAssertionRelease(id)
        }
    }
}
