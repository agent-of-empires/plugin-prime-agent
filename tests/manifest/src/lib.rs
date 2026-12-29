#[cfg(test)]
mod tests {
    use aoe_plugin_api::PluginManifest;

    const MANIFEST: &str = include_str!("../../../aoe-plugin.toml");

    #[test]
    fn shipped_manifest_is_installable() {
        PluginManifest::from_toml_str(MANIFEST)
            .expect("AoE v1.31.0 must accept the shipped manifest");
    }

    #[test]
    fn manifest_without_api_version_is_rejected() {
        let manifest = MANIFEST.replacen("\napi_version = ", "\n# api_version = ", 1);
        let error = PluginManifest::from_toml_str(&manifest).expect_err("api_version is required");
        assert!(error.to_string().contains("api_version"), "{error}");
    }
}
