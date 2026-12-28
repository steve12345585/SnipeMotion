//! Keep source Flatpaks on the same interface catalogs as the release binaries.
#[test]
fn flatpak_uses_release_catalogs() {
    let pin = include_str!("../craft-i18n.rev").trim();
    assert_eq!(pin.len(), 40);
    assert!(pin.bytes().all(|b| b.is_ascii_hexdigit()));
    let manifest = include_str!("../packaging/linux/flatpak/com.snipebrowser.snipemotion.yml");
    let commit = format!("commit: {pin}");
    assert!(manifest.lines().any(|line| line.trim() == commit));
    assert!(manifest.contains("CRAFT_I18N_DIR: /run/build/snipemotion/craft-i18n"));
    assert!(manifest.contains("CRAFT_I18N_REQUIRED: '1'"));
}
