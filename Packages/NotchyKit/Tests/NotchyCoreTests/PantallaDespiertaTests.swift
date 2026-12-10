import NotchyCore
import NotchyTestSupport
import Testing

@MainActor
@Suite struct PantallaDespiertaTests {
    @Test func alternarEnciendeYApaga() {
        let puerto = PantallaDespiertaFalsa()
        let modelo = ModeloDePantallaDespierta(puerto: puerto)

        #expect(!modelo.activa)
        modelo.alternar()
        #expect(modelo.activa)
        #expect(puerto.activa)
        #expect(puerto.activaciones == 1)
        #expect(puerto.desactivaciones == 0)

        modelo.alternar()
        #expect(!modelo.activa)
        #expect(!puerto.activa)
        #expect(puerto.activaciones == 1)
        #expect(puerto.desactivaciones == 1)
    }

    @Test func activarDosVecesSoloCreaUnaAsercion() {
        let puerto = PantallaDespiertaFalsa()
        let modelo = ModeloDePantallaDespierta(puerto: puerto)

        modelo.activar()
        modelo.activar()
        #expect(modelo.activa)
        #expect(puerto.activaciones == 1)

        modelo.desactivar()
        modelo.desactivar()
        #expect(!modelo.activa)
        #expect(puerto.desactivaciones == 1)
    }

    @Test func siFallaAlActivarQuedaDesactivada() {
        let puerto = PantallaDespiertaFalsa()
        puerto.errorAlActivar = NotchyError.noDisponible("sin permiso de energía")
        let modelo = ModeloDePantallaDespierta(puerto: puerto)

        modelo.alternar()
        #expect(!modelo.activa)
        #expect(!puerto.activa)
        #expect(puerto.activaciones == 0)
    }
}
