//
//  AgregarAlergiasView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData

struct AgregarAlergiaView: View {
    let mascota: Mascota
    let alergia: Alergia?

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var alergeno: String
    @State private var reaccion: String
    @State private var conoceFecha: Bool
    @State private var fechaDeteccion: Date
    @State private var notas: String

    init(mascota: Mascota, alergia: Alergia? = nil) {
        self.mascota = mascota
        self.alergia = alergia
        _alergeno = State(initialValue: alergia?.alergeno ?? "")
        _reaccion = State(initialValue: alergia?.reaccion ?? "")
        _conoceFecha = State(initialValue: alergia?.fechaDeteccion != nil)
        _fechaDeteccion = State(initialValue: alergia?.fechaDeteccion ?? Date())
        _notas = State(initialValue: alergia?.notas ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Alergia") {
                    TextField("A qué es alérgica (ej. pollo, penicilina)", text: $alergeno)
                    TextField("Reacción (ej. picazón, vómitos)", text: $reaccion)
                }
                Section("Detección") {
                    Toggle("Conozco la fecha", isOn: $conoceFecha)
                    if conoceFecha {
                        DatePicker("Fecha", selection: $fechaDeteccion,
                                   in: ...Date(), displayedComponents: .date)
                    }
                }
                Section("Notas") {
                    TextField("Notas (opcional)", text: $notas, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background { FondoPatitas() }
            .navigationTitle(alergia == nil ? "Nueva alergia" : "Editar alergia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: guardar)
                        .disabled(alergeno.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func guardar() {
        let destino = alergia ?? Alergia(context: viewContext)
        if alergia == nil {
            destino.id = UUID()
            destino.mascota = mascota
        }
        destino.alergeno = alergeno.trimmingCharacters(in: .whitespaces)
        destino.reaccion = reaccion.isEmpty ? nil : reaccion
        destino.fechaDeteccion = conoceFecha ? fechaDeteccion : nil
        destino.notas = notas.isEmpty ? nil : notas
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar la alergia: \(error)")
        }
    }
}
