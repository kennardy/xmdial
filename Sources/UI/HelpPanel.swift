import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct DiagnosticPanel: View {
    @ObservedObject var model: XMDialModel
    let tint: Color
    @State private var note = ""
    var body: some View {
        let report = Report(model)
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Text(L("Report preview")).font(.headline)
                Spacer()
                Button { model.sony.inspect() } label: { Image(systemName:"arrow.clockwise") }
                    .buttonStyle(.plain).help(L("Refresh diagnostics")).accessibilityLabel(L("Refresh diagnostics"))
            }
            ScrollView {
                VStack(spacing:8) {
                    ForEach(report.rows.indices,id:\.self) { i in
                        let row = report.rows[i]
                        HStack(alignment:.firstTextBaseline,spacing:7) {
                            Text(row.0).foregroundStyle(.secondary).frame(width:110,alignment:.leading)
                            Text(row.1).multilineTextAlignment(.trailing).frame(maxWidth:.infinity,alignment:.trailing)
                        }.fixedSize(horizontal:false,vertical:true).accessibilityElement(children:.combine)
                        if i+1 < report.rows.count { Divider() }
                    }
                }.font(.system(size:12)).padding(11)
            }.frame(height:310).background(Color.primary.opacity(0.05),in:RoundedRectangle(cornerRadius:12))
            Text(L("Only the fields above are included. Nothing is sent automatically."))
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            Button(L("Copy diagnostics")) {
                let board = NSPasteboard.general
                board.clearContents()
                note = board.setString(report.text,forType:.string) ? K("Copied") : K("Copy failed")
            }.buttonStyle(.borderedProminent).tint(tint)
            HStack {
                Button(L("Export report…")) { export(report.text) }
                Spacer()
                Text(L(note)).foregroundStyle(.secondary).font(.caption)
            }
        }.onAppear { model.sony.inspect() }
    }
    private func export(_ text: String) {
        let dialog = NSSavePanel()
        dialog.nameFieldStringValue = "XMDial.txt"
        dialog.allowedContentTypes = [.plainText]
        dialog.begin { result in
            guard result == .OK, let url = dialog.url else { return }
            do { try text.write(to:url,atomically:true,encoding:.utf8); note = K("Saved") }
            catch {
                note = K("Save failed")
                let alert = NSAlert()
                alert.messageText = L("Save failed")
                alert.runModal()
            }
        }
    }
}

struct AboutPanel: View {
    let tint: Color
    @State private var checking = false
    @State private var result: String?
    @State private var update: String?
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack(spacing:13) {
                Image(nsImage:NSApp.applicationIconImage).resizable().frame(width:66,height:66)
                VStack(alignment:.leading,spacing:3) {
                    Text("XMDial").font(.title2.weight(.semibold))
                    Text(Release.version + " · Apple Silicon").font(.callout).foregroundStyle(.secondary)
                }
            }
            Text(L("Independent software. Not affiliated with Sony.")).fixedSize(horizontal:false,vertical:true)
                .font(.callout).foregroundStyle(.secondary)
            HStack(spacing:16) {
                Link("GitHub",destination:Release.home)
                Link("Issues",destination:Release.home.appendingPathComponent("issues"))
                Link("Releases",destination:Release.home.appendingPathComponent("releases"))
            }.tint(tint)
            HStack(spacing:16) {
                Button("XMDial Community License 1.1 (EN)") { openTerms("LICENSE") }
                Button("CLA (EN)") { openTerms("CLA") }
            }.buttonStyle(.link).tint(tint).font(.callout)
            Divider()
            Button(checking ? L("Checking…") : L("Check for updates")) {
                checking = true; update = nil; result = nil
                Task {
                    defer { checking = false }
                    do {
                        update = try await Release.check()
                        if update == nil { result = K("No newer releases found.") }
                    } catch { result = K("Could not check GitHub Releases. Try again later.") }
                }
            }.disabled(checking)
            if let update {
                Link(L("View {0} on GitHub",update),destination:Release.home.appendingPathComponent("releases/tag/" + update)).tint(tint)
            } else if let result { Text(L(result)).font(.callout).fixedSize(horizontal:false,vertical:true) }
            Text(L("Checks GitHub for stable releases on request. No automatic downloads or installation."))
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
        }.frame(maxWidth:.infinity,alignment:.leading)
    }

    private func openTerms(_ name: String) {
        if let url = Bundle.main.url(forResource:name,withExtension:"txt"), NSWorkspace.shared.open(url) {
            return
        }
        let path = name == "LICENSE" ? name : "CLA.md"
        NSWorkspace.shared.open(Release.home.appendingPathComponent("blob/v\(Release.version)/\(path)"))
    }
}
