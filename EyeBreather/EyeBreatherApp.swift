//
//  EyeBreatherApp.swift
//  EyeBreather
//
//  Created by lamther on 2026/1/27.
//

import SwiftUI

@main
struct EyeBreatherApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // 菜单栏应用
        MenuBarExtra {
            MenuBarView()
        } label: {
            Image(systemName: "eye")
        }
        .menuBarExtraStyle(.window)
    }
}
