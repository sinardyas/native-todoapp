#!/bin/bash

# Build script for macOS Todo App

echo "Building macOS Todo App..."

# Compile the Swift code
swiftc \
    -o ToDoApp \
    -framework AppKit \
    -Xlinker -rpath -Xlinker /System/Library/Frameworks \
    ./main.swift

cp ToDoApp ToDoApp.app/Contents/MacOS/
