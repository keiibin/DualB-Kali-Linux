#if AURORA_KALI_RELEASE
import AuroraAppleInstallerTrustCore
import SwiftUI

private let kaliBlue = Color(red: 0.15, green: 0.47, blue: 1)

struct KaliWelcome: View {
  @Binding var selection: AuroraInstallationSelection
  let proceed: () -> Void
  @State private var checking = false
  @State private var local = "Checks the Kali image built into this app."
  @State private var storage = "Reading the internal disk…"
  private let kali = DistributionDescriptor.kaliNativeXFCE

  private var configured: Bool {
    (try? LiveInstallerEnvironment.releaseConfiguration(for: selection)) != nil
  }

  /// Seuls les profils réellement livrés sont proposés, sauf s’il n’y en a aucun.
  private var choices: [DesktopDescriptor] {
    let delivered = kali.desktops.filter {
      let candidate = AuroraInstallationSelection(kali, desktop: $0.desktop)
      return (try? LiveInstallerEnvironment.releaseConfiguration(for: candidate)) != nil
    }
    return delivered.isEmpty ? kali.desktops : delivered
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack(spacing: 16) {
        HStack(spacing: 10) {
          BrandImage("DualB-Marque").frame(width: 84, height: 72)
          Text("+").font(.title2).foregroundStyle(.secondary)
          BrandImage("Dragon-Kali").frame(width: 72, height: 72)
        }.accessibilityElement(children: .ignore).accessibilityLabel("DualB and Kali Linux")
        VStack(alignment: .leading) {
          Text("DualB").font(.largeTitle.bold())
          Text("Native install  ·  Apple silicon  ·  Beta 3").foregroundStyle(.secondary)
        }
        Spacer()
        Text("Setup").font(.headline)
      }
      Divider()
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          Text("Choose your Kali Linux").font(.title.bold())
          HStack(alignment: .top, spacing: 14) {
            ForEach(choices) { item in
              KaliPreviewCard(
                title: item.desktop == .minimal ? "Kali Minimal" : "Kali " + item.title,
                detail: detail(item.desktop),
                image: "Apercu-" + AuroraInstallationSelection(kali, desktop: item.desktop).profileID,
                selected: selection.desktop == item.desktop
              ) { selection.desktop = item.desktop }
              .disabled(checking)
            }
          }
          if configured {
            if selection.desktop == .minimal {
              Label("Aurora 27 · ARM64 · Console, no graphical desktop", systemImage: "terminal")
            } else {
              Label("Aurora 27 · ARM64 · Graphical desktop", systemImage: "macwindow")
            }
            GroupBox {
              HStack {
                Text(local).fixedSize(horizontal: false, vertical: true)
                Spacer()
                if checking { ProgressView().controlSize(.small) }
                else { Button("Check files") { check() } }
              }.padding(8)
            } label: { Label("Installation image", systemImage: "checkmark.shield") }
          } else {
            Text("This edition isn’t included in this version of DualB.")
          }
          Label(storage, systemImage: "internaldrive").fixedSize(horizontal: false, vertical: true)
          GroupBox {
            VStack(alignment: .leading, spacing: 8) {
              Text(configured ? "DualB checks the catalog signature and your Mac, then shows what it will do. Nothing changes until you confirm." : "Missing edition: " + selection.profileID + ".")
              if !configured {
                Text("The signed catalog and its installation package are missing. This version can’t change the disk.")
              }
            }.frame(maxWidth: .infinity, alignment: .leading).padding(8)
          } label: {
            Label(configured ? "Checks required" : "Installation unavailable", systemImage: "lock.fill").foregroundStyle(.orange)
          }
        }.padding(4)
      }
      Divider()
      HStack {
        Button("Quit") { NSApp.terminate(nil) }
        Spacer()
        Button("Continue", action: proceed)
          .buttonStyle(.borderedProminent).disabled(!configured || checking)
      }.controlSize(.large)
    }.padding(32).frame(minWidth: 680, minHeight: 580)
      .background(KaliBackdrop().ignoresSafeArea())
      .tint(kaliBlue)
      .onChange(of: selection.desktop) {
        local = "Checks the Kali image built into this app."
      }
      .task {
        storage = await Task.detached { (try? DualBPreflight.storage()) ?? "Can’t read the partitions." }.value
      }
  }

  private func detail(_ desktop: AuroraDesktop) -> String {
    switch desktop.rawValue {
    case "minimal": "Console only, no graphical desktop. The lightest."
    case "xfce": "Classic, light desktop. Kali’s default."
    case "gnome": "Modern desktop with an overview and a dock."
    default: "Full graphical desktop."
    }
  }

  private func check() {
    checking = true
    let root = Bundle.main.bundleURL.deletingLastPathComponent()
    let resources = Bundle.main.resourceURL
    let profile = selection.profileID
    Task {
      local = await Task.detached {
        do {
          if let resources, let sealed = try DualBPreflight.sealedDelivery(resources, profile: profile) {
            return sealed
          }
          return try DualBPreflight.inspect(root)
        }
        catch { return error.localizedDescription }
      }.value
      if selection.profileID != profile { local = "Checks the Kali image built into this app." }
      checking = false
    }
  }
}

/// Un choix de Kali : son aperçu, son nom et une phrase pour décider.
private struct KaliPreviewCard: View {
  let title: String
  let detail: String
  let image: String
  let selected: Bool
  let choose: () -> Void

  var body: some View {
    Button(action: choose) {
      VStack(alignment: .leading, spacing: 8) {
        HStack {
          Text(title).font(.headline)
          Spacer(minLength: 4)
          Image(systemName: selected ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(selected ? kaliBlue : Color.secondary)
        }
        BrandImage(image)
          .aspectRatio(1.6, contentMode: .fit)
          .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
              .strokeBorder(Color.white.opacity(0.18)))
        Text(detail).font(.callout).foregroundStyle(.secondary)
          .multilineTextAlignment(.leading)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(12)
      .frame(maxWidth: .infinity, alignment: .topLeading)
      .background(
        RoundedRectangle(cornerRadius: 14, style: .continuous)
          .fill(Color.blue.opacity(selected ? 0.22 : 0.07)))
      .overlay(
        RoundedRectangle(cornerRadius: 14, style: .continuous)
          .strokeBorder(
            selected ? kaliBlue : Color.white.opacity(0.14), lineWidth: selected ? 2 : 1))
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(title + ". " + detail)
    .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    .accessibilityAction { choose() }
  }
}

/// Fond noir et bleu de DualB.
private struct KaliBackdrop: View {
  var body: some View {
    ZStack {
      Color(red: 0.01, green: 0.02, blue: 0.05)
      EllipticalGradient(
        colors: [Color(red: 0.04, green: 0.30, blue: 0.90).opacity(0.75), .clear],
        center: UnitPoint(x: 0.5, y: -0.1), startRadiusFraction: 0, endRadiusFraction: 0.9)
    }
    .accessibilityHidden(true)
  }
}
#endif
