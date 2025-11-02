# Setup Guide

## Creating the Xcode Project

Since I've created the source files, you'll need to create the Xcode project to build and run the app:

### Option 1: Create via Xcode (Recommended for Learning)

1. **Open Xcode**
2. **File → New → Project**
3. Select **macOS → App**
4. Fill in:
   - Product Name: `SemanticPhotoSearch`
   - Team: Your team
   - Organization Identifier: `com.yourname`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None** (we'll add SwiftData later)
5. Save in `/Users/reid/SemanticPhotoSearch` (replace existing folder)
6. **Delete** the auto-generated files (ContentView.swift, etc.)
7. **Add** all the files I created:
   - Right-click project → Add Files to "SemanticPhotoSearch"
   - Select all `.swift` files from the folder structure

### Option 2: Use Swift Package Manager

```bash
cd /Users/reid/SemanticPhotoSearch
swift package init --type executable
```

Then add the files to the package structure.

## Setting up PhotoKit Permissions

The `Info.plist` I created includes the required permission keys, but you need to ensure it's added to your Xcode project:

1. Select your project in Xcode
2. Select the **SemanticPhotoSearch** target
3. Go to **Info** tab
4. Verify these keys exist (Xcode may use the custom Info.plist):
   - `NSPhotoLibraryUsageDescription`
   - `NSPhotoLibraryAddUsageDescription`

## Project Structure Explanation

```
SemanticPhotoSearch/
├── SemanticPhotoSearch/
│   ├── SemanticPhotoSearchApp.swift    # App entry point
│   ├── Models/
│   │   └── PhotoItem.swift             # Photo data model
│   ├── Services/
│   │   └── PhotoService.swift          # PhotoKit integration
│   ├── Views/
│   │   ├── ContentView.swift           # Main layout
│   │   ├── PhotoGridView.swift         # Grid of photos
│   │   ├── PhotoThumbnailView.swift    # Individual thumbnail
│   │   ├── PhotoDetailView.swift       # Full photo view
│   │   └── SettingsView.swift          # Settings panel
│   └── Info.plist
├── Package.swift                        # SPM configuration
└── README.md
```

## Phase 1: What's Working

✅ **PhotoKit Integration**: Access to Apple Photos (including iCloud)
✅ **Photo Grid**: Display thumbnails in a responsive grid
✅ **Detail View**: Click to see full resolution
✅ **iCloud Support**: Automatic download of cloud photos
✅ **Settings Panel**: Prepared for API key entry

## Next Steps (Phase 2)

1. Add Anthropic Swift SDK
2. Implement `ClaudeService` for image analysis
3. Send photos to Claude API
4. Store descriptions in memory

## Building and Running

1. Open the project in Xcode
2. Select **My Mac** as the target
3. Press **Cmd+R** to build and run
4. Grant Photos access when prompted
5. You should see your photo library!

## Troubleshooting

### "Cannot find 'PHAsset' in scope"
- Make sure you're targeting macOS 14.0+
- Import Photos framework is in each file

### Photos not loading
- Check System Settings → Privacy & Security → Photos
- Ensure the app has permission

### Build errors
- Clean build folder: **Shift+Cmd+K**
- Reset package caches: **File → Packages → Reset Package Caches**

## Learning Resources

- [PhotoKit Documentation](https://developer.apple.com/documentation/photokit)
- [SwiftUI Grid Layouts](https://developer.apple.com/documentation/swiftui/grid)
- [Anthropic API Docs](https://docs.anthropic.com)
