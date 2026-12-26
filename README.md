# AliAsan Futsal Unity

A 3D futsal game for Android, built with Unity and C#.

## Project

- **Engine:** Unity 6.7 LTS (6000.6.12f1)
- **Target:** Android
- **Language:** C#
- **Package ID:** `com.aliasantech.futsalunity`

## Getting started

1. Install Unity Hub.
2. Install Unity Editor **6000.6.12f1** with **Android Build Support**, including Android SDK & NDK Tools and OpenJDK.
3. Clone this repository and open its root folder in Unity Hub.
4. Open **Tools → AliAsan → Generate Futsal Scene** if the initial scene has not been generated.
5. Open `Assets/Scenes/Main.unity` and press Play.

The initial scene generator creates a simple futsal court, markings, goals, a ball, lighting, and a camera. Gameplay, players, touch controls, and match rules will be added in later steps.

## Android build

Automated Android APK builds will be enabled after Unity Personal license activation is configured securely in the repository's GitHub Actions secrets. Never commit license files, passwords, or private credentials.

## Repository layout

- `Assets/Scripts/` — gameplay scripts
- `Assets/Editor/` — Unity editor setup tools
- `Assets/Scenes/` — generated game scenes
- `ProjectSettings/` — Unity project settings
- `Packages/` — Unity package manifest
