//
//  Spinal_RehabApp.swift
//  Spinal-Rehab
//
//  Created by Hari Dass Khalsa on 6/4/26.
//

import SwiftUI
internal import Combine
import PostgresKit

class globalDataRec: ObservableObject{
    @Published var loggedIn: Bool = false
    @Published   var loggedInRec = PostgresKit.logInRec(database: "spinal_rehab")
    @Published var disablePtList: Bool = false

}

/*class AlertManager: ObservableObject {
    @Published var isAlertPresented: Bool = false
    @Published var alertTitle: String = ""
    @Published var alertMessage: String = ""

    func showCustomAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        isAlertPresented = true // Changing this property triggers the UI update
    }
}*/

@main
struct Spinal_RehabApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    @StateObject private var globalData = globalDataRec()
    @State private var isAuthenticated: Bool = false

    var body: some View {
        //      let _ = print("[RootView] body re-evaluating, loggedIn = \(globalData.loggedIn)")
        return Group {
            if !isAuthenticated {
                AuthenticateView(isAuthenticated: $isAuthenticated)
            } else if globalData.loggedIn {
                AppTabView()
            } else {
                LogInIView()
            }
        }
        .environmentObject(globalData)
    }
}
