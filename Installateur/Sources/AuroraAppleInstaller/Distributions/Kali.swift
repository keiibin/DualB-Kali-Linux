#if AURORA_KALI_RELEASE || (DEBUG && AURORA_KALI_NATIVE_TEST && AURORA_LOCAL_PAYLOAD_TEST_BUILD)
  extension DistributionDescriptor {
    #if AURORA_KALI_RELEASE
      private static let kaliAvailability = Availability.everyone
    #else
      private static let kaliAvailability = Availability.developerOnly
    #endif
    public static let kaliNativeXFCE = DistributionDescriptor(
      distribution: AuroraDistribution(id: "kali"),
      title: "Aurora, based on Kali Linux",
      shortTitle: "Kali Linux",
      desktops: [
        .minimal,
        DesktopDescriptor(
          AuroraDesktop(id: "xfce"),
          title: "XFCE",
          blurb: "Lightweight desktop",
          illustration: .panel),
        .gnome,
        .kde,
      ],
      noticeMarkdown:
        "Experimental local build. Not provided or endorsed by the Kali Linux project. Physical compatibility is not yet validated.",
      payloadLayouts: [.init("kali-btrfs-v1", filesystem: "btrfs")],
      availability: kaliAvailability,
      summary: "Minimal, XFCE, GNOME and KDE Plasma",
      logo: "kali")
  }
#endif
