# AliAsan Street Walker

A small 3D third-person walking prototype for Android, built with Unity and C#.

## First prototype

- A simple city street with sidewalks, buildings, streetlights, and trees.
- One placeholder human character.
- Third-person follow camera.
- On-screen joystick for touch movement, with keyboard controls for testing in the Editor.

## Project

- **Engine:** Unity 6.7 LTS (6000.6.12f1)
- **Target:** Android
- **Language:** C#
- **Package ID:** `com.aliasantech.streetwalker`
- **Orientation:** Landscape

## Getting started

1. Install Unity Hub.
2. Install Unity Editor **6000.6.12f1** with **Android Build Support**, including Android SDK & NDK Tools and OpenJDK.
3. Clone this repository and open its root folder in Unity Hub.
4. In Unity, select **Tools → AliAsan → Generate Street Scene**.
5. Open `Assets/Scenes/Main.unity` and press Play.
6. Use WASD/arrow keys in the Editor, or the on-screen joystick on a touch device.

The character is currently a simple capsule placeholder, not a finished human model. We will replace it with an animated character after the basic movement and camera are working.

## Android build

Automated Android APK builds will be added after the project is tested in Unity and Unity license activation is configured securely in GitHub Actions. Never commit license files, passwords, or private credentials.

## Repository layout

- `Assets/Scripts/` — character movement and camera scripts
- `Assets/Editor/` — scene generator
- `Assets/Scenes/` — generated scene
- `ProjectSettings/` — Unity project settings
- `Packages/` — Unity package manifest
