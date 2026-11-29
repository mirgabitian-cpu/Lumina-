import SwiftUI
import UIKit

@main
struct LuminaApp: App {
    @StateObject private var library = ImportLibrary()
    @StateObject private var console = ConsoleStore()

    var body: some Scene {
        WindowGroup {
            LuminaRootView()
                .environmentObject(library)
                .environmentObject(console)
                .preferredColorScheme(.dark)
                .tint(LuminaPalette.mint)
        }
    }
}

enum LuminaPalette {
    static let ink = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.085, green: 0.105, blue: 0.145)
    static let mint = Color(red: 0.48, green: 0.94, blue: 0.78)
    static let lilac = Color(red: 0.70, green: 0.66, blue: 1.0)
    static let muted = Color(red: 0.62, green: 0.68, blue: 0.76)
}

struct LuminaRootView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            DashboardView().tabItem { Label("Обзор", systemImage: "sparkles") }.tag(0)
            TweaksView().tabItem { Label("Библиотека", systemImage: "square.grid.2x2") }.tag(1)
            LibraryView().tabItem { Label("Файлы", systemImage: "doc.text.magnifyingglass") }.tag(2)
            GuideView().tabItem { Label("Гид", systemImage: "book.closed") }.tag(3)
        }
        .background(LuminaPalette.ink.ignoresSafeArea())
    }
}

struct LuminaBackground: View {
    var body: some View {
        ZStack {
            LuminaPalette.ink.ignoresSafeArea()
            RadialGradient(colors: [LuminaPalette.lilac.opacity(0.15), .clear], center: .topTrailing, startRadius: 2, endRadius: 380)
                .ignoresSafeArea()
            RadialGradient(colors: [LuminaPalette.mint.opacity(0.09), .clear], center: .bottomLeading, startRadius: 2, endRadius: 320)
                .ignoresSafeArea()
        }
    }
}

struct GlassPanel<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content.padding(18)
            .background(.ultraThinMaterial.opacity(0.72), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.09), lineWidth: 1))
    }
}

struct ScreenTitle: View {
    let title: String
    var subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(size: 32, weight: .semibold, design: .rounded)).tracking(-1.2)
            Text(subtitle).font(.subheadline).foregroundStyle(LuminaPalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.top, 12)
    }
}
