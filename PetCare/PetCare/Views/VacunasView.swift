//
//  VacunasView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData

struct VacunasView: View {
    @ObservedObject var mascota: Mascota
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest private var vacunas: FetchedResults<Vacuna>
    @State private var mostrarFormulario = false
    @State private var vacunaEnEdicion: Vacuna?

    init(mascota: Mascota) {
        self.mascota = mascota
        _vacunas = FetchRequest(
            sortDescriptors: [NSSortDescriptor(keyPath: \Vacuna.fecha, ascending: false)],
            predicate: NSPredicate(format: "mascota == %@", mascota),
            animation: .default)
    }

    var body: some View {
        List {
            ForEach(vacunas) { vacuna in
                fila(vacuna)
                    .contentShape(Rectangle())
                    .onTapGesture { vacunaEnEdicion = vacuna }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            eliminar(vacuna)
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                        }
                        Button {
                            vacunaEnEdicion = vacuna
                        } label: {
                            Label("Editar", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
            }
        }
        .scrollContentBackground(.hidden)
        .background { FondoPatitas() }
        .overlay {
            if vacunas.isEmpty {
                ContentUnavailableView("Sin vacunas",
                                       systemImage: "syringe",
                                       description: Text("Toca + para registrar la primera"))
            }
        }
        .navigationTitle("Vacunas")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { mostrarFormulario = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
        }
        .sheet(isPresented: $mostrarFormulario) {
            AgregarVacunaView(mascota: mascota)
        }
        .sheet(item: $vacunaEnEdicion) { vacuna in
            AgregarVacunaView(mascota: mascota, vacuna: vacuna)
        }
    }

    private func fila(_ vacuna: Vacuna) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(vacuna.nombre ?? "Sin nombre")
                    .font(.headline)
                Spacer()
                if let estado = EstadoRefuerzo.desde(vacuna.proximaFecha) {
                    Text(estado.texto)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(estado.color.opacity(0.15), in: Capsule())
                        .foregroundStyle(estado.color)
                }
            }
            if let fecha = vacuna.fecha {
                Text("Aplicada: \(fecha.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let vet = vacuna.veterinario, !vet.isEmpty {
                Text(vet)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let notas = vacuna.notas, !notas.isEmpty {
                Text(notas)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func eliminar(_ vacuna: Vacuna) {
        viewContext.delete(vacuna)
        try? viewContext.save()
    }
}
