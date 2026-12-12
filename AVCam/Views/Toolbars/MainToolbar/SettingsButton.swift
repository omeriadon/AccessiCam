//
//  SettingsButton.swift
//  AccessiCam
//
//  Created by Adon Omeri on 17/7/2025.
//  Copyright © 2025 Apple. All rights reserved.
//

import SwiftUI

struct SettingsButton: View {
    @State var showSettings = false

    var body: some View {
        Button {
            showSettings = true
        } label: {
            Label("Settings", systemImage: "gear")
                .labelStyle(.iconOnly)
        }
        .sheet(isPresented: $showSettings) {
            Text("rtgbfdv")
        }
    }
}
