import SwiftUI
import UserNotifications

/// Ajustes: el recordatorio diario y el borrado del avance.
struct AjustesView: View {
    @EnvironmentObject private var progreso: ProgresoRepositorio
    @StateObject private var notificaciones = Notificaciones.compartido
    @State private var hora = Calendar.current.date(from: DateComponents(hour: 20, minute: 0)) ?? Date()
    @State private var aviso: String?
    @State private var confirmarBorrado = false

    var body: some View {
        List {
            Section("Permiso de notificaciones") {
                LabeledContent("Estado", value: textoEstado)
                if notificaciones.estado == .notDetermined {
                    Button("Activar notificaciones") { notificaciones.pedirPermiso() }
                } else if notificaciones.estado == .denied {
                    Text("Dijiste que no. Actívalas en Ajustes › Voces Vivas › Notificaciones. La palabra del día sigue visible dentro de la app.")
                        .font(.caption).foregroundStyle(Tema.grisTexto)
                }
            }

            Section("Palabra del día") {
                DatePicker("Hora del recordatorio", selection: $hora, displayedComponents: .hourAndMinute)
                Button("Programar todos los días") {
                    let partes = Calendar.current.dateComponents([.hour, .minute], from: hora)
                    notificaciones.programarDiario(hora: partes.hour ?? 20, minuto: partes.minute ?? 0)
                    aviso = "Listo: te avisará todos los días a esa hora."
                }
                .disabled(notificaciones.estado != .authorized)
                Button("Mandar una de prueba en 10 segundos") {
                    notificaciones.programarPrueba()
                    aviso = "Llega en 10 segundos. Puedes dejar la app abierta o cerrarla."
                }
                .disabled(notificaciones.estado != .authorized)
            }

            if !notificaciones.pendientes.isEmpty {
                Section("Programadas") {
                    ForEach(notificaciones.pendientes, id: \.identifier) { solicitud in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(solicitud.content.title).font(.headline)
                            Text(descripcion(de: solicitud))
                                .font(.caption).foregroundStyle(Tema.grisTexto)
                        }
                    }
                    Button("Cancelar todas", role: .destructive) {
                        notificaciones.cancelarTodo()
                        aviso = nil
                    }
                }
            }

            if let aviso {
                Section { Text(aviso).font(.callout).foregroundStyle(Tema.grisTexto) }
            }

            Section("Avance") {
                Button("Borrar mi avance", role: .destructive) { confirmarBorrado = true }
                Text("Se borran la racha, los puntos y las lecciones terminadas. No hay forma de recuperarlos.")
                    .font(.caption).foregroundStyle(Tema.grisTexto)
            }
        }
        .navigationTitle("Ajustes")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { notificaciones.revisarEstado() }
        .confirmationDialog("¿Borrar todo tu avance?", isPresented: $confirmarBorrado, titleVisibility: .visible) {
            Button("Borrar todo", role: .destructive) { progreso.reiniciar() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Esto no se puede deshacer.")
        }
    }

    private var textoEstado: String {
        switch notificaciones.estado {
        case .authorized, .provisional, .ephemeral: return "permitidas"
        case .denied: return "bloqueadas"
        default: return "sin decidir"
        }
    }

    private func descripcion(de solicitud: UNNotificationRequest) -> String {
        if let calendario = solicitud.trigger as? UNCalendarNotificationTrigger {
            let partes = calendario.dateComponents
            return String(format: "todos los días a las %02d:%02d", partes.hour ?? 0, partes.minute ?? 0)
        }
        if let intervalo = solicitud.trigger as? UNTimeIntervalNotificationTrigger {
            return "en \(Int(intervalo.timeInterval)) segundos"
        }
        return "programada"
    }
}
