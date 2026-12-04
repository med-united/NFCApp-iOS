<div align="center">

# NFCApp-iOS

**Read an electronic health card (eGK) with an iPhone and redeem e-prescriptions through CardLink.**

![Platform](https://img.shields.io/badge/platform-iOS%2017%2B-000000?logo=apple&logoColor=white)
![Language](https://img.shields.io/badge/language-Swift-F05138?logo=swift&logoColor=white)
![UI](https://img.shields.io/badge/UI-SwiftUI-0B5FFF)
![Transport](https://img.shields.io/badge/transport-WebSocket-0B5FFF)

<img src="Screenshots/3_StartView_connectionEstablished.png" width="160" alt="Connected to CardLink">
<img src="Screenshots/4_PhoneVerificationView.png" width="160" alt="Verify phone number">
<img src="Screenshots/6_InsertCanNumberView.png" width="160" alt="Enter the CAN">
<img src="Screenshots/8_CardScanView_withNFCScanner.png" width="160" alt="Scan the card via NFC">
<img src="Screenshots/10_PrescriptionRedeemView.png" width="160" alt="List of prescriptions">

</div>

## What this is

NFCApp-iOS is a native reference app for the CardLink procedure of the German telematics infrastructure (TI). The iPhone acts as a contactless card reader: a CardLink service sends card commands (APDUs) over a WebSocket, the app forwards them to the eGK via NFC and returns the answers. The pharmacy system behind CardLink can then fetch the patient's open e-prescriptions, and the app displays them for redemption.

The app is meant as a starting point for integrating CardLink into your own iOS app. It is not a finished product.

https://github.com/user-attachments/assets/5e3c76d2-feea-4f22-a86b-f3b0848e0dfe

The same flow is available for two other stacks:

| Repository | Stack |
|---|---|
| **NFCApp-iOS** (this one) | Swift, SwiftUI |
| [NFCApp-Android](https://github.com/med-united/NFCApp-Android) | Java, native Android |
| [NFCAppReactNative](https://github.com/med-united/NFCAppReactNative) | React Native (Expo), iOS and Android |

## Contents

- [How it works](#how-it-works)
- [Getting started](#getting-started)
- [Walkthrough](#walkthrough)
- [Project layout](#project-layout)
- [Testing without a CardLink backend](#testing-without-a-cardlink-backend)
- [Documentation](#documentation)
- [Third-party components](#third-party-components)

## How it works

```mermaid
sequenceDiagram
    actor User
    participant App as NFCApp-iOS
    participant CL as CardLink service
    participant eGK as Health card (NFC)

    User->>App: choose CardLink endpoint
    App->>CL: open WebSocket
    User->>App: phone number
    App->>CL: requestSMSCode
    CL->>App: requestSMSCodeResponse
    CL-->>User: SMS with verification code
    User->>App: SMS code
    App->>CL: confirmSMSCode
    CL->>App: confirmSMSCodeResponse
    User->>App: CAN (6 digits printed on the card)
    User->>eGK: hold card to the top of the iPhone
    App->>eGK: establish secure channel (PACE)
    App->>CL: registerEGK
    CL->>App: ready
    loop for every card command
        CL->>App: sendAPDU
        App->>eGK: APDU
        eGK-->>App: response
        App->>CL: sendAPDUResponse
    end
    CL->>App: eRezeptTokensFromAVS
    CL->>App: eRezeptBundlesFromAVS
    App-->>User: list of prescriptions
```

## Getting started

### Requirements

- Xcode with the iOS 17 SDK and [XcodeGen](https://github.com/yonaskolb/XcodeGen)
- An Apple Developer Program membership. The NFC capability is not available without it.
- A physical iPhone. The simulator cannot read cards.
- An eGK with NFC and its CAN
- A reachable CardLink endpoint, or the [mock server](#testing-without-a-cardlink-backend) in this repository

### Build and run

1. Clone the project.

2. Install XcodeGen.

    ```bash
    brew install xcodegen
    ```

3. Run XcodeGen.

    ```bash
    xcodegen generate
    ```
    > &#9432; The project uses a `project.yml` file with XcodeGen to define the project structure and configuration.

4. Open the generated file `NFCApp.xcodeproj`.

5. Go to **File** > **Packages** > **Update to Latest Package Versions**.

6. Add the _Near Field Communication Tag Reading_ capability to the project:
    
    a. Select the target.

    b. Select _Signing and Capabilities_.

    c. Choose an appropriate team and bundle identifier.

    d. Click on **+ Capability**, search for _Near Field Communication Tag Reading_ and double-click to add it. It will not appear if the user does not have an Apple Developer Program (ADP) or Apple Developer Enterprise Program (ADEP) membership.

    > &#9432; The NFC capability is only accessible to users with Apple Developer Program membership as can be seen [here](https://developer.apple.com/help/account/reference/supported-capabilities-ios#//apple_ref/doc/uid/TP40012582-CH38-SW1).

    Ilustrative screenshot of where the NFC capability can be found and the error obtained when this is not set up.

    ![xcode-screenshot-nfc-capability](Screenshots/XcodeScreenshotWithNFCCapability.png)

7. Click the &#9654; button.

### Configuration

The CardLink endpoints offered on the start screen are defined in [`Modules/WebSocket/BrokerOptions.swift`](Modules/WebSocket/BrokerOptions.swift). An endpoint has the form `wss://<host>:<port>/websocket/<card terminal id>`. The preset entries point to service·health test systems and local development machines; replace them with your own endpoint.

## Walkthrough

| Screenshot | Description |
|------------|-------------|
| <img src="Screenshots/1_StartView_PopupView.png" width="500px"> | <p> 1.</p><p> When the App is opened, a pop-up appears where the user selects the address of the WebSocket to connect to.</p><p> After the URL is clicked, the App will attempt to establish a WebSocket connection and the pop-up will display the connection status.</p> |
| <img src="Screenshots/2_StartView_noConnectionEstablished.png" width="500px"> | <p> 2.</p><p> If the connection to the WebSocket was not established and the user closes the pop-up, it will not be possible to proceed as the WebSocket is needed for the message exchange with the Cardlink backend.</p><p> The user can click "Wählen Sie Ihre Verbindung zu Cardlink" to try with the other WebSocket options available.</p> |
| <img src="Screenshots/3_StartView_connectionEstablished.png" width="500px"> | <p> 3.</p><p> After the WebSocket connection is successfully established, the pop-up closes.</p><p> The user has to click "Telefonnummer verifizieren" to start the SMS verification process. The button takes the user to the next screen.</p> |
| <img src="Screenshots/4_PhoneVerificationView.png" width="500px"> | <p> 4.</p><p> In this screen the user inserts their mobile phone number where the SMS verification code should be sent to.</p><p>A message of type ***requestSMSCode*** is sent to Cardlink through the Websocket. Cardlink answers with ***requestSMSCodeResponse*** type message.</p> |
| <img src="Screenshots/5_PhoneVerificationView_VerificationCodeInputView.png" width="500px"> | <p> 5.</p><p> A pop-up appears for the insertion of the verification code received by SMS.</p><p>A message of type ***confirmSMSCode*** is sent to Cardlink through the WebSocket. Cardlink answers with ***confirmSMSCodeResponse*** type message.</p><p>If the code inserted is correct, the App moves to the next screen.</p> |
| <img src="Screenshots/6_InsertCanNumberView.png" width="500px"> | <p> 6.</p> Here the user needs to insert the 6-digit number present on their card (CAN - Card Access Number).</p><p> This is needed for later establishing the Secure Session for exchanging commands with the card.</p> |
| <img src="Screenshots/7_CardScanView.png" width="500px"> | <p>7.</p><p>When the "Karte verbinden" button is clicked, the NFC scan starts.</p> |
| <img src="Screenshots/8_CardScanView_withNFCScanner.png" width="500px"> | <p>8.</p><p>A pop-up appears and the card should be placed near the phone at the top of it.</p><p>A message of type ***registerEGK*** is sent to Cardlink through the WebSocket. Cardlink answers with a message of type ***ready*** and a message of type ***sendAPDU***.</p><p>The App communicates with the card to answer this with a ***sendAPDUResponse*** type message to which Cardlink replies with another message of type ***sendAPDU*** and again, the App obtains from the card what is needed to answer this with another message of type ***sendAPDUResponse***.</p><p>When the communication with the card finishes, the App moves to the next screen.</p> |
| <img src="Screenshots/9_PrescriptionRetrieveView.png" width="500px"> | <p>9.</p><p>Cardlink sends through the WebSocket to the App the messages of type ***eRezeptTokensFromAVS*** and ***eRezeptBundlesFromAVS***.</p><p> These contain all the prescription information. They are parsed and prepared to be displayed on the next screen, as soon as the user clicks the "E-rezept anzeigen" button.</p> |
| <img src="Screenshots/10_PrescriptionRedeemView.png" width="500px"> | <p>10. </p><p>The prescriptions on the card are listed.</p><p> The prescription Id and the access code are displayed for each prescription.</p><p>Each prescription can be clicked to see more information.</p> |
| <img src="Screenshots/11_PrescriptionDetailView.png" width="500px"> | <p>11.</p><p>More information about a prescription: medication name and PZN.</p> |
| <img src="Screenshots/12_PrescriptionRedeemView_showingAlert.png" width="500px"> | <p>12.</p><p>By returning to the screen where the prescriptions are listed, the user can select the medications they wish to order. |

## Project layout

The Xcode project is generated from [`project.yml`](project.yml).

```
NFCApp/                    SwiftUI views, one per step of the flow
Modules/
├── WebSocket/             WebSocket client (Starscream) and endpoint list
├── Egk/                   NFC session, secure channel and APDU relay (OpenHealthCardKit)
├── DataParsing/           parsers for prescription tokens and FHIR bundles
└── DataModels/            shared models
NFCAppTests/               unit tests, WebSocket tests and UI tests
Resources/                 example prescription messages used by tests and previews
WebSocketScriptForTesting/ Python mock of the CardLink WebSocket
Documentation/             protocol reference and error codes
Screenshots/, Videos/      material used in this README
```

### Dependencies

| Package | Used for |
|---|---|
| [OpenHealthCardKit](https://github.com/gematik/ref-OpenHealthCardKit) (from 5.6.0) | eGK access over NFC, PACE secure channel |
| [GemCommonsKit](https://github.com/gematik/ref-GemCommonsKit) (from 1.0.0) | gematik common utilities |
| [Starscream](https://github.com/daltoniam/Starscream) (from 4.0.6) | WebSocket client |
| [DataKit](https://github.com/SwiftCommon/DataKit) (from 1.0.0) | binary data helpers |
| [FHIRModels](https://github.com/apple/FHIRModels) (from 0.5.0) | FHIR resources of the prescription bundles |

## Testing without a CardLink backend

[`WebSocketScriptForTesting/websocket.py`](WebSocketScriptForTesting/websocket.py) is a small Python WebSocket server that answers like CardLink, including example prescriptions. Setup instructions are in its [README](WebSocketScriptForTesting/README.md). Add its address to `BrokerOptions.swift` to select it in the app.

## Documentation

| Document | Content |
|---|---|
| [Documentation/protocol.md](Documentation/protocol.md) | Every message exchanged with CardLink: structure, example and decoded payload |
| [Documentation/error-cases.md](Documentation/error-cases.md) | CardLink error codes and message templates |

## Third-party components

OpenHealthCardKit and GemCommonsKit are published by gematik under the Apache License 2.0. The other packages are listed above with their sources.

## License

No license has been chosen for this repository yet. Until a license file is added, the code is published for reading and evaluation only.

---

<div align="center">
Built by <a href="https://www.service-health.de">service·health erx GmbH</a>
</div>
