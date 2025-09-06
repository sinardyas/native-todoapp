# macOS Todo App

A simple to-do list application for macOS built with Swift and AppKit, compiled without using Xcode IDE.

## Features

- Add new tasks
- Mark tasks as completed with checkbox
- Delete tasks
- Clean, native macOS interface
- Keyboard support (Enter to add tasks)

## Prerequisites

- macOS with Xcode Command Line Tools installed
- Swift compiler (comes with Command Line Tools)

To install Command Line Tools:
```bash
xcode-select --install
```

## Project Structure

```
TodoApp/
├── main.swift      # Main application code
├── Package.swift   # Swift Package Manager configuration
├── build.sh        # Build script
├── README.md       # This file
└── build/          # Build output directory (created during build)
```

## Building and Running

### Method 1: Using the build script
```bash
# Make the build script executable
chmod +x build.sh

# Build the app
./build.sh

# Run the app
./build/TodoApp
```

### Method 2: Manual compilation
```bash
# Create build directory
mkdir -p build

# Compile with Swift
swiftc -o build/TodoApp main.swift -framework Cocoa

# Run the application
./build/TodoApp
```

### Method 3: Using Swift Package Manager
```bash
# Build with SPM
swift build

# Run with SPM
swift run TodoApp
```

## Usage

1. **Add Task**: Type in the text field at the top and press Enter or click "Add Task"
2. **Complete Task**: Click the checkbox next to any task to mark it as completed
3. **Delete Task**: Click the "Delete" button next to any task to remove it
4. **Completed tasks** are shown with strikethrough text and grayed out

## Code Structure

- `AppDelegate`: Manages the application lifecycle and main window
- `TodoViewController`: Main view controller handling the UI and todo logic
- `TodoItem`: Data model for individual todo items
- `TodoCellView`: Custom table cell for displaying todo items
- `TodoCellDelegate`: Protocol for handling cell interactions

## Architecture Notes

- Uses **AppKit** (the correct framework for macOS, not UIKit)
- Implements **MVC pattern** with clear separation of concerns
- Uses **Auto Layout** for responsive UI
- **Programmatic UI** - no storyboards or XIB files
- **Memory management** handled by ARC (Automatic Reference Counting)

## Customization

You can easily modify:
- Window size by changing the `contentRect` in `AppDelegate.setupWindow()`
- UI colors and styling in the `TodoCellView.configure()` method
- Add persistence by implementing Core Data or file-based storage
- Add more features like task categories, due dates, etc.

## Building for Distribution

To create an app bundle for distribution:

```bash
# Create app bundle structure
mkdir -p TodoApp.app/Contents/MacOS
mkdir -p TodoApp.app/Contents/Resources

# Copy executable
cp build/TodoApp TodoApp.app/Contents/MacOS/

# Create Info.plist (optional, for app metadata)
```

## Troubleshooting

- **Command not found**: Make sure Xcode Command Line Tools are installed
- **Permission denied**: Make sure build.sh is executable (`chmod +x build.sh`)
- **Framework not found**: Ensure you're running on macOS with Cocoa framework available