//
//  AgregarDesparacitacionesView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData

struct AgregarDesparasitacionView: View {
    let mascota: Mascota
    let registro: Desparasitacion?

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var producto: String
    @State private var tipo: String
    @State private var fecha: Date
    @State private var programarRefuerzo: Bool
    @State private var proximaFecha: Date
    @State private var notas: String

    private let tipos = ["Interna", "Externa", "Ambas"]

    init(mascota: Mascota, registro: Desparasitacion? = nil) {
        self.mascota = mascota
        self.registro = registro
        let en3Meses = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
        _producto = State(initialValue: registro?.producto ?? "")
        _tipo = State(initialValue: registro?.tipo ?? "Interna")
        _fecha = State(initialValue: registro?.fecha ?? Date())
        _programarRefuerzo = State(initialValue: registro == nil ? true : registro?.proximaFecha != nil)
        _proximaFecha = State(initialValue: registro?.proximaFecha ?? en3Meses)
        _notas = State(initialValue: registro?.notas ?? "")
    }

    private var opcionesTipo: [String] {
        tipos.contains(tipo) || tipo.isEmpty ? tipos : tipos + [tipo]
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Desparasitación") {
                    TextField("Producto (ej. Drontal)", text: $producto)
                    Picker("Tipo", selection: $tipo) {
                        ForEach(opcionesTipo, id: \.self) { Text($0) }
                    }
                    DatePicker("Fecha de aplicación", selection: $fecha,
                               in: ...Date(), displayedComponents: .date)
                }
                Section("Próxima dosis") {
                    Toggle("Programar próxima dosis", isOn: $programarRefuerzo)
                    if programarRefuerzo {
                        DatePicker("Próxima fecha", selection: $proximaFecha,
                                   in: fecha..., displayedComponents: .date)
                    }
                }
                Section("Notas") {
                    TextField("Notas (opcional)", text: $notas, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background { FondoPatitas() }
            .navigationTitle(registro == nil ? "Nueva desparasitación" : "Editar desparasitación")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: guardar)
                        .disabled(producto.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func guardar() {
        let destino = registro ?? Desparasitacion(context: viewContext)
        if registro == nil {
            destino.id = UUID()
            destino.mascota = mascota
        }
        destino.producto = producto.trimmingCharacters(in: .whitespaces)
        destino.tipo = tipo
        destino.fecha = fecha
        destino.proximaFecha = programarRefuerzo ? proximaFecha : nil
        destino.notas = notas.isEmpty ? nil : notas
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar la desparasitación: \(error)")
        }
    }
}
