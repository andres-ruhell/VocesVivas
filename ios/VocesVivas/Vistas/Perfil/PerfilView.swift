import SwiftUI

/// Perfil: racha, puntos, avance por curso y medallas.
struct PerfilView: View {
    @EnvironmentObject private var progreso: ProgresoRepositorio
    @StateObject private var modelo: PerfilViewModel

    init(progreso: ProgresoRepositorio) {
        _modelo = StateObject(wrappedValue: PerfilViewModel(progreso: progreso))
    }

    private let columnas = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    tarjetaRacha
                    LazyVGrid(columns: columnas, spacing: 12) {
                        ForEach(modelo.datos) { dato in
                            TarjetaDato(valor: dato.valor, etiqueta: dato.etiqueta, icono: dato.icono)
                        }
                    }
                    .padding(.horizontal)
                    avanceCursos
                    medallas
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Perfil")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { AjustesView() } label: { Image(systemName: "gearshape.fill") }
                        .accessibilityLabel("Ajustes")
                }
            }
        }
    }

    private var tarjetaRacha: some View {
        HStack(spacing: 14) {
            Image(systemName: "flame.fill")
                .font(.system(size: 38))
                .foregroundStyle(modelo.rachaViva ? Tema.oro : Color(.systemGray3))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(progreso.estado.racha) \(progreso.estado.racha == 1 ? "día" : "días") de racha")
                    .font(.title3.bold())
                Text(modelo.rachaViva
                     ? "Sigue así: practica un poco cada día."
                     : "Haz una lección hoy para empezar otra racha.")
                    .font(.caption)
                    .foregroundStyle(Tema.grisTexto)
            }
            Spacer()
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }

    private var avanceCursos: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tus cursos").font(.headline)
            ForEach(modelo.avancePorLengua(), id: \.lengua) { fila in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(fila.lengua).font(.subheadline.weight(.medium))
                        Spacer()
                        Text("\(fila.hechas)/\(fila.total)")
                            .font(.caption.bold())
                            .foregroundStyle(Tema.grisTexto)
                    }
                    BarraProgreso(avance: Double(fila.hechas) / Double(max(fila.total, 1)), alto: 10)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }

    private var medallas: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Medallas").font(.headline)
            LazyVGrid(columns: columnas, spacing: 12) {
                ForEach(modelo.logros(), id: \.logro.id) { par in
                    VStack(spacing: 6) {
                        Image(systemName: par.logro.icono)
                            .font(.title2)
                            .foregroundStyle(par.desbloqueado ? Tema.oro : Color(.systemGray3))
                            .frame(width: 52, height: 52)
                            .background(par.desbloqueado ? Tema.oro.opacity(0.14) : Color(.systemGray6),
                                        in: Circle())
                        Text(par.logro.titulo).font(.caption.bold())
                        Text(par.logro.detalle)
                            .font(.caption2)
                            .foregroundStyle(Tema.grisTexto)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .opacity(par.desbloqueado ? 1 : 0.55)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: Tema.radio))
        .padding(.horizontal)
    }
}
