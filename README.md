# NFCApp-iOS

## Table of Contents
- [Introduction](#introduction)
- [Steps to run the app using Xcode](#steps-to-run-the-app-using-xcode)
- [Dependencies](#dependencies)
- [Execution flow](#execution-flow)
- [Messages exchanged](#messages-exchanged)

## Introduction

This repository implements an iOS application that uses the NFC capabilities of the phone to establish communication between electronic health cards (eGK) and [CardLink](https://github.com/med-united/virtual-nfc-card-terminal) allowing users to see the prescriptions on their cards and order their medication.

https://github.com/med-united/NFCApp-iOS/assets/17951119/e434b9a8-113f-42ef-bd7a-cc8fb88e5cf1

## Steps to run the app using Xcode

1. Clone the project.

2. Install XcodeGen.

    ```bash
    brew install xcodegen
    ```

3. Run XcodeGen.

    ```bash
    xcodegen generate
    ```
    > [!NOTE]
    > The project uses a `project.yml` file with XcodeGen to define the project structure and configuration.

4. Open the generated file `NFCApp.xcodeproj`.

5. Go to **File** > **Packages** > **Update to Latest Package Versions**.

6. Add the _Near Field Communication Tag Reading_ capability to the project:
    
    a. Select the target.

    b. Select _Signing and Capabilities_.

    c. Choose an appropriate team and bundle identifier.

    d. Click on **+ Capability**, search for _Near Field Communication Tag Reading_ and double-click to add it. It will not appear if the user does not have an Apple Developer Program (ADP) or Apple Developer Enterprise Program (ADEP) membership.

    > [!NOTE]
    > The NFC capability is only accessible to users with Apple Developer Program membership as can be seen [here](https://developer.apple.com/help/account/reference/supported-capabilities-ios#//apple_ref/doc/uid/TP40012582-CH38-SW1).

    Ilustrative screenshot of where the NFC capability can be found and the error obtained when this is not set up.

    ![xcode-screenshot-nfc-capability](Screenshots/XcodeScreenshotWithNFCCapability.png)

7. Click the &#9654; button.

## Dependencies

The project relies on the following packages and frameworks:

+ Starscream (from: 4.0.6)

+ OpenHealthCardKit (from: 5.6.0)

+ GemCommonsKit (from 1.0.0)

+ DataKit (from: 1.0.0)

Additional targets within the project include:

+ Broker

+ DataModels

+ DataParsing

+ Egk

## Execution flow

| Screenshot | Description |
|------------|-------------|
| <img src="Screenshots/1_ContentView_PopupView.png" width="500px"> | <p> 1.</p><p> When the App is opened, a pop-up appears where the user selects the address of the WebSocket to connect to.</p><p> After the URL is clicked, the App will attempt to establish a WebSocket connection and the pop-up closes.</p> |
| <img src="Screenshots/2_ContentView.png" width="500px"> | <p> 2.</p><p> The user has to click "Telefonnummer verifizieren" to start the SMS verification process. The button takes the user to the next screen.</p> |
| <img src="Screenshots/3_PhoneVerificationView.png" width="500px"> | <p> 3.</p><p> In this screen the user inserts their mobile phone number where the SMS verification code should be sent to.</p><p>A message of type ***requestSMSCode*** is sent to Cardlink through the Websocket. Cardlink answers with ***requestSMSCodeResponse*** type message.</p> |
| <img src="Screenshots/4_PhoneVerificationView_VerificationCodeInputView.png" width="500px"> | <p> 4.</p><p> A pop-up appears for the insertion of the verification code received by SMS.</p><p>A message of type ***confirmSMSCode*** is sent to Cardlink through the WebSocket. Cardlink answers with ***confirmSMSCodeResponse*** type message.</p><p>If the code inserted is correct, the App moves to the next screen.</p> |
| <img src="Screenshots/5_InsertCanNumberView.png" width="500px"> | <p> 5.</p> Here the user needs to insert the 6-digit number present on their card (CAN - Card Access Number).</p><p> This is needed for later establishing the Secure Session for exchanging commands with the card.</p> |
| <img src="Screenshots/6_CardScanView.png" width="500px"> | <p>6.</p><p>When the "Karte verbinden" button is clicked, the NFC scan starts.</p><p>A message of type ***registerEGK*** is sent to Cardlink through the WebSocket. Cardlink answers with a message of type ***ready*** and a message of type ***sendAPDU***.</p><p>The App communicates with the card to answer this with a ***sendAPDUResponse*** type message to which Cardlink replies with another message of type ***sendAPDU*** and again, the App obtains from the card what is needed to answer this with another message of type ***sendAPDUResponse***.</p><p>When the communication with the card finishes, the App moves to the next screen.</p> |
| <img src="Screenshots/7_PrescriptionRetrieveView.png" width="500px"> | <p>7.</p><p>Cardlink sends through the WebSocket to the App the messages of type ***eRezeptTokensFromAVS*** and ***eRezeptBundlesFromAVS***.</p><p> These contain all the prescription information. They are parsed and prepared to be displayed on the next screen, as soon as the user clicks the "E-rezept anzeigen" button.</p> |
| <img src="Screenshots/8_PrescriptionRedeemView.png" width="500px"> | <p>8. </p><p>The prescriptions on the card are listed.</p><p> The prescription Id and the access code are displayed for each prescription.</p><p>Each prescription can be clicked to see more information.</p> |
| <img src="Screenshots/9_PrescriptionDetailView.png" width="500px"> | <p>9.</p><p>More information about a prescription: medication name and PZN.</p> |
| <img src="Screenshots/10_PrescriptionRedeemView_ShowingAlert.png" width="500px"> | <p>10.</p><p>By returning to the screen where the prescriptions are listed, the user can select the medications they wish to order. |

## Messages exchanged

### requestSMSCode

### requestSMSCodeResponse

### confirmSMSCode

### confirmSMSCodeResponse

### registerEGK

### sendAPDU

### sendAPDUResponse

### sendAPDU

### sendAPDUResponse

### eRezeptTokensFromAVS

### eRezeptBundlesFromAVS
