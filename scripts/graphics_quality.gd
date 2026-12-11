extends RefCounted
class_name GraphicsQuality

const LOW := "LOW"
const MEDIUM := "MEDIUM"
const HIGH := "HIGH"
const ULTRA := "ULTRA"
const AUTO := "AUTO"

static func apply(viewport: Viewport, sun: DirectionalLight3D, requested_profile: String = AUTO) -> String:
	var profile := requested_profile.strip_edges().to_upper()
	if profile == AUTO:
		profile = MEDIUM if OS.has_feature("mobile") else HIGH

	match profile:
		LOW:
			viewport.msaa_3d = Viewport.MSAA_DISABLED
			sun.shadow_enabled = false
			sun.directional_shadow_max_distance = 45.0
		MEDIUM:
			viewport.msaa_3d = Viewport.MSAA_2X
			sun.shadow_enabled = true
			sun.directional_shadow_max_distance = 70.0
		HIGH:
			viewport.msaa_3d = Viewport.MSAA_4X
			sun.shadow_enabled = true
			sun.directional_shadow_max_distance = 100.0
		ULTRA:
			viewport.msaa_3d = Viewport.MSAA_4X
			sun.shadow_enabled = true
			sun.directional_shadow_max_distance = 130.0
		_:
			profile = MEDIUM
			viewport.msaa_3d = Viewport.MSAA_2X
			sun.shadow_enabled = true
			sun.directional_shadow_max_distance = 70.0

	return profile
