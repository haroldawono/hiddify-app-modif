# Zéphyr VPN connection lifecycle

Zéphyr’s Android home screen uses `RealConnectionController` to drive the app’s existing Hiddify VPN engine. The controller starts and stops the active profile through `ConnectionRepository`; it does not simulate a successful connection. The core status stream is the source of truth for the state shown in the interface.

## Connect and disconnect

1. The home action calls the connection controller. A new attempt enters `connecting` and obtains the active profile.
2. With no active profile, the attempt returns to `disconnected`. Otherwise, `ConnectionRepository.connect` performs the existing setup and starts the core with the profile and memory-limit preference.
3. The repository result is used to report failures. A successful method return does not mark the UI connected. `CoreStatus` events update the visible state.
4. Disconnect enters `disconnecting`, invalidates a pending connect attempt, and calls `ConnectionRepository.disconnect`. A late result from the cancelled connect cannot replace the disconnect state.

## Core status mapping

| Core status | Zéphyr state |
|---|---|
| `CoreStarting` | `connecting` |
| `CoreStarted` | `connected` |
| `CoreWaiting` | `waiting` |
| `CoreNoAvailableProxies` | `noAvailableProxies` |
| `CoreHotReloading` | `hotReloading` |
| `CoreStopping` | `disconnecting` |
| `CoreStopped` | `disconnected` or `error`, depending on the alert and whether the stop was user initiated |

The home button distinguishes the connecting, connected, disconnecting, disconnected, and error presentations. Waiting, no available proxies, and hot reload remain separate model states while the tunnel is active. Failures retain a typed `ConnectionFailure` and show a French fallback if translations are not ready.

## Code locations

| File | Responsibility |
|---|---|
| `lib/zephyr/data/real_connection_controller.dart` | Connect/disconnect serialization, core status subscription, cancellation, duration and failure presentation |
| `lib/zephyr/data/connection_controller_providers.dart` | Selection of the live or mock controller |
| `lib/zephyr/domain/activation_models.dart` | Zéphyr connection status model |
| `lib/zephyr/features/home/home_page.dart` | Home page actions and live state |
| `lib/zephyr/features/home/widgets/z_connection_button.dart` | State-specific connection control |
| `test/zephyr/data/real_connection_controller_test.dart` | Real-controller lifecycle and failure tests |
| `test/zephyr/data/mock_connection_controller_test.dart` | Mock-controller behavior tests |

## Verification and scope

The targeted mock and real-controller suites pass 18 tests. `flutter build apk --debug` produced the Android debug package for this lot. The package signature verifies with Android APK Signature Scheme v2.

No Android device or emulator runtime test was performed. The package is debug-signed, not a production release. This page covers the Android VPN lifecycle only; X-Net account/API integration, reseller workflows, NPVS generation, and iOS delivery are separate lots.
