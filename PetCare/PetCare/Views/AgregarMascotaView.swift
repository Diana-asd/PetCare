//
//  AgregarMascotaView.swift
//  PetCare
//
//  Created by Christian on 23/11/26.
//
import SwiftUI
import CoreData
import PhotosUI
import FirebaseAuth

struct AgregarMascotaView: View {
    let mascota: Mascota?

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var nombre: String
    @State private var especie: String
    @State private var raza: String
    @State private var sexo: String
    @State private var conoceFecha: Bool
    @State private var fechaNac: Date
    @State private var notas: String
    @State private var fotoItem: PhotosPickerItem?
    @State private var fotoData: Data?

    private let especies = ["Perro", "Gato", "Vaca", "Cerdo", "Gallina", "Otro"]

    init(mascota: Mascota? = nil) {
        self.mascota = mascota
        _nombre = State(initialValue: mascota?.nombre ?? "")
        _especie = State(initialValue: mascota?.especie ?? "Perro")
        _raza = State(initialValue: mascota?.raza ?? "")
        _sexo = State(initialValue: mascota?.sexo ?? "Macho")
        _conoceFecha = State(initialValue: mascota == nil ? true : mascota?.fechaNac != nil)
        _fechaNac = State(initialValue: mascota?.fechaNac ?? Date())
        _notas = State(initialValue: mascota?.notas ?? "")
        _fotoData = State(initialValue: mascota?.foto)
    }

    private var opcionesEspecie: [String] {
        especies.contains(especie) ? especies : especies + [especie]
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $fotoItem, matching: .images) {
                            VStack(spacing: 8) {
                                FotoMascotaView(data: fotoData, tamano: 100)
                                Text(fotoData == nil ? "Agregar foto" : "Cambiar foto")
                                    .font(.subheadline)
                            }
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section("Datos básicos") {
                    TextField("Nombre", text: $nombre)
                    Picker("Especie", selection: $especie) {
                        ForEach(opcionesEspecie, id: \.self) { Text($0) }
                    }
                    TextField("Raza (opcional)", text: $raza)
                    Picker("Sexo", selection: $sexo) {
                        Text("Macho").tag("Macho")
                        Text("Hembra").tag("Hembra")
                    }
                }
                Section("Nacimiento") {
                    Toggle("Conozco la fecha de nacimiento", isOn: $conoceFecha)
                    if conoceFecha {
                        DatePicker("Fecha", selection: $fechaNac,
                                   in: ...Date(), displayedComponents: .date)
                    }
                }
                Section("Notas") {
                    TextField("Notas (opcional)", text: $notas, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .background { FondoPatitas() }
            .navigationTitle(mascota == nil ? "Nueva mascota" : "Editar mascota")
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
            .onChange(of: fotoItem) { _, nuevo in
                guard let nuevo else { return }
                Task {
                    if let data = try? await nuevo.loadTransferable(type: Data.self) {
                        fotoData = ImagenHelper.reducir(data)
                    }
                }
            }
        }
    }

    private func guardar() {
        let destino = mascota ?? Mascota(context: viewContext)
        if mascota == nil {
            destino.id = UUID()
            destino.propietarioUID = Auth.auth().currentUser?.uid
        }
        destino.nombre = nombre.trimmingCharacters(in: .whitespaces)
        destino.especie = especie
        destino.raza = raza.isEmpty ? nil : raza
        destino.sexo = sexo
        destino.fechaNac = conoceFecha ? fechaNac : nil
        destino.notas = notas.isEmpty ? nil : notas
        destino.foto = fotoData
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error al guardar la mascota: \(error)")
        }
    }
}
