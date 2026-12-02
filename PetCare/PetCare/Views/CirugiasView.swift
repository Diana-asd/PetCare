//
//  CirugiasView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData

struct CirugiasView: View {
    @ObservedObject var mascota: Mascota
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest private var cirugias: FetchedResults<Cirugia>
    @State private var mostrarFormulario = false
    @State private var cirugiaEnEdicion: Cirugia?

    init(mascota: Mascota) {
        self.mascota = mascota
        _cirugias = FetchRequest(
            sortDescriptors: [NSSortDescriptor(keyPath: \Cirugia.fecha, ascending: false)],
            predicate: NSPredicate(format: "mascota == %@", mascota),
            animation: .default)
    }

    var body: some View {
        List {
            ForEach(cirugias) { cirugia in
                fila(cirugia)
                    .contentShape(Rectangle())
                    .onTapGesture { cirugiaEnEdicion = cirugia }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            eliminar(cirugia)
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                        }
                        Button {
                            cirugiaEnEdicion = cirugia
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
            if cirugias.isEmpty {
                ContentUnavailableView("Sin cirugías",
                                       systemImage: "scissors",
                                       description: Text("Toca + para registrar una"))
            }
        }
        .navigationTitle("Cirugías")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { mostrarFormulario = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
        }
        .sheet(isPresented: $mostrarFormulario) {
            AgregarCirugiaView(mascota: mascota)
        }
        .sheet(item: $cirugiaEnEdicion) { cirugia in
            AgregarCirugiaView(mascota: mascota, cirugia: cirugia)
        }
    }

    private func fila(_ cirugia: Cirugia) -> some View {
        let gravedad = cirugia.gravedad ?? "Menor"
        let color: Color = gravedad == "Mayor" ? .red : .blue
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(cirugia.nombre ?? "Sin nombre")
                    .font(.headline)
                Spacer()
                Text("Cirugía \(gravedad.lowercased())")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.15), in: Capsule())
                    .foregroundStyle(color)
            }
            if let fecha = cirugia.fecha {
                Text(fecha.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let vet = cirugia.veterinario, !vet.isEmpty {
                Text(vet)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let notas = cirugia.notas, !notas.isEmpty {
                Text(notas)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func eliminar(_ cirugia: Cirugia) {
        viewContext.delete(cirugia)
        try? viewContext.save()
    }
}
