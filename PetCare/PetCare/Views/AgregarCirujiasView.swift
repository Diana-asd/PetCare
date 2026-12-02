//
//  AgregarCirujiasView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData

struct AgregarCirugiaView: View {
    let mascota: Mascota
    let cirugia: Cirugia?

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var nombre: String
    @State private var gravedad: String
    @State private var fecha: Date
    @State private var veterinario: String
    @State private var notas: String

    init(mascota: Mascota, cirugia: Cirugia? = nil) {
        self.mascota = mascota
        self.cirugia = cirugia
        _nombre = State(initialValue: cirugia?.nombre ?? "")
        _gravedad = State(initialValue: cirugia?.gravedad ?? "Menor")
        _fecha = State(initialValue: cirugia?.fecha ?? Date())
        _veterinario = State(initialValue: cirugia?.veterinario ?? "")
        _notas = State(initialValue: cirugia?.notas ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Cirugía") {
                    TextField("Nombre (ej. Esterilización)", text: $nombre)
                    Picker("Tipo", selection: $gravedad) {
                        Text("Menor").tag("Menor")
                        Text("Mayor").tag("Mayor")
                    }
                    .pickerStyle(.segmented)
                    DatePicker("Fecha", selection: $fecha,
                               in: ...Date(), displayedComponents: .date)
                }
                Section("Detalles") {
                    TextField("Veterinario o clínica (opcional)", text: $veterinario)
                    TextField("Notas (opcional)", text: $notas, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background { FondoPatitas() }
            .navigationTitle(cirugia == nil ? "Nueva cirugía" : "Editar cirugía")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: guardar)
                        .disabled(nombre.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func guardar() {
        let destino = cirugia ?? Cirugia(context: viewContext)
        if cirugia == nil {
            destino.id = UUID()
            destino.mascota = mascota
        }
        destino.nombre = nombre.trimmingCharacters(in: .whitespaces)
        destino.gravedad = gravedad
        destino.fecha = fecha
        destino.veterinario = veterinario.isEmpty ? nil : veterinario
        destino.notas = notas.isEmpty ? nil : notas
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar la cirugía: \(error)")
        }
    }
}
