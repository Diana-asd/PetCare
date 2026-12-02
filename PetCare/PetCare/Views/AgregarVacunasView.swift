//
//  AgregarVacunasView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData

struct AgregarVacunaView: View {
    let mascota: Mascota
    let vacuna: Vacuna?

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var nombre: String
    @State private var fecha: Date
    @State private var programarRefuerzo: Bool
    @State private var proximaFecha: Date
    @State private var veterinario: String
    @State private var notas: String

    init(mascota: Mascota, vacuna: Vacuna? = nil) {
        self.mascota = mascota
        self.vacuna = vacuna
        let enUnAnio = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
        _nombre = State(initialValue: vacuna?.nombre ?? "")
        _fecha = State(initialValue: vacuna?.fecha ?? Date())
        _programarRefuerzo = State(initialValue: vacuna?.proximaFecha != nil)
        _proximaFecha = State(initialValue: vacuna?.proximaFecha ?? enUnAnio)
        _veterinario = State(initialValue: vacuna?.veterinario ?? "")
        _notas = State(initialValue: vacuna?.notas ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Vacuna") {
                    TextField("Nombre (ej. Antirrábica)", text: $nombre)
                    DatePicker("Fecha de aplicación", selection: $fecha,
                               in: ...Date(), displayedComponents: .date)
                }
                Section("Refuerzo") {
                    Toggle("Programar próximo refuerzo", isOn: $programarRefuerzo)
                    if programarRefuerzo {
                        DatePicker("Próxima fecha", selection: $proximaFecha,
                                   in: fecha..., displayedComponents: .date)
                    }
                }
                Section("Detalles") {
                    TextField("Veterinario o clínica (opcional)", text: $veterinario)
                    TextField("Notas (opcional)", text: $notas, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background { FondoPatitas() }
            .navigationTitle(vacuna == nil ? "Nueva vacuna" : "Editar vacuna")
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
        let destino = vacuna ?? Vacuna(context: viewContext)
        if vacuna == nil {
            destino.id = UUID()
            destino.mascota = mascota
        }
        destino.nombre = nombre.trimmingCharacters(in: .whitespaces)
        destino.fecha = fecha
        destino.proximaFecha = programarRefuerzo ? proximaFecha : nil
        destino.veterinario = veterinario.isEmpty ? nil : veterinario
        destino.notas = notas.isEmpty ? nil : notas
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar la vacuna: \(error)")
        }
    }
}
