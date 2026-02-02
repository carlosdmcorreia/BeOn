# Developer Instructions for BeOn

Welcome to the BeOn project! This document outlines the rules and best practices for contributing to this SwiftUI application. Please read and follow these guidelines to ensure code quality, maintainability, and a great user experience.

## 1. Project Setup
- **Xcode Version:** Use the latest stable version of Xcode (see README for minimum version).
- **Swift Version:** Use the Swift version specified in the project settings.
- **Dependencies:** Use Swift Package Manager (SPM) for dependencies. Avoid CocoaPods or Carthage unless necessary.
- **Build:** The project should build and run without errors or warnings.

## 2. Coding Standards
- **Language:** Swift only. Follow the [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/).
- **Style:** Use [Swift.org's style guide](https://swift.org/documentation/api-design-guidelines/) and [Ray Wenderlich Swift Style Guide](https://github.com/raywenderlich/swift-style-guide) as references.
- **Naming:** Use descriptive, camelCase names for variables, functions, and types. Classes and structs should use UpperCamelCase.
- **File Structure:** Organize code by feature. Each SwiftUI View, Model, or Utility should be in its own file.
- **Comments:** Write clear, concise comments where necessary. Use Swift's documentation comments (///) for public APIs.

## 2a. Architecture Protocol
- **Pattern:** Use the MVVM (Model-View-ViewModel) architecture for all features.
- **Rationale:** MVVM is recommended for SwiftUI projects as it separates UI (View), business logic/state (ViewModel), and data (Model), improving testability and maintainability.
- **Guidelines:**
  - **Model:** Contains app data and business logic. Should be value types (structs) when possible.
  - **ViewModel:** Manages state and business logic for a View. Use `@ObservableObject` and `@Published` for state updates. ViewModels should not import SwiftUI.
  - **View:** SwiftUI views should be as declarative and stateless as possible, relying on ViewModels for logic and state.
  - **Communication:** Views observe ViewModels. ViewModels interact with Models and services.
  - **File Naming:** Use `FeatureView.swift`, `FeatureViewModel.swift`, and `FeatureModel.swift` for clarity.

### Services
- **Role:** Handle business logic not directly related to UI, such as networking, data persistence, or analytics.
- **Usage:** Services should be independent of Views and ViewModels. Inject services into ViewModels as needed (e.g., via initializer injection).
- **Best Practice:** Keep services protocol-oriented for easier testing and mocking.

### Coordinators
- **Role:** Manage navigation and app flow, especially for complex or multi-step flows.
- **Usage:** In SwiftUI, navigation is often declarative, but for advanced flows, use a Coordinator to encapsulate navigation logic outside of Views and ViewModels.
- **Best Practice:** Coordinators should not contain business logic or UI code, only navigation and flow control.

- **Resources:**
  - [Apple: Data Flow in SwiftUI](https://developer.apple.com/documentation/swiftui/data-flow)
  - [Apple: MVVM with SwiftUI](https://developer.apple.com/videos/play/wwdc2020/10040/)
  - [SwiftUI MVVM Best Practices](https://www.hackingwithswift.com/articles/216/complete-guide-to-mvvm-in-swiftui)
  - [Coordinators in SwiftUI](https://www.hackingwithswift.com/articles/251/coordinators-in-swiftui)

## 3. UI/UX Guidelines
- **Follow Apple's [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/).**
- Use SwiftUI for all UI components.
- Support both Light and Dark Mode.
- Ensure accessibility (VoiceOver, Dynamic Type, etc.).

## 4. Commit and Pull Request Process
- **Commits:** Write clear, descriptive commit messages. Use present tense (e.g., "Add Focus Timer view"). [Guide line](https://www.conventionalcommits.org/en/v1.0.0-beta.4/)
- **Pull Requests:** Open a PR for every change. Link related issues. Describe what was changed and why.
- **Reviews:** All PRs must be reviewed by at least one other developer before merging.

## 5. Testing
- **Unit Tests:** Write unit tests for all business logic. Place tests in the `BeOnTests` folder.
- **UI Tests:** Add UI tests for major user flows in the `BeOnUITests` folder.
- **CI:** Ensure all tests pass before merging.

## 6. Branching and Versioning
- **Main Branch:** `main` is always deployable.
- **Feature Branches:** Use `feature/your-feature-name` for new features.
- **Bugfix Branches:** Use `bugfix/your-bug-description` for fixes.
- **Releases:** Tag releases using semantic versioning (e.g., v1.0.0).

## 7. Code Review Checklist
- [ ] Code builds and runs without errors/warnings
- [ ] Follows Swift and project style guidelines
- [ ] UI matches design and is accessible
- [ ] Tests are added/updated
- [ ] No commented-out or dead code

## 8. Useful Resources
- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [Swift Language Guide](https://docs.swift.org/swift-book/LanguageGuide/TheBasics.html)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)

---
