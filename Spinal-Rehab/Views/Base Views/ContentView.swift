//
//  ContentView.swift
//  Spinal-Rehab
//
//  Created by Hari Dass Khalsa on 6/4/26.
//

import SwiftUI
import PostgresKit

struct ContentView: View {
    @EnvironmentObject var globalData: globalDataRec
    @State var patientList: [PatientData] = []
    @State var patientRecord = PatientData()
    @State private var selectedPt: Int? // patient.ID?
    @State private var disableTable: Bool = false
    @State private var searchText: String = ""
    @State private var columnVisibility = NavigationSplitViewVisibility.all // or .doubleColumn
    @State private var editPatient: Bool = false
    @State private var addingPatient: Bool = false
    @State private var confirmDelete: Bool = false
    
    var filteredNames: [PatientData] {
        if searchText.isEmpty {
            return patientList
        } else {
            return patientList.filter { $0.lastname.localizedCaseInsensitiveContains(searchText) }
        }
    }
    var body: some View {
       
      //  NavigationSplitView(columnVisibility: $columnVisibility) {
        VStack {
            
            
            VStack {
                HStack{
                    Text("Last Name")
                    TextField("Search", text: $searchText)
                    Button("New Patient") {
                        selectedPt = nil
                        patientRecord = PatientData()
                        addingPatient = true
                    }
                    Button("Delete Patient", role: .destructive) {
                        confirmDelete = true
                    }
                    .disabled(patientRecord.id == 0)
                    .confirmationDialog("Delete \(patientRecord.fullname) and all their test data?",
                                        isPresented: $confirmDelete) {
                        Button("Delete", role: .destructive) {
                            Task { await deleteSelectedPatient() }
                        }
                    } message: {
                        Text("This cannot be undone.")
                    }
                }
                Table(filteredNames, selection: $selectedPt) {
                    TableColumn("Name", value: \.fullname)
                }
                .disabled(disableTable)
                .onChange(of: selectedPt) {oldValue, newValue in
                    if let specificIndex = patientList.firstIndex(where: { $0.id == newValue }) {
                        patientRecord = patientList[specificIndex]
                    }
                }
                .onChange(of: patientRecord) {oldValue, newValue in
                    if let specificIndex = patientList.firstIndex(where: { $0.id == newValue.id }) {
                        patientList[specificIndex] = newValue
                    } else if newValue.id != 0 {
                        // Newly saved patient: saveRec assigned its id, add it to the list
                        patientList.append(newValue)
                        selectedPt = newValue.id
                        addingPatient = false
                    }
                }
             
            }
            .frame(width: 400, height: 300)
            
            .padding()
            .task {
                await loadPatientList()
            }
            
            
            
            DetailView(patientRecord: $patientRecord, disableTable: $disableTable, addingPatient: addingPatient)
                .padding(.bottom, 30.0)
            
        }
      

        
      //  .onAppear { print("[ContentView] onAppear") }
    } // body
      
    
    
    func deleteSelectedPatient() async {
        let deleteId = patientRecord.id
        guard deleteId != 0 else { return }
        await patientClass.deletePatient(id: deleteId)
        patientList.removeAll { $0.id == deleteId }
        selectedPt = nil
        patientRecord = PatientData()
        addingPatient = false
    }

    func loadPatientList() async {
        let myConnection = patientClass()
        let list = await myConnection.buildPatientist()
        patientList = list
    }

}

#Preview {
    ContentView()
}
