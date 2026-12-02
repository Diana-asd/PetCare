//
//  AgregarEnfermedadesView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData

struct AgregarEnfermedadView: View {
    let mascota: Mascota
    let enfermedad: Enfermedad?

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var nombre: String
    @State private var fechaInicio: Date
    @State private var estado: String
    @State private var tratamiento: String
    @State private var notas: String

    init(mascota: Mascota, enfermedad: Enfermedad? = nil) {
        self.mascota = mascota
        self.enfermedad = enfermedad
        _nombre = State(initialValue: enfermedad?.nombre ?? "")
        _fechaInicio = State(initialValue: enfermedad?.fechaInicio ?? Date())
        _estado = State(initialValue: enfermedad?.estado ?? "Activa")
        _tratamiento = State(initialValue: enfermedad?.tratamiento ?? "")
        _notas = State(initialValue: enfermedad?.notas ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Enfermedad") {
                    TextField("Nombre o diagnóstico", text: $nombre)
                    DatePicker("Fecha de inicio", selection: $fechaInicio,
                               in: ...Date(), displayedComponents: .date)
                    Picker("Estado", selection: $estado) {
                        Text("Activa").tag("Activa")
                        Text("Resuelta").tag("Resuelta")
                    }
                    .pickerStyle(.segmented)
                }
                Section("Tratamiento") {
                    TextField("Tratamiento (opcional)", text: $tratamiento, axis: .vertical)
                }
                Section("Notas") {
                    TextField("Notas (opcional)", text: $notas, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background { FondoPatitas() }
            .navigationTitle(enfermedad == nil ? "Nueva enfermedad" : "Editar enfermedad")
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
        let destino = enfermedad ?? Enfermedad(context: viewContext)
        if enfermedad == nil {
            destino.id = UUID()
            destino.mascota = mascota
        }
        destino.nombre = nombre.trimmingCharacters(in: .whitespaces)
        destino.fechaInicio = fechaInicio
        destino.estado = estado
        destino.tratamiento = tratamiento.isEmpty ? nil : tratamiento
        destino.notas = notas.isEmpty ? nil : notas
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar la enfermedad: \(error)")
        }
    }
}
