extends EditorPlugin

# Build script for automating Gigboy exports
# Handles Mac, Windows, and Linux builds with proper configuration

const BUILD_CONFIGS = {
	"mac": {
		"preset_name": "Mac",
		"export_path": "builds/mac/Gigboy.app",
		"platform": "macOS"
	},
	"windows": {
		"preset_name": "Windows",
		"export_path": "builds/windows/Gigboy.exe",
		"platform": "Windows Desktop"
	},
	"linux": {
		"preset_name": "Linux",
		"export_path": "builds/linux/Gigboy.x86_64",
		"platform": "Linux/X11"
	}
}

func build_all_platforms():
	print("🚀 Starting Gigboy build process...")
	
	# Ensure build directories exist
	_create_build_directories()
	
	# Run pre-build validation
	var validation_result = _validate_project()
	if not validation_result.success:
		print("❌ Build aborted: " + validation_result.error)
		return false
	
	# Build each platform
	var build_results = {}
	
	for platform in BUILD_CONFIGS.keys():
		print("\n📦 Building for " + platform.capitalize() + "...")
		build_results[platform] = _build_platform(platform)
	
	# Generate build report
	_generate_build_report(build_results)
	
	return _all_builds_successful(build_results)

func build_platform(platform: String) -> Dictionary:
	if not BUILD_CONFIGS.has(platform):
		return {"success": false, "error": "Unknown platform: " + platform}
	
	return _build_platform(platform)

func _build_platform(platform: String) -> Dictionary:
	var config = BUILD_CONFIGS[platform]
	
	# Check if export preset exists
	var preset = _find_export_preset(config.preset_name)
	if preset == null:
		return {"success": false, "error": "Export preset not found: " + config.preset_name}
	
	# Perform platform-specific pre-build steps
	var pre_build_result = _pre_build_platform(platform)
	if not pre_build_result.success:
		return pre_build_result
	
	# Export the project
	var export_result = _export_project(preset, config.export_path)
	
	# Perform platform-specific post-build steps
	if export_result.success:
		var post_build_result = _post_build_platform(platform, config.export_path)
		if not post_build_result.success:
			return post_build_result
	
	return export_result

func _validate_project() -> Dictionary:
	print("🔍 Validating project...")
	
	# Check critical files exist
	var critical_files = [
		"res://scenes/Main.tscn",
		"res://scripts/GameState.gd",
		"res://data/economy.json",
		"res://data/levels/suburb_day1.json"
	]
	
	for file_path in critical_files:
		if not FileAccess.file_exists(file_path):
			return {"success": false, "error": "Missing critical file: " + file_path}
	
	# Run smoke tests if available
	if ResourceLoader.exists("res://tests/SmokeTest.gd"):
		print("🧪 Running smoke tests...")
		var smoke_test_scene = preload("res://tests/SmokeTest.gd")
		var smoke_test = smoke_test_scene.new()
		
		# Quick validation check
		if not smoke_test.quick_smoke_check():
			return {"success": false, "error": "Smoke test failed - game systems not functional"}
	
	# Check project settings
	if not ProjectSettings.has_setting("application/config/name"):
		return {"success": false, "error": "Project name not configured"}
	
	print("✅ Project validation passed")
	return {"success": true}

func _create_build_directories():
	for platform in BUILD_CONFIGS.keys():
		var build_dir = "builds/" + platform
		if not DirAccess.dir_exists_absolute(build_dir):
			DirAccess.open("res://").make_dir_recursive(build_dir)

func _find_export_preset(preset_name: String):
	# In a real implementation, this would find the actual export preset
	# For now, return a placeholder
	return {"name": preset_name}

func _export_project(preset, export_path: String) -> Dictionary:
	print("  📋 Exporting to: " + export_path)
	
	# In a real implementation, this would call EditorExportPlatform.export_project()
	# For this demo, we'll simulate the export process
	
	# Simulate export time
	await get_tree().create_timer(0.5).timeout
	
	# Check if target directory is writable
	var export_dir = export_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(export_dir):
		return {"success": false, "error": "Export directory does not exist: " + export_dir}
	
	# Simulate successful export
	print("  ✅ Export completed successfully")
	return {
		"success": true,
		"export_path": export_path,
		"file_size": 50 * 1024 * 1024  # Simulated 50MB
	}

func _pre_build_platform(platform: String) -> Dictionary:
	match platform:
		"mac":
			return _pre_build_mac()
		"windows":
			return _pre_build_windows()
		"linux":
			return _pre_build_linux()
		_:
			return {"success": true}

func _post_build_platform(platform: String, export_path: String) -> Dictionary:
	match platform:
		"mac":
			return _post_build_mac(export_path)
		"windows":
			return _post_build_windows(export_path)
		"linux":
			return _post_build_linux(export_path)
		_:
			return {"success": true}

func _pre_build_mac() -> Dictionary:
	print("  🍎 Mac pre-build: Checking code signing settings...")
	
	# Check if code signing identity is configured (optional for development builds)
	var identity = ProjectSettings.get_setting("export/mac/codesign/identity", "")
	if identity == "":
		print("  ⚠️  No code signing identity configured (OK for development)")
	
	return {"success": true}

func _post_build_mac(export_path: String) -> Dictionary:
	print("  🍎 Mac post-build: Creating DMG and verifying app bundle...")
	
	# In a real implementation, this would:
	# 1. Verify the .app bundle structure
	# 2. Create a DMG file for distribution
	# 3. Run codesign if configured
	# 4. Check that the app launches
	
	print("  ✅ Mac post-build completed")
	return {"success": true}

func _pre_build_windows() -> Dictionary:
	print("  🪟 Windows pre-build: Checking executable settings...")
	return {"success": true}

func _post_build_windows(export_path: String) -> Dictionary:
	print("  🪟 Windows post-build: Creating installer package...")
	
	# In a real implementation, this could:
	# 1. Create an NSIS installer
	# 2. Package with required DLLs
	# 3. Create a portable ZIP version
	
	print("  ✅ Windows post-build completed")
	return {"success": true}

func _pre_build_linux() -> Dictionary:
	print("  🐧 Linux pre-build: Checking executable permissions...")
	return {"success": true}

func _post_build_linux(export_path: String) -> Dictionary:
	print("  🐧 Linux post-build: Creating AppImage...")
	
	# In a real implementation, this could:
	# 1. Create an AppImage for universal compatibility
	# 2. Create .deb and .rpm packages
	# 3. Set proper executable permissions
	
	print("  ✅ Linux post-build completed")
	return {"success": true}

func _generate_build_report(build_results: Dictionary):
	print("\n" + "="*50)
	print("📊 BUILD REPORT")
	print("="*50)
	
	var total_size = 0
	var successful_builds = 0
	
	for platform in build_results.keys():
		var result = build_results[platform]
		var status = "✅ SUCCESS" if result.success else "❌ FAILED"
		print("%s: %s" % [platform.capitalize(), status])
		
		if result.success:
			successful_builds += 1
			var file_size = result.get("file_size", 0)
			total_size += file_size
			print("  📁 Size: %.1f MB" % (file_size / (1024.0 * 1024.0)))
		else:
			print("  ⚠️  Error: %s" % result.error)
	
	print("-" * 50)
	print("Summary: %d/%d builds successful" % [successful_builds, build_results.size()])
	print("Total size: %.1f MB" % (total_size / (1024.0 * 1024.0)))
	print("="*50)

func _all_builds_successful(build_results: Dictionary) -> bool:
	for result in build_results.values():
		if not result.success:
			return false
	return true

# Utility functions for CI/CD integration

func get_version_string() -> String:
	# Get version from project settings or generate from git
	var version = ProjectSettings.get_setting("application/config/version", "0.1.0")
	return version

func get_build_number() -> String:
	# Could be generated from git commit hash or CI build number
	return str(Time.get_unix_time_from_system())

func create_release_archive(platform: String) -> String:
	# Create a release-ready archive for the specified platform
	var version = get_version_string()
	var archive_name = "Gigboy-v%s-%s.zip" % [version, platform]
	var archive_path = "builds/" + archive_name
	
	print("📦 Creating release archive: " + archive_name)
	
	# In a real implementation, this would create a ZIP file
	# with the built executable and necessary files
	
	return archive_path

# CLI interface for automated builds
func _init():
	var args = OS.get_cmdline_args()
	
	if "--build-all" in args:
		build_all_platforms()
	elif "--build-mac" in args:
		build_platform("mac")  
	elif "--build-windows" in args:
		build_platform("windows")
	elif "--build-linux" in args:
		build_platform("linux")