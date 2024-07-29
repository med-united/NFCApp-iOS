# NFCApp-iOS

## Table of Contents
- [Introduction](#introduction)
- [Steps to run the app using Xcode](#steps-to-run-the-app-using-xcode)
- [Dependencies](#dependencies)
- [Execution flow](#execution-flow)
- [Messages exchanged between the App and Cardlink](#messages-exchanged-between-the-app-and-cardlink)
    - [requestSMSCode](#requestsmscode)
    - [requestSMSCodeResponse](#requestsmscoderesponse)
    - [confirmSMSCode](#confirmsmscode)
    - [confirmSMSCodeResponse](#confirmsmscoderesponse)
    - [registerEGK](#registeregk)
    - [ready](#ready)
    - [1<sup>st</sup> sendAPDU](#1st-sendapdu)
    - [1<sup>st</sup> sendAPDUResponse](#1st-sendapduresponse)
    - [2<sup>nd</sup> sendAPDU](#2nd-sendapdu)
    - [2<sup>nd</sup> sendAPDUResponse](#2nd-sendapduresponse)
    - [eRezeptTokensFromAVS](#erezepttokensfromavs)
    - [eRezeptBundlesFromAVS](#erezeptbundlesfromavs)

## Introduction

This repository implements an iOS application that uses the NFC capabilities of the phone to establish communication between electronic health cards (eGK) and [Cardlink](https://github.com/med-united/virtual-nfc-card-terminal) allowing users to see the prescriptions on their cards and order their medication.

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

## Dependencies

The project relies on the following packages and frameworks:

+ Starscream (from: 4.0.6)

+ OpenHealthCardKit (from: 5.6.0)

+ GemCommonsKit (from 1.0.0)

+ DataKit (from: 1.0.0)

Additional targets within the project include:

+ DataModels

+ DataParsing

+ Egk

+ WebSocket

## Execution flow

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

## Messages exchanged between the App and Cardlink

### requestSMSCode

**App &rarr; Cardlink**

#### Structure

```
[
    {
        "type": "requestSMSCode",
        "payload": "base64 encoded String with a specific structure and that includes the phone number of the user"
    },
    "card session Id (UUID generated)"
]
```

#### Example message

```
[
    {
        "type": "requestSMSCode",
        "payload": "eyJwaG9uZU51bWJlciI6IjE1NTEwNjg2Nzk0IiwidGV4dFRlbXBsYXRlIjoiQml0dGUgZ2ViZW4gU2llIGluIGRlciBDYXJkTGluayBBcHAgZm9sZ2VuZGVuIENvZGUgZWluOiB7MH0iLCJ0ZXh0UmVhc3NpZ25tZW50VGVtcGxhdGUiOiJJaHJlIEdlc3VuZGhlaXRza2FydGUgezB9IHd1cmRlIGRlciBUZWxlZm9ubnVtbWVyIHsxfSBuZXUgenVnZW9yZG5ldC4gV2VubiBTaWUgZGllc2UgVGVsZWZvbm51bW1lciBrZW5uZW4sIGlzdCBhbGxlcyBpbiBPcmRudW5nLiBXZW5uIElocmUgS2FydGUgZ2VzdG9obGVuIHd1cmRlLCBsYXNzZW4gU2llIGRpZXNlIGJpdHRlIHZvbiBJaHJlciBWZXJzaWNoZXJ1bmcgc3BlcnJlbi4iLCJzZW5kZXJJZCI6ImNhcmRsaW5rIn0="
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046"
]
```

#### Decoded base64 payload

```
{
    "senderId": "cardlink",
    "textTemplate": "Bitte geben Sie in der CardLink App folgenden Code ein: {0}",
    "phoneNumber": "15510686794",
    "textReassignmentTemplate": "Ihre Gesundheitskarte {0} wurde der Telefonnummer {1} neu zugeordnet. Wenn Sie diese Telefonnummer kennen, ist alles in Ordnung. Wenn Ihre Karte gestohlen wurde, lassen Sie diese bitte von Ihrer Versicherung sperren."
}
```

---

### requestSMSCodeResponse

**Cardlink &rarr; App**

#### Example message

```
[
    {
        "type": "requestSMSCodeResponse",
        "payload": "eyJzbXNTdGF0dXMiOiJUaGUgU01TIHZhbGlkYXRpb24gY29kZSB3YXMgc3VjY2VzZnVsbHkgc2VudCB0byArNDkxNTUxMDY4Njc5NCwgbWVzc2FnZUlkID0gMzI0MGQ1ZTEtZGYzZi01YWFlLWFlNWUtOGFlZjNmNzRjNDA0In0="
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    null
]
```

#### Decoded base64 payload

```
{
    "smsStatus": "The SMS validation code was succesfully sent to +4915510686794, messageId = 3240d5e1-df3f-5aae-ae5e-8aef3f74c404"
}
```

---

### confirmSMSCode

**App &rarr; Cardlink**

#### Structure

```
[
    {
        "type": "confirmSMSCode",
        "payload": "base64 encoded String with the verification code inserted by the user"
    },
    "card session Id"
]
```

#### Example message

```
[
    {
        "type": "confirmSMSCode",
        "payload": "eyJzbXNDb2RlIjoiMTE1NzcxIn0="
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046"
]
```

#### Decoded base64 payload

```
{
    "smsCode":"115771"
}
```

---

### confirmSMSCodeResponse

**Cardlink &rarr; App**

#### Example message

```
[
    {
        "type": "confirmSMSCodeResponse",
        "payload": "eyJyZXN1bHQiOiJTVUNDRVNTIn0="
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    null
]
```

#### Decoded base64 payload

```
{"result": "SUCCESS"}
```

---

### registerEGK

**App &rarr; Cardlink**

#### Structure

```
[
    {
        "type": "registerEGK",
        "payload": "base64 encoded String with card details obtained from the NFC scan"
    },
    "card session Id",
    "new UUID that is no longer used"
]
```

#### Example message

```
[
    {
        "type": "registerEGK",
        "payload": "eyJjdmNDQSI6ImZ5R0IySDlPZ1pGZktRRndRZ2hFUlVkWVdJWUNJSDlKVFFZSUtvWkl6ajBFQXdLR1FRUmozdE5kaVwvSjBac3hoK1NrR1M1RHVhYlwvbUZuemNKdVhXb0NWN2JYTzhONmt4NWlxMVh4SG52U3A3aEl6aTBFbzk3anBGcEJrbDhkVm5VUnVBZkVLM1h5QUlSRVZCVkZnV0FpRlwvVEJNR0NDcUNGQUJNQklFWVV3ZUFBQUFBQUFBQVh5VUdBZ0VBQWdFSFh5UUdBZ2tBQWdFR1h6ZEFlNFwvZ0Z3VHhxZzhJOVc0cWdqVnBcLzk4YkYyRGpvNFpcL1wvd2RhUngxNGxZaHUyWUZkbEgrcFpwYnJwaEtlUkVMVUJmanRJZEU1M1oydzFkSVAyRzZLVXc9PSIsImNsaWVudCI6IkNPTSIsImdkbyI6IldncUFKMmlCS1ZWV01WaEEiLCJhdHIiOiI0QkVDQWdnSkFnTUFnQUlDQWdnSkFnSUlDVjlTRElCbUJVUkZSeXRFYzVZaDROQURCQVFCMGhCRVJVbEdXRFV5UmpSSFJFcE5BUUFBMHhCRVJVY3JSRk16TjA5VFIwc3lBUUFBMUJCRVJVY3JSRk16TjBkTFZqQXpBUUFBMVFNRUJBSFdFRVJGUnl0RVEwSXlRMVJITURFQkFBRFhFRVJGUnl0RVVFUlFVMTlmWDE4QkJnQT0iLCJ4NTA5QXV0aFJTQSI6Ik1JSUU2VENDQTlHZ0F3SUJBZ0lESzZKdU1BMEdDU3FHU0liM0RRRUJDd1VBTUlHc01Rc3dDUVlEVlFRR0V3SkVSVEV6TURFR0ExVUVDZ3dxUVhSdmN5QkpibVp2Y20xaGRHbHZiaUJVWldOb2JtOXNiMmQ1SUVkdFlrZ2dUazlVTFZaQlRFbEVNVVV3UXdZRFZRUUxERHhGYkdWcmRISnZibWx6WTJobElFZGxjM1Z1WkdobGFYUnphMkZ5ZEdVdFEwRWdaR1Z5SUZSbGJHVnRZWFJwYTJsdVpuSmhjM1J5ZFd0MGRYSXhJVEFmQmdOVkJBTU1HRUZVVDFNdVJVZExMVU5CTWpBMklGUkZVMVF0VDA1TVdUQWVGdzB5TXpBeU1UWXhOakV5TURGYUZ3MHlPREF5TVRZeE5qRXlNREZhTUlHSE1Rc3dDUVlEVlFRR0V3SkVSVEVUTUJFR0ExVUVDZ3dLUVU5TElFSkJXVVZTVGpFU01CQUdBMVVFQ3d3Sk1UQTRNekV3TkRBd01STXdFUVlEVlFRTERBcEJNREV3TmpnME1EVTBNUTh3RFFZRFZRUUVEQVpXYVc1cGMyb3hFREFPQmdOVkJDb01CMFpoZUdsa2FtWXhGekFWQmdOVkJBTU1EbFpwYm1semFpQkdZWGhwWkdwbU1JSUJJakFOQmdrcWhraUc5dzBCQVFFRkFBT0NBUThBTUlJQkNnS0NBUUVBdU1LMnlkVDA1dkEzXC9nWldCS0sweDFpZ2JmSmQrVXJCWm9CUmdYcXFXUE5hZjlqWkI1Tm1qTFhyMUtMWVVhd0Z4b3lOc2VJWHg0THMwckxEZjJocmlscHJQaUhpTzJ3andkMldvNEFGekxiYzk3ZjJSS3ljMUhvczYyc0VzRnhtUktKeHRoZDJraDN1UlwvZmRMbTBzbnhVNjlwWnVvRnI0U2pJUkdwdWlqNFhHa2tIdEVxSXZZaXVaSUF2U1BkUEpvZHhwT0tCakI4WWdOZ1Y0Wm9sSWg1RWpzUWh6U2xBVm5wU0V1clhSTlhQNjBzbGFEU3JUTWtFc3Rma3Jnb2xoanZCTXp6MlN4T3UwSjRCV3grQldxZTBTUXhSY2V6UWFvTlhMUTFxTmFuSmtpcmp3ZEkzYU5KaDh0RHZEMHBNOXM5Nm43UUNNTWpaRVlDSGxqQkg0clFJREFRQUJvNElCTlRDQ0FURXdIUVlEVlIwT0JCWUVGQXVJRVlrWVZLREdMMmxYbjJHWnNuK3dRejhZTUE0R0ExVWREd0VCXC93UUVBd0lIZ0RBTUJnTlZIUk1CQWY4RUFqQUFNRkVHQTFVZElBUktNRWd3Q1FZSEtvSVVBRXdFUmpBN0JnZ3FnaFFBVEFTQkl6QXZNQzBHQ0NzR0FRVUZCd0lCRmlGb2RIUndPaTh2ZDNkM0xtZGxiV0YwYVdzdVpHVXZaMjh2Y0c5c2FXTnBaWE13TndZSUt3WUJCUVVIQVFFRUt6QXBNQ2NHQ0NzR0FRVUZCekFCaGh0b2RIUndPaTh2YjJOemNDNWxaMnN0ZEdWemRDMTBjM0F1WkdVd0h3WURWUjBqQkJnd0ZvQVVzQ1RKMXBuRWtEWXVOQlhWM01vOHp2RnE0XC84d0V3WURWUjBsQkF3d0NnWUlLd1lCQlFVSEF3SXdNQVlGS3lRSUF3TUVKekFsTUNNd0lUQWZNQjB3RUF3T1ZtVnljMmxqYUdWeWRHVXZMWEl3Q1FZSEtvSVVBRXdFTVRBTkJna3Foa2lHOXcwQkFRc0ZBQU9DQVFFQU9Od25TbnMzRyt5YkZLK1VuWGxodkRRTFdVaG1aRFlLK3YreDhUNEpGdSs2dDNDZzFYU0FsenhlSHJNalhDc1FPMDhORW1ybDB3dzFZKzd5VzVLXC9IM0ZjaDRXcm85Zm1pWmJTelpLXC9GYVM4VHJkVXdjWVlJTmVwbjB5UGYxN1hXMVlBcmljXC93aEFoN0k0dk8xWnJoV3BhbkNNUlNhaUpZdG5vUVAwaitucmhZVFJweklEZjJkbiszdVhBdmVha3FjRm9zb3gyVXUrUWVVMzdQN29ScHVwNGJwTGtjNTNUVXBmWExWYVN0VEd5UTRjUW9XV3dPZW5wTlhsOUxmQURUR3NVZG1PXC9YUjdxR0VreHhGU3A2MVNLZ3dSN2wxNDJ3N3Y2dTZNdWVWVlRPdHNWOTlVYUhUaWJWcWdicUF0SFh3TXNDbFFLQ1hTeVVOSTY1QlBVZXc9PSIsImN2Y0F1dGgiOiJmeUdCMm45T2daTmZLUUZ3UWdoRVJVRlVXQllDSVg5SlN3WUdLeVFEQlFNQmhrRUVEbzNuRm1NMzZBY0lYQmV1XC9Fb21FVWZsc3Nsd3FxQkQ3ZjRQckFVM0hrZENZVFFEbVwvNWJKUzl3ak51UmZWSVBFR2pYMUNUcHI1SVdla3Z3amhjRGRWOGdEQUFKZ0Nkb2dTbFZWakZZUUg5TUV3WUlLb0lVQUV3RWdSaFRCd0FBQUFBQUFBQmZKUVlDQXdBQ0FRWmZKQVlDQ0FBQ0FRWmZOMEJrUjdcL0tJWE9XdnkxeEIwM1dyOW5QaEpndDRUYnl1dnVqcWFaVEZlN2FHa1R1d1FpN2piVlwvNWMzVHVIZnRmaXpwWnQ3NHBVR3dcL1REVVo4TWdIZFQ2IiwieDUwOUF1dGhFQ0MiOiJNSUlEWFRDQ0F3U2dBd0lCQWdJREx0VytNQW9HQ0NxR1NNNDlCQU1DTUlHc01Rc3dDUVlEVlFRR0V3SkVSVEV6TURFR0ExVUVDZ3dxUVhSdmN5QkpibVp2Y20xaGRHbHZiaUJVWldOb2JtOXNiMmQ1SUVkdFlrZ2dUazlVTFZaQlRFbEVNVVV3UXdZRFZRUUxERHhGYkdWcmRISnZibWx6WTJobElFZGxjM1Z1WkdobGFYUnphMkZ5ZEdVdFEwRWdaR1Z5SUZSbGJHVnRZWFJwYTJsdVpuSmhjM1J5ZFd0MGRYSXhJVEFmQmdOVkJBTU1HRUZVVDFNdVJVZExMVU5CTWpBMUlGUkZVMVF0VDA1TVdUQWVGdzB5TXpBeU1UWXhOakV5TWpKYUZ3MHlPREF5TVRZeE5qRXlNakphTUlHSE1Rc3dDUVlEVlFRR0V3SkVSVEVUTUJFR0ExVUVDZ3dLUVU5TElFSkJXVVZTVGpFU01CQUdBMVVFQ3d3Sk1UQTRNekV3TkRBd01STXdFUVlEVlFRTERBcEJNREV3TmpnME1EVTBNUTh3RFFZRFZRUUVEQVpXYVc1cGMyb3hFREFPQmdOVkJDb01CMFpoZUdsa2FtWXhGekFWQmdOVkJBTU1EbFpwYm1semFpQkdZWGhwWkdwbU1Gb3dGQVlIS29aSXpqMENBUVlKS3lRREF3SUlBUUVIQTBJQUJDbGpcL2xEUEtmTW9TTDk5OVV6ZFJ0M250OVA4b0YzZjVJMlwvY0FoVU5DVUNhQ292QUJIYk1YQXdvN09sUkRFeGR1VFdUcGFuNnhRV3ZIZ25mc2RWbmx1amdnRTFNSUlCTVRBZEJnTlZIUTRFRmdRVXB1cEFSSFRmQWh3T25UMHh6UGNcL2ljRlZ5S2N3RGdZRFZSMFBBUUhcL0JBUURBZ2VBTUF3R0ExVWRFd0VCXC93UUNNQUF3VVFZRFZSMGdCRW93U0RBSkJnY3FnaFFBVEFSR01Ec0dDQ3FDRkFCTUJJRWpNQzh3TFFZSUt3WUJCUVVIQWdFV0lXaDBkSEE2THk5M2QzY3VaMlZ0WVhScGF5NWtaUzluYnk5d2IyeHBZMmxsY3pBM0JnZ3JCZ0VGQlFjQkFRUXJNQ2t3SndZSUt3WUJCUVVITUFHR0cyaDBkSEE2THk5dlkzTndMbVZuYXkxMFpYTjBMWFJ6Y0M1a1pUQWZCZ05WSFNNRUdEQVdnQlJHb1wvbGVKMmpCaitkblRGQnFKQjhiYlczMlhEQVRCZ05WSFNVRUREQUtCZ2dyQmdFRkJRY0RBakF3QmdVckpBZ0RBd1FuTUNVd0l6QWhNQjh3SFRBUURBNVdaWEp6YVdOb1pYSjBaUzh0Y2pBSkJnY3FnaFFBVEFReE1Bb0dDQ3FHU000OUJBTUNBMGNBTUVRQ0lDSU01WU9HXC9xS0FMTERoS202QnFmZ0VtdGxITW84T2JyNVdNajJSVUl3OUFpQUVHOTJpNDRxUE1VOGRmbkx3dURpcWNqMUdIbHlKeTl1MWxCVmpkUWhjd3c9PSIsImNhcmRTZXNzaW9uSWQiOiI4OUUzMTMzRC02QjNDLTQ3MDUtOTc5QS01MEUwOTFEOEIwNDYiLCJjYXJkVmVyc2lvbiI6Ijd5dkFBd0lBQU1FREJBVUJ3aEJFUlVjclJGTXpOMGRMVmpBekFRQUF4QU1CQUFERkF3SUFBTWNEQVFBQSJ9"
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    "97FA5155-E431-41DE-9D2A-080F3E23A1A6"
]
```

#### Decoded base64 payload

```
{
    "cvcCA": "fyGB2H9OgZFfKQFwQghERUdYWIYCIH9JTQYIKoZIzj0EAwKGQQRj3tNdi\/J0Zsxh+SkGS5Duab\/mFnzcJuXWoCV7bXO8N6kx5iq1XxHnvSp7hIzi0Eo97jpFpBkl8dVnURuAfEK3XyAIREVBVFgWAiF\/TBMGCCqCFABMBIEYUweAAAAAAAAAXyUGAgEAAgEHXyQGAgkAAgEGXzdAe4\/gFwTxqg8I9W4qgjVp\/98bF2Djo4Z\/\/wdaRx14lYhu2YFdlH+pZpbrphKeRELUBfjtIdE53Z2w1dIP2G6KUw==",
    "client": "COM",
    "gdo": "WgqAJ2iBKVVWMVhA",
    "atr": "4BECAggJAgMAgAICAggJAgIICV9SDIBmBURFRytEc5Yh4NADBAQB0hBERUlGWDUyRjRHREpNAQAA0xBERUcrRFMzN09TR0syAQAA1BBERUcrRFMzN0dLVjAzAQAA1QMEBAHWEERFRytEQ0IyQ1RHMDEBAADXEERFRytEUERQU19fX18BBgA=",
    "x509AuthRSA":"MIIE6TCCA9GgAwIBAgIDK6JuMA0GCSqGSIb3DQEBCwUAMIGsMQswCQYDVQQGEwJERTEzMDEGA1UECgwqQXRvcyBJbmZvcm1hdGlvbiBUZWNobm9sb2d5IEdtYkggTk9ULVZBTElEMUUwQwYDVQQLDDxFbGVrdHJvbmlzY2hlIEdlc3VuZGhlaXRza2FydGUtQ0EgZGVyIFRlbGVtYXRpa2luZnJhc3RydWt0dXIxITAfBgNVBAMMGEFUT1MuRUdLLUNBMjA2IFRFU1QtT05MWTAeFw0yMzAyMTYxNjEyMDFaFw0yODAyMTYxNjEyMDFaMIGHMQswCQYDVQQGEwJERTETMBEGA1UECgwKQU9LIEJBWUVSTjESMBAGA1UECwwJMTA4MzEwNDAwMRMwEQYDVQQLDApBMDEwNjg0MDU0MQ8wDQYDVQQEDAZWaW5pc2oxEDAOBgNVBCoMB0ZheGlkamYxFzAVBgNVBAMMDlZpbmlzaiBGYXhpZGpmMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAuMK2ydT05vA3\/gZWBKK0x1igbfJd+UrBZoBRgXqqWPNaf9jZB5NmjLXr1KLYUawFxoyNseIXx4Ls0rLDf2hrilprPiHiO2wjwd2Wo4AFzLbc97f2RKyc1Hos62sEsFxmRKJxthd2kh3uR\/fdLm0snxU69pZuoFr4SjIRGpuij4XGkkHtEqIvYiuZIAvSPdPJodxpOKBjB8YgNgV4ZolIh5EjsQhzSlAVnpSEurXRNXP60slaDSrTMkEstfkrgolhjvBMzz2SxOu0J4BWx+BWqe0SQxRcezQaoNXLQ1qNanJkirjwdI3aNJh8tDvD0pM9s96n7QCMMjZEYCHljBH4rQIDAQABo4IBNTCCATEwHQYDVR0OBBYEFAuIEYkYVKDGL2lXn2GZsn+wQz8YMA4GA1UdDwEB\/wQEAwIHgDAMBgNVHRMBAf8EAjAAMFEGA1UdIARKMEgwCQYHKoIUAEwERjA7BggqghQATASBIzAvMC0GCCsGAQUFBwIBFiFodHRwOi8vd3d3LmdlbWF0aWsuZGUvZ28vcG9saWNpZXMwNwYIKwYBBQUHAQEEKzApMCcGCCsGAQUFBzABhhtodHRwOi8vb2NzcC5lZ2stdGVzdC10c3AuZGUwHwYDVR0jBBgwFoAUsCTJ1pnEkDYuNBXV3Mo8zvFq4\/8wEwYDVR0lBAwwCgYIKwYBBQUHAwIwMAYFKyQIAwMEJzAlMCMwITAfMB0wEAwOVmVyc2ljaGVydGUvLXIwCQYHKoIUAEwEMTANBgkqhkiG9w0BAQsFAAOCAQEAONwnSns3G+ybFK+UnXlhvDQLWUhmZDYK+v+x8T4JFu+6t3Cg1XSAlzxeHrMjXCsQO08NEmrl0ww1Y+7yW5K\/H3Fch4Wro9fmiZbSzZK\/FaS8TrdUwcYYINepn0yPf17XW1YAric\/whAh7I4vO1ZrhWpanCMRSaiJYtnoQP0j+nrhYTRpzIDf2dn+3uXAveakqcFosox2Uu+QeU37P7oRpup4bpLkc53TUpfXLVaStTGyQ4cQoWWwOenpNXl9LfADTGsUdmO\/XR7qGEkxxFSp61SKgwR7l142w7v6u6MueVVTOtsV99UaHTibVqgbqAtHXwMsClQKCXSyUNI65BPUew==",
    "cvcAuth": "fyGB2n9OgZNfKQFwQghERUFUWBYCIX9JSwYGKyQDBQMBhkEEDo3nFmM36AcIXBeu\/EomEUflsslwqqBD7f4PrAU3HkdCYTQDm\/5bJS9wjNuRfVIPEGjX1CTpr5IWekvwjhcDdV8gDAAJgCdogSlVVjFYQH9MEwYIKoIUAEwEgRhTBwAAAAAAAABfJQYCAwACAQZfJAYCCAACAQZfN0BkR7\/KIXOWvy1xB03Wr9nPhJgt4TbyuvujqaZTFe7aGkTuwQi7jbV\/5c3TuHftfizpZt74pUGw\/TDUZ8MgHdT6",
    "x509AuthECC": "MIIDXTCCAwSgAwIBAgIDLtW+MAoGCCqGSM49BAMCMIGsMQswCQYDVQQGEwJERTEzMDEGA1UECgwqQXRvcyBJbmZvcm1hdGlvbiBUZWNobm9sb2d5IEdtYkggTk9ULVZBTElEMUUwQwYDVQQLDDxFbGVrdHJvbmlzY2hlIEdlc3VuZGhlaXRza2FydGUtQ0EgZGVyIFRlbGVtYXRpa2luZnJhc3RydWt0dXIxITAfBgNVBAMMGEFUT1MuRUdLLUNBMjA1IFRFU1QtT05MWTAeFw0yMzAyMTYxNjEyMjJaFw0yODAyMTYxNjEyMjJaMIGHMQswCQYDVQQGEwJERTETMBEGA1UECgwKQU9LIEJBWUVSTjESMBAGA1UECwwJMTA4MzEwNDAwMRMwEQYDVQQLDApBMDEwNjg0MDU0MQ8wDQYDVQQEDAZWaW5pc2oxEDAOBgNVBCoMB0ZheGlkamYxFzAVBgNVBAMMDlZpbmlzaiBGYXhpZGpmMFowFAYHKoZIzj0CAQYJKyQDAwIIAQEHA0IABClj\/lDPKfMoSL999UzdRt3nt9P8oF3f5I2\/cAhUNCUCaCovABHbMXAwo7OlRDExduTWTpan6xQWvHgnfsdVnlujggE1MIIBMTAdBgNVHQ4EFgQUpupARHTfAhwOnT0xzPc\/icFVyKcwDgYDVR0PAQH\/BAQDAgeAMAwGA1UdEwEB\/wQCMAAwUQYDVR0gBEowSDAJBgcqghQATARGMDsGCCqCFABMBIEjMC8wLQYIKwYBBQUHAgEWIWh0dHA6Ly93d3cuZ2VtYXRpay5kZS9nby9wb2xpY2llczA3BggrBgEFBQcBAQQrMCkwJwYIKwYBBQUHMAGGG2h0dHA6Ly9vY3NwLmVnay10ZXN0LXRzcC5kZTAfBgNVHSMEGDAWgBRGo\/leJ2jBj+dnTFBqJB8bbW32XDATBgNVHSUEDDAKBggrBgEFBQcDAjAwBgUrJAgDAwQnMCUwIzAhMB8wHTAQDA5WZXJzaWNoZXJ0ZS8tcjAJBgcqghQATAQxMAoGCCqGSM49BAMCA0cAMEQCICIM5YOG\/qKALLDhKm6BqfgEmtlHMo8Obr5WMj2RUIw9AiAEG92i44qPMU8dfnLwuDiqcj1GHlyJy9u1lBVjdQhcww==",
    "cardSessionId": "89E3133D-6B3C-4705-979A-50E091D8B046",
    "cardVersion": "7yvAAwIAAMEDBAUBwhBERUcrRFMzN0dLVjAzAQAAxAMBAADFAwIAAMcDAQAA"
}
```

---

### ready

**Cardlink &rarr; App**

#### Example message

```
[
    {
        "type": "ready",
        "payload": null
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    null
]
```

---

### 1<sup>st</sup> sendAPDU

**Cardlink &rarr; App**

#### Example message

```
[
    {
        "type": "sendAPDU",
        "payload": "eyJjYXJkU2Vzc2lvbklkIjoiODlFMzEzM0QtNkIzQy00NzA1LTk3OUEtNTBFMDkxRDhCMDQ2IiwiYXBkdSI6IkFDSkJwQWFFQVFtQUFRQT0ifQ=="
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    "6cf4f05a-e06a-454c-bb94-0b76fb7bf16d"
]
```

#### Decoded base64 payload

```
{
    "cardSessionId": "89E3133D-6B3C-4705-979A-50E091D8B046",
    "apdu": "ACJBpAaEAQmAAQA="
}
```

---

### 1<sup>st</sup> sendAPDUResponse

**App &rarr; Cardlink**

#### Structure

```
[
    {
        "type": "sendAPDUResponse",
        "payload": "base64 encoded string containing the hexadecimal response from the card after the apdu command from the first sendAPDU was executed"
    },
    "card session Id",
    "correlation Id that was received in the first sendAPDU"
]
```

#### Example message

```
[
    {
        "type": "sendAPDUResponse",
        "payload": "eyJyZXNwb25zZSI6ImtBQT0ifQ=="
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    "6cf4f05a-e06a-454c-bb94-0b76fb7bf16d"
]
```

#### Decoded base64 payload

```
{
    "response": "kAA="
}
```

---

### 2<sup>nd</sup> sendAPDU

**Cardlink &rarr; App**

#### Example message

```
[
    {
        "type": "sendAPDU",
        "payload": "eyJjYXJkU2Vzc2lvbklkIjoiODlFMzEzM0QtNkIzQy00NzA1LTk3OUEtNTBFMDkxRDhCMDQ2IiwiYXBkdSI6IkFJZ0FBQmlBSjJpQktWVldNVmhBS2NGY0FvbTFCclJsb0IvU0ltd0EifQ=="
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    "6827790e-51fb-44c6-831d-9c14c53eedd3"
]
```

#### Decoded base64 payload

```
{
    "cardSessionId": "89E3133D-6B3C-4705-979A-50E091D8B046",
    "apdu": "AIgAABiAJ2iBKVVWMVhAKcFcAom1BrRloB/SImwA"
}
```

---

### 2<sup>nd</sup> sendAPDUResponse

**App &rarr; Cardlink**

#### Structure

```
[
    {
        "type": "sendAPDUResponse",
        "payload": "base64 encoded string containing the hexadecimal response from the card after the apdu command from the second sendAPDU was executed"
    },
        "card session Id",
        "correlation Id that was received in the second sendAPDU"
]
```

#### Example message

```
[
    {
        "type": "sendAPDUResponse",
        "payload": "eyJyZXNwb25zZSI6IlF1RFYxXC9IWWV5clwvVllUb1lJdzd5MGY4aVZaMU5RRHE2bmdFdkdBK1pRRUlpXC9oeXJhRzViODRoeVV0U2MzYWZxbVlIZHA2RFwvaCs5Q2V1ZUZcL3J3OTVBQSJ9"
    },
    "89E3133D-6B3C-4705-979A-50E091D8B046",
    "6827790e-51fb-44c6-831d-9c14c53eedd3"
]
```

#### Decoded base64 payload

```
{
    "response": "QuDV1\/HYeyr\/VYToYIw7y0f8iVZ1NQDq6ngEvGA+ZQEIi\/hyraG5b84hyUtSc3afqmYHdp6D\/h+9CeueF\/rw95AA"
}
```

---

### eRezeptTokensFromAVS

**Cardlink &rarr; App**

#### Example message

```
[
    {
        "type": "eRezeptTokensFromAVS",
        "payload": "eyJzbG90SWQiOjIsImN0SWQiOiJlN2E4YTA5NS0xNjEzLTRiZmYtYTcxNC0yMTJiNzJhZGZkYWQiLCJ0b2tlbnMiOiI8QnVuZGxlIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cIjc5MzYxZDk4LWJmYzYtNDUxYS04NTMzLTM2ZmM5ZTczZmRjMVwiLz48dHlwZSB2YWx1ZT1cInNlYXJjaHNldFwiLz48dGltZXN0YW1wIHZhbHVlPVwiMjAyNC0wNy0xNVQwODozMDozNy45NDIrMDA6MDBcIi8+PHRvdGFsIHZhbHVlPVwiM1wiLz48ZW50cnk+PGZ1bGxVcmwgdmFsdWU9XCJodHRwczovL2VycC1yZWYuemVudHJhbC5lcnAuc3BsaXRkbnMudGktZGllbnN0ZS5kZS9UYXNrLzE2MC4wMDAuMjI2LjQzOC4wMzMuNDRcIi8+PHJlc291cmNlPjxUYXNrIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cIjE2MC4wMDAuMjI2LjQzOC4wMzMuNDRcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvU3RydWN0dXJlRGVmaW5pdGlvbi9HRU1fRVJQX1BSX1Rhc2t8MS4yXCIvPjwvbWV0YT48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9TdHJ1Y3R1cmVEZWZpbml0aW9uL0dFTV9FUlBfRVhfUHJlc2NyaXB0aW9uVHlwZVwiPjx2YWx1ZUNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL0NvZGVTeXN0ZW0vR0VNX0VSUF9DU19GbG93VHlwZVwiLz48Y29kZSB2YWx1ZT1cIjE2MFwiLz48ZGlzcGxheSB2YWx1ZT1cIk11c3RlciAxNiAoQXBvdGhla2VucGZsaWNodGlnZSBBcnpuZWltaXR0ZWwpXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvU3RydWN0dXJlRGVmaW5pdGlvbi9HRU1fRVJQX0VYX0V4cGlyeURhdGVcIj48dmFsdWVEYXRlIHZhbHVlPVwiMjAyNC0xMC0wMlwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9TdHJ1Y3R1cmVEZWZpbml0aW9uL0dFTV9FUlBfRVhfQWNjZXB0RGF0ZVwiPjx2YWx1ZURhdGUgdmFsdWU9XCIyMDI0LTA3LTMwXCIvPjwvZXh0ZW5zaW9uPjxpZGVudGlmaWVyPjx1c2UgdmFsdWU9XCJvZmZpY2lhbFwiLz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL05hbWluZ1N5c3RlbS9HRU1fRVJQX05TX1ByZXNjcmlwdGlvbklkXCIvPjx2YWx1ZSB2YWx1ZT1cIjE2MC4wMDAuMjI2LjQzOC4wMzMuNDRcIi8+PC9pZGVudGlmaWVyPjxpZGVudGlmaWVyPjx1c2UgdmFsdWU9XCJvZmZpY2lhbFwiLz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL05hbWluZ1N5c3RlbS9HRU1fRVJQX05TX0FjY2Vzc0NvZGVcIi8+PHZhbHVlIHZhbHVlPVwiOGZiOGZjMzIxNjc5ZjMxMjkwZGE1NDNhMzJhMDExZWE5MWM0OWZiM2RmNDhmMWFlZWI0Njg4YTljN2VlYTRkZFwiLz48L2lkZW50aWZpZXI+PHN0YXR1cyB2YWx1ZT1cInJlYWR5XCIvPjxpbnRlbnQgdmFsdWU9XCJvcmRlclwiLz48Zm9yPjxpZGVudGlmaWVyPjxzeXN0ZW0gdmFsdWU9XCJodHRwOi8vZmhpci5kZS9zaWQvZ2t2L2t2aWQtMTBcIi8+PHZhbHVlIHZhbHVlPVwiQTAxMDY4NDA1NFwiLz48L2lkZW50aWZpZXI+PC9mb3I+PGF1dGhvcmVkT24gdmFsdWU9XCIyMDI0LTA3LTAyVDE1OjA4OjA1LjcwMCswMDowMFwiLz48bGFzdE1vZGlmaWVkIHZhbHVlPVwiMjAyNC0wNy0xMFQxMDo0MDowNy43NzIrMDA6MDBcIi8+PHBlcmZvcm1lclR5cGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL0NvZGVTeXN0ZW0vR0VNX0VSUF9DU19Pcmdhbml6YXRpb25UeXBlXCIvPjxjb2RlIHZhbHVlPVwidXJuOm9pZDoxLjIuMjc2LjAuNzYuNC41NFwiLz48ZGlzcGxheSB2YWx1ZT1cIsOWZmZlbnRsaWNoZSBBcG90aGVrZVwiLz48L2NvZGluZz48dGV4dCB2YWx1ZT1cIsOWZmZlbnRsaWNoZSBBcG90aGVrZVwiLz48L3BlcmZvcm1lclR5cGU+PC9UYXNrPjwvcmVzb3VyY2U+PHNlYXJjaD48bW9kZSB2YWx1ZT1cIm1hdGNoXCIvPjwvc2VhcmNoPjwvZW50cnk+PGVudHJ5PjxmdWxsVXJsIHZhbHVlPVwiaHR0cHM6Ly9lcnAtcmVmLnplbnRyYWwuZXJwLnNwbGl0ZG5zLnRpLWRpZW5zdGUuZGUvVGFzay8xNjAuMDAwLjIyNi40MzguMDMyLjQ3XCIvPjxyZXNvdXJjZT48VGFzayB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCIxNjAuMDAwLjIyNi40MzguMDMyLjQ3XCIvPjxtZXRhPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL1N0cnVjdHVyZURlZmluaXRpb24vR0VNX0VSUF9QUl9UYXNrfDEuMlwiLz48L21ldGE+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvU3RydWN0dXJlRGVmaW5pdGlvbi9HRU1fRVJQX0VYX1ByZXNjcmlwdGlvblR5cGVcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9Db2RlU3lzdGVtL0dFTV9FUlBfQ1NfRmxvd1R5cGVcIi8+PGNvZGUgdmFsdWU9XCIxNjBcIi8+PGRpc3BsYXkgdmFsdWU9XCJNdXN0ZXIgMTYgKEFwb3RoZWtlbnBmbGljaHRpZ2UgQXJ6bmVpbWl0dGVsKVwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL1N0cnVjdHVyZURlZmluaXRpb24vR0VNX0VSUF9FWF9FeHBpcnlEYXRlXCI+PHZhbHVlRGF0ZSB2YWx1ZT1cIjIwMjQtMTAtMDJcIi8+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvU3RydWN0dXJlRGVmaW5pdGlvbi9HRU1fRVJQX0VYX0FjY2VwdERhdGVcIj48dmFsdWVEYXRlIHZhbHVlPVwiMjAyNC0wNy0zMFwiLz48L2V4dGVuc2lvbj48aWRlbnRpZmllcj48dXNlIHZhbHVlPVwib2ZmaWNpYWxcIi8+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9OYW1pbmdTeXN0ZW0vR0VNX0VSUF9OU19QcmVzY3JpcHRpb25JZFwiLz48dmFsdWUgdmFsdWU9XCIxNjAuMDAwLjIyNi40MzguMDMyLjQ3XCIvPjwvaWRlbnRpZmllcj48aWRlbnRpZmllcj48dXNlIHZhbHVlPVwib2ZmaWNpYWxcIi8+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9OYW1pbmdTeXN0ZW0vR0VNX0VSUF9OU19BY2Nlc3NDb2RlXCIvPjx2YWx1ZSB2YWx1ZT1cIjY2M2VkMDM1MTRhMTUxYmY5YTJmZWMyMTE1ZTkyYzRjZDI3NzAwZjA0MGU0NjY3MTUyNDliMGExNjk1ZTBiZTBcIi8+PC9pZGVudGlmaWVyPjxzdGF0dXMgdmFsdWU9XCJyZWFkeVwiLz48aW50ZW50IHZhbHVlPVwib3JkZXJcIi8+PGZvcj48aWRlbnRpZmllcj48c3lzdGVtIHZhbHVlPVwiaHR0cDovL2ZoaXIuZGUvc2lkL2drdi9rdmlkLTEwXCIvPjx2YWx1ZSB2YWx1ZT1cIkEwMTA2ODQwNTRcIi8+PC9pZGVudGlmaWVyPjwvZm9yPjxhdXRob3JlZE9uIHZhbHVlPVwiMjAyNC0wNy0wMlQxNTowODowNS40ODYrMDA6MDBcIi8+PGxhc3RNb2RpZmllZCB2YWx1ZT1cIjIwMjQtMDctMTBUMTA6NDA6MDcuOTUyKzAwOjAwXCIvPjxwZXJmb3JtZXJUeXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9Db2RlU3lzdGVtL0dFTV9FUlBfQ1NfT3JnYW5pemF0aW9uVHlwZVwiLz48Y29kZSB2YWx1ZT1cInVybjpvaWQ6MS4yLjI3Ni4wLjc2LjQuNTRcIi8+PGRpc3BsYXkgdmFsdWU9XCLDlmZmZW50bGljaGUgQXBvdGhla2VcIi8+PC9jb2Rpbmc+PHRleHQgdmFsdWU9XCLDlmZmZW50bGljaGUgQXBvdGhla2VcIi8+PC9wZXJmb3JtZXJUeXBlPjwvVGFzaz48L3Jlc291cmNlPjxzZWFyY2g+PG1vZGUgdmFsdWU9XCJtYXRjaFwiLz48L3NlYXJjaD48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHBzOi8vZXJwLXJlZi56ZW50cmFsLmVycC5zcGxpdGRucy50aS1kaWVuc3RlLmRlL1Rhc2svMTYwLjAwMC4yMjYuMzYwLjA1NC4xN1wiLz48cmVzb3VyY2U+PFRhc2sgeG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiMTYwLjAwMC4yMjYuMzYwLjA1NC4xN1wiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9TdHJ1Y3R1cmVEZWZpbml0aW9uL0dFTV9FUlBfUFJfVGFza3wxLjJcIi8+PC9tZXRhPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL1N0cnVjdHVyZURlZmluaXRpb24vR0VNX0VSUF9FWF9QcmVzY3JpcHRpb25UeXBlXCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvQ29kZVN5c3RlbS9HRU1fRVJQX0NTX0Zsb3dUeXBlXCIvPjxjb2RlIHZhbHVlPVwiMTYwXCIvPjxkaXNwbGF5IHZhbHVlPVwiTXVzdGVyIDE2IChBcG90aGVrZW5wZmxpY2h0aWdlIEFyem5laW1pdHRlbClcIi8+PC92YWx1ZUNvZGluZz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9TdHJ1Y3R1cmVEZWZpbml0aW9uL0dFTV9FUlBfRVhfRXhwaXJ5RGF0ZVwiPjx2YWx1ZURhdGUgdmFsdWU9XCIyMDI0LTA5LTA0XCIvPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL1N0cnVjdHVyZURlZmluaXRpb24vR0VNX0VSUF9FWF9BY2NlcHREYXRlXCI+PHZhbHVlRGF0ZSB2YWx1ZT1cIjIwMjQtMDctMDJcIi8+PC9leHRlbnNpb24+PGlkZW50aWZpZXI+PHVzZSB2YWx1ZT1cIm9mZmljaWFsXCIvPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvTmFtaW5nU3lzdGVtL0dFTV9FUlBfTlNfUHJlc2NyaXB0aW9uSWRcIi8+PHZhbHVlIHZhbHVlPVwiMTYwLjAwMC4yMjYuMzYwLjA1NC4xN1wiLz48L2lkZW50aWZpZXI+PGlkZW50aWZpZXI+PHVzZSB2YWx1ZT1cIm9mZmljaWFsXCIvPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvTmFtaW5nU3lzdGVtL0dFTV9FUlBfTlNfQWNjZXNzQ29kZVwiLz48dmFsdWUgdmFsdWU9XCI4OGQ1MTI5ZWRlNGMwZWE1NGJkODhiMTJmZWY0Y2ZjZWQyZWQ4MDU5NDEwNGUzOWYxYzhlMzNlZjNlYmM1ZmVkXCIvPjwvaWRlbnRpZmllcj48c3RhdHVzIHZhbHVlPVwicmVhZHlcIi8+PGludGVudCB2YWx1ZT1cIm9yZGVyXCIvPjxmb3I+PGlkZW50aWZpZXI+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL3NpZC9na3Yva3ZpZC0xMFwiLz48dmFsdWUgdmFsdWU9XCJBMDEwNjg0MDU0XCIvPjwvaWRlbnRpZmllcj48L2Zvcj48YXV0aG9yZWRPbiB2YWx1ZT1cIjIwMjQtMDYtMDRUMTE6MTA6MjIuMzMwKzAwOjAwXCIvPjxsYXN0TW9kaWZpZWQgdmFsdWU9XCIyMDI0LTA3LTEwVDEwOjQwOjA3LjU5NiswMDowMFwiLz48cGVyZm9ybWVyVHlwZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvQ29kZVN5c3RlbS9HRU1fRVJQX0NTX09yZ2FuaXphdGlvblR5cGVcIi8+PGNvZGUgdmFsdWU9XCJ1cm46b2lkOjEuMi4yNzYuMC43Ni40LjU0XCIvPjxkaXNwbGF5IHZhbHVlPVwiw5ZmZmVudGxpY2hlIEFwb3RoZWtlXCIvPjwvY29kaW5nPjx0ZXh0IHZhbHVlPVwiw5ZmZmVudGxpY2hlIEFwb3RoZWtlXCIvPjwvcGVyZm9ybWVyVHlwZT48L1Rhc2s+PC9yZXNvdXJjZT48c2VhcmNoPjxtb2RlIHZhbHVlPVwibWF0Y2hcIi8+PC9zZWFyY2g+PC9lbnRyeT48L0J1bmRsZT4ifQ=="
    },
    null,
    "88066610-e4a5-457d-930e-9b89807d0b0d"
]
```

#### Decoded base64 payload

```
{
    "slotId": 2,
    "ctId": "e7a8a095-1613-4bff-a714-212b72adfdad",
    "tokens": "<Bundle xmlns=\"http://hl7.org/fhir\">
        <id value=\"79361d98-bfc6-451a-8533-36fc9e73fdc1\"/>
        <type value=\"searchset\"/>
        <timestamp value=\"2024-07-15T08:30:37.942+00:00\"/>
        <total value=\"3\"/>
        <entry>
            <fullUrl value=\"https://erp-ref.zentral.erp.splitdns.ti-dienste.de/Task/160.000.226.438.033.44\"/>
            <resource>
                <Task
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"160.000.226.438.033.44\"/>
                    <meta>
                        <profile value=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_PR_Task|1.2\"/>
                    </meta>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_PrescriptionType\">
                        <valueCoding>
                            <system value=\"https://gematik.de/fhir/erp/CodeSystem/GEM_ERP_CS_FlowType\"/>
                            <code value=\"160\"/>
                            <display value=\"Muster 16 (Apothekenpflichtige Arzneimittel)\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_ExpiryDate\">
                        <valueDate value=\"2024-10-02\"/>
                    </extension>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_AcceptDate\">
                        <valueDate value=\"2024-07-30\"/>
                    </extension>
                    <identifier>
                        <use value=\"official\"/>
                        <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId\"/>
                        <value value=\"160.000.226.438.033.44\"/>
                    </identifier>
                    <identifier>
                        <use value=\"official\"/>
                        <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_AccessCode\"/>
                        <value value=\"8fb8fc321679f31290da543a32a011ea91c49fb3df48f1aeeb4688a9c7eea4dd\"/>
                    </identifier>
                    <status value=\"ready\"/>
                    <intent value=\"order\"/>
                    <for>
                        <identifier>
                            <system value=\"http://fhir.de/sid/gkv/kvid-10\"/>
                            <value value=\"A010684054\"/>
                        </identifier>
                    </for>
                    <authoredOn value=\"2024-07-02T15:08:05.700+00:00\"/>
                    <lastModified value=\"2024-07-10T10:40:07.772+00:00\"/>
                    <performerType>
                        <coding>
                            <system value=\"https://gematik.de/fhir/erp/CodeSystem/GEM_ERP_CS_OrganizationType\"/>
                            <code value=\"urn:oid:1.2.276.0.76.4.54\"/>
                            <display value=\"Öffentliche Apotheke\"/>
                        </coding>
                        <text value=\"Öffentliche Apotheke\"/>
                    </performerType>
                </Task>
            </resource>
            <search>
                <mode value=\"match\"/>
            </search>
        </entry>
        <entry>
            <fullUrl value=\"https://erp-ref.zentral.erp.splitdns.ti-dienste.de/Task/160.000.226.438.032.47\"/>
            <resource>
                <Task
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"160.000.226.438.032.47\"/>
                    <meta>
                        <profile value=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_PR_Task|1.2\"/>
                    </meta>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_PrescriptionType\">
                        <valueCoding>
                            <system value=\"https://gematik.de/fhir/erp/CodeSystem/GEM_ERP_CS_FlowType\"/>
                            <code value=\"160\"/>
                            <display value=\"Muster 16 (Apothekenpflichtige Arzneimittel)\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_ExpiryDate\">
                        <valueDate value=\"2024-10-02\"/>
                    </extension>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_AcceptDate\">
                        <valueDate value=\"2024-07-30\"/>
                    </extension>
                    <identifier>
                        <use value=\"official\"/>
                        <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId\"/>
                        <value value=\"160.000.226.438.032.47\"/>
                    </identifier>
                    <identifier>
                        <use value=\"official\"/>
                        <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_AccessCode\"/>
                        <value value=\"663ed03514a151bf9a2fec2115e92c4cd27700f040e466715249b0a1695e0be0\"/>
                    </identifier>
                    <status value=\"ready\"/>
                    <intent value=\"order\"/>
                    <for>
                        <identifier>
                            <system value=\"http://fhir.de/sid/gkv/kvid-10\"/>
                            <value value=\"A010684054\"/>
                        </identifier>
                    </for>
                    <authoredOn value=\"2024-07-02T15:08:05.486+00:00\"/>
                    <lastModified value=\"2024-07-10T10:40:07.952+00:00\"/>
                    <performerType>
                        <coding>
                            <system value=\"https://gematik.de/fhir/erp/CodeSystem/GEM_ERP_CS_OrganizationType\"/>
                            <code value=\"urn:oid:1.2.276.0.76.4.54\"/>
                            <display value=\"Öffentliche Apotheke\"/>
                        </coding>
                        <text value=\"Öffentliche Apotheke\"/>
                    </performerType>
                </Task>
            </resource>
            <search>
                <mode value=\"match\"/>
            </search>
        </entry>
        <entry>
            <fullUrl value=\"https://erp-ref.zentral.erp.splitdns.ti-dienste.de/Task/160.000.226.360.054.17\"/>
            <resource>
                <Task
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"160.000.226.360.054.17\"/>
                    <meta>
                        <profile value=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_PR_Task|1.2\"/>
                    </meta>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_PrescriptionType\">
                        <valueCoding>
                            <system value=\"https://gematik.de/fhir/erp/CodeSystem/GEM_ERP_CS_FlowType\"/>
                            <code value=\"160\"/>
                            <display value=\"Muster 16 (Apothekenpflichtige Arzneimittel)\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_ExpiryDate\">
                        <valueDate value=\"2024-09-04\"/>
                    </extension>
                    <extension url=\"https://gematik.de/fhir/erp/StructureDefinition/GEM_ERP_EX_AcceptDate\">
                        <valueDate value=\"2024-07-02\"/>
                    </extension>
                    <identifier>
                        <use value=\"official\"/>
                        <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId\"/>
                        <value value=\"160.000.226.360.054.17\"/>
                    </identifier>
                    <identifier>
                        <use value=\"official\"/>
                        <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_AccessCode\"/>
                        <value value=\"88d5129ede4c0ea54bd88b12fef4cfced2ed80594104e39f1c8e33ef3ebc5fed\"/>
                    </identifier>
                    <status value=\"ready\"/>
                    <intent value=\"order\"/>
                    <for>
                        <identifier>
                            <system value=\"http://fhir.de/sid/gkv/kvid-10\"/>
                            <value value=\"A010684054\"/>
                        </identifier>
                    </for>
                    <authoredOn value=\"2024-06-04T11:10:22.330+00:00\"/>
                    <lastModified value=\"2024-07-10T10:40:07.596+00:00\"/>
                    <performerType>
                        <coding>
                            <system value=\"https://gematik.de/fhir/erp/CodeSystem/GEM_ERP_CS_OrganizationType\"/>
                            <code value=\"urn:oid:1.2.276.0.76.4.54\"/>
                            <display value=\"Öffentliche Apotheke\"/>
                        </coding>
                        <text value=\"Öffentliche Apotheke\"/>
                    </performerType>
                </Task>
            </resource>
            <search>
                <mode value=\"match\"/>
            </search>
        </entry>
    </Bundle>"
}
```

---

### eRezeptBundlesFromAVS

**Cardlink &rarr; App**

#### Example message

```
[
    {
        "type": "eRezeptBundlesFromAVS",
        "payload": "eyJzbG90SWQiOjIsImN0SWQiOiJlN2E4YTA5NS0xNjEzLTRiZmYtYTcxNC0yMTJiNzJhZGZkYWQiLCJidW5kbGVzIjpbIjxCdW5kbGUgeG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiM2E2ZTU1OTctZTQ5Mi00YWM1LWI2NTQtOTMyMTk0ODk1Y2IxXCIvPjxtZXRhPjxsYXN0VXBkYXRlZCB2YWx1ZT1cIjIwMjQtMDctMDJUMTc6MDU6MjAuMjI4KzAyOjAwXCIvPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9QUl9FUlBfQnVuZGxlfDEuMS4wXCIvPjwvbWV0YT48aWRlbnRpZmllcj48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9nZW1hdGlrLmRlL2ZoaXIvZXJwL05hbWluZ1N5c3RlbS9HRU1fRVJQX05TX1ByZXNjcmlwdGlvbklkXCIvPjx2YWx1ZSB2YWx1ZT1cIjE2MC4wMDAuMjI2LjQzOC4wMzMuNDRcIi8+PC9pZGVudGlmaWVyPjx0eXBlIHZhbHVlPVwiZG9jdW1lbnRcIi8+PHRpbWVzdGFtcCB2YWx1ZT1cIjIwMjQtMDctMDJUMTc6MDU6MjAuMjI4KzAyOjAwXCIvPjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvQ29tcG9zaXRpb24vNTQ1ZGU0MGQtZWYzNS00ZDAzLWI4ZDctYTYwYTVjZDZjYTJlXCIvPjxyZXNvdXJjZT48Q29tcG9zaXRpb24geG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiNTQ1ZGU0MGQtZWYzNS00ZDAzLWI4ZDctYTYwYTVjZDZjYTJlXCIvPjxtZXRhPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9QUl9FUlBfQ29tcG9zaXRpb258MS4xLjBcIi8+PC9tZXRhPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9FWF9GT1JfTGVnYWxfYmFzaXNcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX1NUQVRVU0tFTk5aRUlDSEVOXCIvPjxjb2RlIHZhbHVlPVwiMDBcIi8+PC92YWx1ZUNvZGluZz48L2V4dGVuc2lvbj48c3RhdHVzIHZhbHVlPVwiZmluYWxcIi8+PHR5cGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9Db2RlU3lzdGVtL0tCVl9DU19TRkhJUl9LQlZfRk9STVVMQVJfQVJUXCIvPjxjb2RlIHZhbHVlPVwiZTE2QVwiLz48L2NvZGluZz48L3R5cGU+PHN1YmplY3Q+PHJlZmVyZW5jZSB2YWx1ZT1cIlBhdGllbnQvNzU0NmZhNWUtNTBhYy00MWM1LTg1YzgtMzNiNjM4MjkwNzdiXCIvPjwvc3ViamVjdD48ZGF0ZSB2YWx1ZT1cIjIwMjQtMDctMDJUMTc6MDU6MjArMDI6MDBcIi8+PGF1dGhvcj48cmVmZXJlbmNlIHZhbHVlPVwiUHJhY3RpdGlvbmVyLzFlOTVmNGFiLTdmYmItNDY3Mi05ZjRhLWQzMDAyODdkNjg0YlwiLz48dHlwZSB2YWx1ZT1cIlByYWN0aXRpb25lclwiLz48L2F1dGhvcj48YXV0aG9yPjx0eXBlIHZhbHVlPVwiRGV2aWNlXCIvPjxpZGVudGlmaWVyPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL05hbWluZ1N5c3RlbS9LQlZfTlNfRk9SX1BydWVmbnVtbWVyXCIvPjx2YWx1ZSB2YWx1ZT1cIlkvNDAwLzE5MDQvMzYvMTEyXCIvPjwvaWRlbnRpZmllcj48L2F1dGhvcj48dGl0bGUgdmFsdWU9XCJlbGVrdHJvbmlzY2hlIEFyem5laW1pdHRlbHZlcm9yZG51bmdcIi8+PGN1c3RvZGlhbj48cmVmZXJlbmNlIHZhbHVlPVwiT3JnYW5pemF0aW9uL2VhOTM5NTc1LTM0NDMtNGIxZS1iOWRhLTZlMjk0ZDIwNjNjNlwiLz48L2N1c3RvZGlhbj48c2VjdGlvbj48Y29kZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0VSUF9TZWN0aW9uX1R5cGVcIi8+PGNvZGUgdmFsdWU9XCJQcmVzY3JpcHRpb25cIi8+PC9jb2Rpbmc+PC9jb2RlPjxlbnRyeT48cmVmZXJlbmNlIHZhbHVlPVwiTWVkaWNhdGlvblJlcXVlc3QvYmQ1MTk4NWEtZjhmNC00YTlkLTlhMmUtYjlhOWNlZWQ3NGMxXCIvPjwvZW50cnk+PC9zZWN0aW9uPjxzZWN0aW9uPjxjb2RlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfRVJQX1NlY3Rpb25fVHlwZVwiLz48Y29kZSB2YWx1ZT1cIkNvdmVyYWdlXCIvPjwvY29kaW5nPjwvY29kZT48ZW50cnk+PHJlZmVyZW5jZSB2YWx1ZT1cIkNvdmVyYWdlLzljMTNjM2ZiLTEyOTItNDcyNC1hYjU5LWZhYmJlYmNiNjA1Y1wiLz48L2VudHJ5Pjwvc2VjdGlvbj48L0NvbXBvc2l0aW9uPjwvcmVzb3VyY2U+PC9lbnRyeT48ZW50cnk+PGZ1bGxVcmwgdmFsdWU9XCJodHRwOi8vcHZzLnByYXhpcy5sb2NhbC9maGlyL1BhdGllbnQvNzU0NmZhNWUtNTBhYy00MWM1LTg1YzgtMzNiNjM4MjkwNzdiXCIvPjxyZXNvdXJjZT48UGF0aWVudCB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCI3NTQ2ZmE1ZS01MGFjLTQxYzUtODVjOC0zM2I2MzgyOTA3N2JcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0ZPUl9QYXRpZW50fDEuMS4wXCIvPjwvbWV0YT48aWRlbnRpZmllcj48dHlwZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwOi8vZmhpci5kZS9Db2RlU3lzdGVtL2lkZW50aWZpZXItdHlwZS1kZS1iYXNpc1wiLz48Y29kZSB2YWx1ZT1cIkdLVlwiLz48L2NvZGluZz48L3R5cGU+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL3NpZC9na3Yva3ZpZC0xMFwiLz48dmFsdWUgdmFsdWU9XCJBMDEwNjg0MDU0XCIvPjwvaWRlbnRpZmllcj48bmFtZT48dXNlIHZhbHVlPVwib2ZmaWNpYWxcIi8+PGZhbWlseSB2YWx1ZT1cIkdyYWYgw5xyYmFuXCI+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2h1bWFubmFtZS1uYW1lbnN6dXNhdHpcIj48dmFsdWVTdHJpbmcgdmFsdWU9XCJHcmFmXCIvPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2hsNy5vcmcvZmhpci9TdHJ1Y3R1cmVEZWZpbml0aW9uL2h1bWFubmFtZS1vd24tbmFtZVwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIsOccmJhblwiLz48L2V4dGVuc2lvbj48L2ZhbWlseT48Z2l2ZW4gdmFsdWU9XCJKb2hhbm4gQWxmb25zIFNpbW9uIEhlaWRlclwiLz48cHJlZml4IHZhbHVlPVwiUHJvZi4gRHIuXCI+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vaGw3Lm9yZy9maGlyL1N0cnVjdHVyZURlZmluaXRpb24vaXNvMjEwOTAtRU4tcXVhbGlmaWVyXCI+PHZhbHVlQ29kZSB2YWx1ZT1cIkFDXCIvPjwvZXh0ZW5zaW9uPjwvcHJlZml4PjwvbmFtZT48YmlydGhEYXRlIHZhbHVlPVwiMTk3OC0wNC0yN1wiLz48YWRkcmVzcz48dHlwZSB2YWx1ZT1cImJvdGhcIi8+PGxpbmUgdmFsdWU9XCJIb2xzdGVud2FsbCAzMFwiPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2hsNy5vcmcvZmhpci9TdHJ1Y3R1cmVEZWZpbml0aW9uL2lzbzIxMDkwLUFEWFAtc3RyZWV0TmFtZVwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIkhvbHN0ZW53YWxsXCIvPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2hsNy5vcmcvZmhpci9TdHJ1Y3R1cmVEZWZpbml0aW9uL2lzbzIxMDkwLUFEWFAtaG91c2VOdW1iZXJcIj48dmFsdWVTdHJpbmcgdmFsdWU9XCIzMFwiLz48L2V4dGVuc2lvbj48L2xpbmU+PGNpdHkgdmFsdWU9XCJIYW1idXJnXCIvPjxwb3N0YWxDb2RlIHZhbHVlPVwiMjAzNTVcIi8+PGNvdW50cnkgdmFsdWU9XCJEXCIvPjwvYWRkcmVzcz48L1BhdGllbnQ+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvTWVkaWNhdGlvbi9lZjdhOWNkZS01Y2ZjLTQ2YzItOWVjNi0zZjIwNTExYmFjNDNcIi8+PHJlc291cmNlPjxNZWRpY2F0aW9uIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cImVmN2E5Y2RlLTVjZmMtNDZjMi05ZWM2LTNmMjA1MTFiYWM0M1wiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRVJQX01lZGljYXRpb25fUFpOfDEuMS4wXCIvPjwvbWV0YT48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfQmFzZV9NZWRpY2F0aW9uX1R5cGVcIj48dmFsdWVDb2RlYWJsZUNvbmNlcHQ+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cDovL3Nub21lZC5pbmZvL3NjdFwiLz48dmVyc2lvbiB2YWx1ZT1cImh0dHA6Ly9zbm9tZWQuaW5mby9zY3QvOTAwMDAwMDAwMDAwMjA3MDA4L3ZlcnNpb24vMjAyMjAzMzFcIi8+PGNvZGUgdmFsdWU9XCI3NjMxNTgwMDNcIi8+PGRpc3BsYXkgdmFsdWU9XCJNZWRpY2luYWwgcHJvZHVjdCAocHJvZHVjdClcIi8+PC9jb2Rpbmc+PC92YWx1ZUNvZGVhYmxlQ29uY2VwdD48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX01lZGljYXRpb25fQ2F0ZWdvcnlcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfRVJQX01lZGljYXRpb25fQ2F0ZWdvcnlcIi8+PGNvZGUgdmFsdWU9XCIwMFwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9FWF9FUlBfTWVkaWNhdGlvbl9WYWNjaW5lXCI+PHZhbHVlQm9vbGVhbiB2YWx1ZT1cImZhbHNlXCIvPjwvZXh0ZW5zaW9uPjxjb2RlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL0NvZGVTeXN0ZW0vaWZhL3B6blwiLz48Y29kZSB2YWx1ZT1cIjAwMDI3OTUwXCIvPjwvY29kaW5nPjx0ZXh0IHZhbHVlPVwiSWJ1cHJvZmVuIEF0aWQgNjAwbWcgMTAgU1RcIi8+PC9jb2RlPjxmb3JtPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX0RBUlJFSUNIVU5HU0ZPUk1cIi8+PGNvZGUgdmFsdWU9XCJGVEFcIi8+PC9jb2Rpbmc+PC9mb3JtPjxhbW91bnQ+PG51bWVyYXRvcj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX01lZGljYXRpb25fUGFja2FnaW5nU2l6ZVwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIjFcIi8+PC9leHRlbnNpb24+PHVuaXQgdmFsdWU9XCJQYWtldFwiLz48c3lzdGVtIHZhbHVlPVwiaHR0cDovL3VuaXRzb2ZtZWFzdXJlLm9yZ1wiLz48Y29kZSB2YWx1ZT1cIntQYWNrYWdlfVwiLz48L251bWVyYXRvcj48ZGVub21pbmF0b3I+PHZhbHVlIHZhbHVlPVwiMVwiLz48L2Rlbm9taW5hdG9yPjwvYW1vdW50PjwvTWVkaWNhdGlvbj48L3Jlc291cmNlPjwvZW50cnk+PGVudHJ5PjxmdWxsVXJsIHZhbHVlPVwiaHR0cDovL3B2cy5wcmF4aXMubG9jYWwvZmhpci9NZWRpY2F0aW9uUmVxdWVzdC9iZDUxOTg1YS1mOGY0LTRhOWQtOWEyZS1iOWE5Y2VlZDc0YzFcIi8+PHJlc291cmNlPjxNZWRpY2F0aW9uUmVxdWVzdCB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCJiZDUxOTg1YS1mOGY0LTRhOWQtOWEyZS1iOWE5Y2VlZDc0YzFcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0VSUF9QcmVzY3JpcHRpb258MS4xLjBcIi8+PC9tZXRhPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9FWF9GT1JfU3RhdHVzQ29QYXltZW50XCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0ZPUl9TdGF0dXNDb1BheW1lbnRcIi8+PGNvZGUgdmFsdWU9XCIwXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9FbWVyZ2VuY3lTZXJ2aWNlc0ZlZVwiPjx2YWx1ZUJvb2xlYW4gdmFsdWU9XCJmYWxzZVwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX0JWR1wiPjx2YWx1ZUJvb2xlYW4gdmFsdWU9XCJmYWxzZVwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX011bHRpcGxlX1ByZXNjcmlwdGlvblwiPjxleHRlbnNpb24gdXJsPVwiS2VubnplaWNoZW5cIj48dmFsdWVCb29sZWFuIHZhbHVlPVwiZmFsc2VcIi8+PC9leHRlbnNpb24+PC9leHRlbnNpb24+PHN0YXR1cyB2YWx1ZT1cImFjdGl2ZVwiLz48aW50ZW50IHZhbHVlPVwib3JkZXJcIi8+PG1lZGljYXRpb25SZWZlcmVuY2U+PHJlZmVyZW5jZSB2YWx1ZT1cIk1lZGljYXRpb24vZWY3YTljZGUtNWNmYy00NmMyLTllYzYtM2YyMDUxMWJhYzQzXCIvPjwvbWVkaWNhdGlvblJlZmVyZW5jZT48c3ViamVjdD48cmVmZXJlbmNlIHZhbHVlPVwiUGF0aWVudC83NTQ2ZmE1ZS01MGFjLTQxYzUtODVjOC0zM2I2MzgyOTA3N2JcIi8+PC9zdWJqZWN0PjxhdXRob3JlZE9uIHZhbHVlPVwiMjAyNC0wNy0wMlwiLz48cmVxdWVzdGVyPjxyZWZlcmVuY2UgdmFsdWU9XCJQcmFjdGl0aW9uZXIvMWU5NWY0YWItN2ZiYi00NjcyLTlmNGEtZDMwMDI4N2Q2ODRiXCIvPjwvcmVxdWVzdGVyPjxpbnN1cmFuY2U+PHJlZmVyZW5jZSB2YWx1ZT1cIkNvdmVyYWdlLzljMTNjM2ZiLTEyOTItNDcyNC1hYjU5LWZhYmJlYmNiNjA1Y1wiLz48L2luc3VyYW5jZT48ZG9zYWdlSW5zdHJ1Y3Rpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9Eb3NhZ2VGbGFnXCI+PHZhbHVlQm9vbGVhbiB2YWx1ZT1cInRydWVcIi8+PC9leHRlbnNpb24+PHRleHQgdmFsdWU9XCIxLTEtMVwiLz48L2Rvc2FnZUluc3RydWN0aW9uPjxkaXNwZW5zZVJlcXVlc3Q+PHF1YW50aXR5Pjx2YWx1ZSB2YWx1ZT1cIjFcIi8+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly91bml0c29mbWVhc3VyZS5vcmdcIi8+PGNvZGUgdmFsdWU9XCJ7UGFja2FnZX1cIi8+PC9xdWFudGl0eT48L2Rpc3BlbnNlUmVxdWVzdD48c3Vic3RpdHV0aW9uPjxhbGxvd2VkQm9vbGVhbiB2YWx1ZT1cInRydWVcIi8+PC9zdWJzdGl0dXRpb24+PC9NZWRpY2F0aW9uUmVxdWVzdD48L3Jlc291cmNlPjwvZW50cnk+PGVudHJ5PjxmdWxsVXJsIHZhbHVlPVwiaHR0cDovL3B2cy5wcmF4aXMubG9jYWwvZmhpci9QcmFjdGl0aW9uZXIvMWU5NWY0YWItN2ZiYi00NjcyLTlmNGEtZDMwMDI4N2Q2ODRiXCIvPjxyZXNvdXJjZT48UHJhY3RpdGlvbmVyIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cIjFlOTVmNGFiLTdmYmItNDY3Mi05ZjRhLWQzMDAyODdkNjg0YlwiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRk9SX1ByYWN0aXRpb25lcnwxLjEuMFwiLz48L21ldGE+PGlkZW50aWZpZXI+PHR5cGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cDovL3Rlcm1pbm9sb2d5LmhsNy5vcmcvQ29kZVN5c3RlbS92Mi0wMjAzXCIvPjxjb2RlIHZhbHVlPVwiTEFOUlwiLz48L2NvZGluZz48L3R5cGU+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvTmFtaW5nU3lzdGVtL0tCVl9OU19CYXNlX0FOUlwiLz48dmFsdWUgdmFsdWU9XCI5OTk5OTk5OTlcIi8+PC9pZGVudGlmaWVyPjxuYW1lPjx1c2UgdmFsdWU9XCJvZmZpY2lhbFwiLz48ZmFtaWx5IHZhbHVlPVwiT2xkZW5idXJnXCI+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vaGw3Lm9yZy9maGlyL1N0cnVjdHVyZURlZmluaXRpb24vaHVtYW5uYW1lLW93bi1uYW1lXCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiT2xkZW5idXJnXCIvPjwvZXh0ZW5zaW9uPjwvZmFtaWx5PjxnaXZlbiB2YWx1ZT1cIk3Do3JpYW5uZSBHcsOkZmluXCIvPjwvbmFtZT48cXVhbGlmaWNhdGlvbj48Y29kZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0ZPUl9RdWFsaWZpY2F0aW9uX1R5cGVcIi8+PGNvZGUgdmFsdWU9XCIwMFwiLz48L2NvZGluZz48L2NvZGU+PC9xdWFsaWZpY2F0aW9uPjxxdWFsaWZpY2F0aW9uPjxjb2RlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfRk9SX0JlcnVmc2JlemVpY2hudW5nXCIvPjxjb2RlIHZhbHVlPVwiQmVydWZzYmV6ZWljaG51bmdcIi8+PC9jb2Rpbmc+PHRleHQgdmFsdWU9XCJBcnp0XCIvPjwvY29kZT48L3F1YWxpZmljYXRpb24+PC9QcmFjdGl0aW9uZXI+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvT3JnYW5pemF0aW9uL2VhOTM5NTc1LTM0NDMtNGIxZS1iOWRhLTZlMjk0ZDIwNjNjNlwiLz48cmVzb3VyY2U+PE9yZ2FuaXphdGlvbiB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCJlYTkzOTU3NS0zNDQzLTRiMWUtYjlkYS02ZTI5NGQyMDYzYzZcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0ZPUl9Pcmdhbml6YXRpb258MS4xLjBcIi8+PC9tZXRhPjxpZGVudGlmaWVyPjx0eXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly90ZXJtaW5vbG9neS5obDcub3JnL0NvZGVTeXN0ZW0vdjItMDIwM1wiLz48Y29kZSB2YWx1ZT1cIkJTTlJcIi8+PC9jb2Rpbmc+PC90eXBlPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL05hbWluZ1N5c3RlbS9LQlZfTlNfQmFzZV9CU05SXCIvPjx2YWx1ZSB2YWx1ZT1cIjk5OTk5OTk5OVwiLz48L2lkZW50aWZpZXI+PG5hbWUgdmFsdWU9XCJCYWQgQXBvdGhla2VURVNULU9OTFlcIi8+PHRlbGVjb20+PHN5c3RlbSB2YWx1ZT1cInBob25lXCIvPjx2YWx1ZSB2YWx1ZT1cIjAxNzM2MzIyNjIxXCIvPjwvdGVsZWNvbT48YWRkcmVzcz48dHlwZSB2YWx1ZT1cImJvdGhcIi8+PGxpbmUgdmFsdWU9XCJEYW56aWdlciBTdHJhw59lIDEzXCI+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vaGw3Lm9yZy9maGlyL1N0cnVjdHVyZURlZmluaXRpb24vaXNvMjEwOTAtQURYUC1zdHJlZXROYW1lXCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiRGFuemlnZXIgU3RyYcOfZVwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHA6Ly9obDcub3JnL2ZoaXIvU3RydWN0dXJlRGVmaW5pdGlvbi9pc28yMTA5MC1BRFhQLWhvdXNlTnVtYmVyXCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiMTNcIi8+PC9leHRlbnNpb24+PC9saW5lPjxjaXR5IHZhbHVlPVwiR8O2dHRpbmdlblwiLz48cG9zdGFsQ29kZSB2YWx1ZT1cIjM3MDgzXCIvPjxjb3VudHJ5IHZhbHVlPVwiRFwiLz48L2FkZHJlc3M+PC9Pcmdhbml6YXRpb24+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvQ292ZXJhZ2UvOWMxM2MzZmItMTI5Mi00NzI0LWFiNTktZmFiYmViY2I2MDVjXCIvPjxyZXNvdXJjZT48Q292ZXJhZ2UgeG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiOWMxM2MzZmItMTI5Mi00NzI0LWFiNTktZmFiYmViY2I2MDVjXCIvPjxtZXRhPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9QUl9GT1JfQ292ZXJhZ2V8MS4xLjBcIi8+PC9tZXRhPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2ZoaXIuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9na3YvYmVzb25kZXJlLXBlcnNvbmVuZ3J1cHBlXCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0tCVl9QRVJTT05FTkdSVVBQRVwiLz48Y29kZSB2YWx1ZT1cIjA4XCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2drdi9kbXAta2VubnplaWNoZW5cIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX0RNUFwiLz48Y29kZSB2YWx1ZT1cIjAwXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2drdi93b3BcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfSVRBX1dPUFwiLz48Y29kZSB2YWx1ZT1cIjAyXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2drdi92ZXJzaWNoZXJ0ZW5hcnRcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX1ZFUlNJQ0hFUlRFTlNUQVRVU1wiLz48Y29kZSB2YWx1ZT1cIjNcIi8+PC92YWx1ZUNvZGluZz48L2V4dGVuc2lvbj48c3RhdHVzIHZhbHVlPVwiYWN0aXZlXCIvPjx0eXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL0NvZGVTeXN0ZW0vdmVyc2ljaGVydW5nc2FydC1kZS1iYXNpc1wiLz48Y29kZSB2YWx1ZT1cIkdLVlwiLz48L2NvZGluZz48L3R5cGU+PGJlbmVmaWNpYXJ5PjxyZWZlcmVuY2UgdmFsdWU9XCJQYXRpZW50Lzc1NDZmYTVlLTUwYWMtNDFjNS04NWM4LTMzYjYzODI5MDc3YlwiLz48L2JlbmVmaWNpYXJ5PjxwYXlvcj48aWRlbnRpZmllcj48c3lzdGVtIHZhbHVlPVwiaHR0cDovL2ZoaXIuZGUvc2lkL2FyZ2UtaWsvaWtuclwiLz48dmFsdWUgdmFsdWU9XCIxMDgzMTA0MDBcIi8+PC9pZGVudGlmaWVyPjxkaXNwbGF5IHZhbHVlPVwiVGVzdCBHS1YtU1ZcIi8+PC9wYXlvcj48L0NvdmVyYWdlPjwvcmVzb3VyY2U+PC9lbnRyeT48L0J1bmRsZT4iLCI8QnVuZGxlIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cIjNhNmU1NTk3LWU0OTItNGFjNS1iNjU0LTkzMjE5NDg5NWNiMVwiLz48bWV0YT48bGFzdFVwZGF0ZWQgdmFsdWU9XCIyMDI0LTA3LTAyVDE3OjA1OjIwLjIyOCswMjowMFwiLz48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRVJQX0J1bmRsZXwxLjEuMFwiLz48L21ldGE+PGlkZW50aWZpZXI+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZ2VtYXRpay5kZS9maGlyL2VycC9OYW1pbmdTeXN0ZW0vR0VNX0VSUF9OU19QcmVzY3JpcHRpb25JZFwiLz48dmFsdWUgdmFsdWU9XCIxNjAuMDAwLjIyNi40MzguMDMyLjQ3XCIvPjwvaWRlbnRpZmllcj48dHlwZSB2YWx1ZT1cImRvY3VtZW50XCIvPjx0aW1lc3RhbXAgdmFsdWU9XCIyMDI0LTA3LTAyVDE3OjA1OjIwLjIyOCswMjowMFwiLz48ZW50cnk+PGZ1bGxVcmwgdmFsdWU9XCJodHRwOi8vcHZzLnByYXhpcy5sb2NhbC9maGlyL0NvbXBvc2l0aW9uLzU0NWRlNDBkLWVmMzUtNGQwMy1iOGQ3LWE2MGE1Y2Q2Y2EyZVwiLz48cmVzb3VyY2U+PENvbXBvc2l0aW9uIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cIjU0NWRlNDBkLWVmMzUtNGQwMy1iOGQ3LWE2MGE1Y2Q2Y2EyZVwiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRVJQX0NvbXBvc2l0aW9ufDEuMS4wXCIvPjwvbWV0YT48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRk9SX0xlZ2FsX2Jhc2lzXCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0tCVl9TVEFUVVNLRU5OWkVJQ0hFTlwiLz48Y29kZSB2YWx1ZT1cIjAwXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PHN0YXR1cyB2YWx1ZT1cImZpbmFsXCIvPjx0eXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX0ZPUk1VTEFSX0FSVFwiLz48Y29kZSB2YWx1ZT1cImUxNkFcIi8+PC9jb2Rpbmc+PC90eXBlPjxzdWJqZWN0PjxyZWZlcmVuY2UgdmFsdWU9XCJQYXRpZW50Lzc1NDZmYTVlLTUwYWMtNDFjNS04NWM4LTMzYjYzODI5MDc3YlwiLz48L3N1YmplY3Q+PGRhdGUgdmFsdWU9XCIyMDI0LTA3LTAyVDE3OjA1OjIwKzAyOjAwXCIvPjxhdXRob3I+PHJlZmVyZW5jZSB2YWx1ZT1cIlByYWN0aXRpb25lci8xZTk1ZjRhYi03ZmJiLTQ2NzItOWY0YS1kMzAwMjg3ZDY4NGJcIi8+PHR5cGUgdmFsdWU9XCJQcmFjdGl0aW9uZXJcIi8+PC9hdXRob3I+PGF1dGhvcj48dHlwZSB2YWx1ZT1cIkRldmljZVwiLz48aWRlbnRpZmllcj48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9OYW1pbmdTeXN0ZW0vS0JWX05TX0ZPUl9QcnVlZm51bW1lclwiLz48dmFsdWUgdmFsdWU9XCJZLzQwMC8xOTA0LzM2LzExMlwiLz48L2lkZW50aWZpZXI+PC9hdXRob3I+PHRpdGxlIHZhbHVlPVwiZWxla3Ryb25pc2NoZSBBcnpuZWltaXR0ZWx2ZXJvcmRudW5nXCIvPjxjdXN0b2RpYW4+PHJlZmVyZW5jZSB2YWx1ZT1cIk9yZ2FuaXphdGlvbi9lYTkzOTU3NS0zNDQzLTRiMWUtYjlkYS02ZTI5NGQyMDYzYzZcIi8+PC9jdXN0b2RpYW4+PHNlY3Rpb24+PGNvZGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9Db2RlU3lzdGVtL0tCVl9DU19FUlBfU2VjdGlvbl9UeXBlXCIvPjxjb2RlIHZhbHVlPVwiUHJlc2NyaXB0aW9uXCIvPjwvY29kaW5nPjwvY29kZT48ZW50cnk+PHJlZmVyZW5jZSB2YWx1ZT1cIk1lZGljYXRpb25SZXF1ZXN0L2UyODQ2YjQyLTFkYzAtNGFkYS05NjEyLTg1ZmNlZjE1YjBhMVwiLz48L2VudHJ5Pjwvc2VjdGlvbj48c2VjdGlvbj48Y29kZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0VSUF9TZWN0aW9uX1R5cGVcIi8+PGNvZGUgdmFsdWU9XCJDb3ZlcmFnZVwiLz48L2NvZGluZz48L2NvZGU+PGVudHJ5PjxyZWZlcmVuY2UgdmFsdWU9XCJDb3ZlcmFnZS85YzEzYzNmYi0xMjkyLTQ3MjQtYWI1OS1mYWJiZWJjYjYwNWNcIi8+PC9lbnRyeT48L3NlY3Rpb24+PC9Db21wb3NpdGlvbj48L3Jlc291cmNlPjwvZW50cnk+PGVudHJ5PjxmdWxsVXJsIHZhbHVlPVwiaHR0cDovL3B2cy5wcmF4aXMubG9jYWwvZmhpci9QYXRpZW50Lzc1NDZmYTVlLTUwYWMtNDFjNS04NWM4LTMzYjYzODI5MDc3YlwiLz48cmVzb3VyY2U+PFBhdGllbnQgeG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiNzU0NmZhNWUtNTBhYy00MWM1LTg1YzgtMzNiNjM4MjkwNzdiXCIvPjxtZXRhPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9QUl9GT1JfUGF0aWVudHwxLjEuMFwiLz48L21ldGE+PGlkZW50aWZpZXI+PHR5cGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cDovL2ZoaXIuZGUvQ29kZVN5c3RlbS9pZGVudGlmaWVyLXR5cGUtZGUtYmFzaXNcIi8+PGNvZGUgdmFsdWU9XCJHS1ZcIi8+PC9jb2Rpbmc+PC90eXBlPjxzeXN0ZW0gdmFsdWU9XCJodHRwOi8vZmhpci5kZS9zaWQvZ2t2L2t2aWQtMTBcIi8+PHZhbHVlIHZhbHVlPVwiQTAxMDY4NDA1NFwiLz48L2lkZW50aWZpZXI+PG5hbWU+PHVzZSB2YWx1ZT1cIm9mZmljaWFsXCIvPjxmYW1pbHkgdmFsdWU9XCJHcmFmIMOccmJhblwiPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2ZoaXIuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9odW1hbm5hbWUtbmFtZW5zenVzYXR6XCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiR3JhZlwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHA6Ly9obDcub3JnL2ZoaXIvU3RydWN0dXJlRGVmaW5pdGlvbi9odW1hbm5hbWUtb3duLW5hbWVcIj48dmFsdWVTdHJpbmcgdmFsdWU9XCLDnHJiYW5cIi8+PC9leHRlbnNpb24+PC9mYW1pbHk+PGdpdmVuIHZhbHVlPVwiSm9oYW5uIEFsZm9ucyBTaW1vbiBIZWlkZXJcIi8+PHByZWZpeCB2YWx1ZT1cIlByb2YuIERyLlwiPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2hsNy5vcmcvZmhpci9TdHJ1Y3R1cmVEZWZpbml0aW9uL2lzbzIxMDkwLUVOLXF1YWxpZmllclwiPjx2YWx1ZUNvZGUgdmFsdWU9XCJBQ1wiLz48L2V4dGVuc2lvbj48L3ByZWZpeD48L25hbWU+PGJpcnRoRGF0ZSB2YWx1ZT1cIjE5NzgtMDQtMjdcIi8+PGFkZHJlc3M+PHR5cGUgdmFsdWU9XCJib3RoXCIvPjxsaW5lIHZhbHVlPVwiSG9sc3RlbndhbGwgMzBcIj48ZXh0ZW5zaW9uIHVybD1cImh0dHA6Ly9obDcub3JnL2ZoaXIvU3RydWN0dXJlRGVmaW5pdGlvbi9pc28yMTA5MC1BRFhQLXN0cmVldE5hbWVcIj48dmFsdWVTdHJpbmcgdmFsdWU9XCJIb2xzdGVud2FsbFwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHA6Ly9obDcub3JnL2ZoaXIvU3RydWN0dXJlRGVmaW5pdGlvbi9pc28yMTA5MC1BRFhQLWhvdXNlTnVtYmVyXCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiMzBcIi8+PC9leHRlbnNpb24+PC9saW5lPjxjaXR5IHZhbHVlPVwiSGFtYnVyZ1wiLz48cG9zdGFsQ29kZSB2YWx1ZT1cIjIwMzU1XCIvPjxjb3VudHJ5IHZhbHVlPVwiRFwiLz48L2FkZHJlc3M+PC9QYXRpZW50PjwvcmVzb3VyY2U+PC9lbnRyeT48ZW50cnk+PGZ1bGxVcmwgdmFsdWU9XCJodHRwOi8vcHZzLnByYXhpcy5sb2NhbC9maGlyL01lZGljYXRpb24vZDQwMTkxZDgtZjc4Ni00ZTZhLWE4ZWMtODE4NTZiNWY2NTVkXCIvPjxyZXNvdXJjZT48TWVkaWNhdGlvbiB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCJkNDAxOTFkOC1mNzg2LTRlNmEtYThlYy04MTg1NmI1ZjY1NWRcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0VSUF9NZWRpY2F0aW9uX1BaTnwxLjEuMFwiLz48L21ldGE+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0Jhc2VfTWVkaWNhdGlvbl9UeXBlXCI+PHZhbHVlQ29kZWFibGVDb25jZXB0Pjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9zbm9tZWQuaW5mby9zY3RcIi8+PHZlcnNpb24gdmFsdWU9XCJodHRwOi8vc25vbWVkLmluZm8vc2N0LzkwMDAwMDAwMDAwMDIwNzAwOC92ZXJzaW9uLzIwMjIwMzMxXCIvPjxjb2RlIHZhbHVlPVwiNzYzMTU4MDAzXCIvPjxkaXNwbGF5IHZhbHVlPVwiTWVkaWNpbmFsIHByb2R1Y3QgKHByb2R1Y3QpXCIvPjwvY29kaW5nPjwvdmFsdWVDb2RlYWJsZUNvbmNlcHQ+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9NZWRpY2F0aW9uX0NhdGVnb3J5XCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0VSUF9NZWRpY2F0aW9uX0NhdGVnb3J5XCIvPjxjb2RlIHZhbHVlPVwiMDBcIi8+PC92YWx1ZUNvZGluZz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX01lZGljYXRpb25fVmFjY2luZVwiPjx2YWx1ZUJvb2xlYW4gdmFsdWU9XCJmYWxzZVwiLz48L2V4dGVuc2lvbj48Y29kZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwOi8vZmhpci5kZS9Db2RlU3lzdGVtL2lmYS9wem5cIi8+PGNvZGUgdmFsdWU9XCIwMDAyNzk1MFwiLz48L2NvZGluZz48dGV4dCB2YWx1ZT1cIklidXByb2ZlbiBBdGlkIDYwMG1nIDEwIFNUXCIvPjwvY29kZT48Zm9ybT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0tCVl9EQVJSRUlDSFVOR1NGT1JNXCIvPjxjb2RlIHZhbHVlPVwiRlRBXCIvPjwvY29kaW5nPjwvZm9ybT48YW1vdW50PjxudW1lcmF0b3I+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9NZWRpY2F0aW9uX1BhY2thZ2luZ1NpemVcIj48dmFsdWVTdHJpbmcgdmFsdWU9XCIxXCIvPjwvZXh0ZW5zaW9uPjx1bml0IHZhbHVlPVwiUGFrZXRcIi8+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly91bml0c29mbWVhc3VyZS5vcmdcIi8+PGNvZGUgdmFsdWU9XCJ7UGFja2FnZX1cIi8+PC9udW1lcmF0b3I+PGRlbm9taW5hdG9yPjx2YWx1ZSB2YWx1ZT1cIjFcIi8+PC9kZW5vbWluYXRvcj48L2Ftb3VudD48L01lZGljYXRpb24+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvTWVkaWNhdGlvblJlcXVlc3QvZTI4NDZiNDItMWRjMC00YWRhLTk2MTItODVmY2VmMTViMGExXCIvPjxyZXNvdXJjZT48TWVkaWNhdGlvblJlcXVlc3QgeG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiZTI4NDZiNDItMWRjMC00YWRhLTk2MTItODVmY2VmMTViMGExXCIvPjxtZXRhPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9QUl9FUlBfUHJlc2NyaXB0aW9ufDEuMS4wXCIvPjwvbWV0YT48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRk9SX1N0YXR1c0NvUGF5bWVudFwiPjx2YWx1ZUNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9Db2RlU3lzdGVtL0tCVl9DU19GT1JfU3RhdHVzQ29QYXltZW50XCIvPjxjb2RlIHZhbHVlPVwiMFwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9FWF9FUlBfRW1lcmdlbmN5U2VydmljZXNGZWVcIj48dmFsdWVCb29sZWFuIHZhbHVlPVwiZmFsc2VcIi8+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9CVkdcIj48dmFsdWVCb29sZWFuIHZhbHVlPVwiZmFsc2VcIi8+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9NdWx0aXBsZV9QcmVzY3JpcHRpb25cIj48ZXh0ZW5zaW9uIHVybD1cIktlbm56ZWljaGVuXCI+PHZhbHVlQm9vbGVhbiB2YWx1ZT1cImZhbHNlXCIvPjwvZXh0ZW5zaW9uPjwvZXh0ZW5zaW9uPjxzdGF0dXMgdmFsdWU9XCJhY3RpdmVcIi8+PGludGVudCB2YWx1ZT1cIm9yZGVyXCIvPjxtZWRpY2F0aW9uUmVmZXJlbmNlPjxyZWZlcmVuY2UgdmFsdWU9XCJNZWRpY2F0aW9uL2Q0MDE5MWQ4LWY3ODYtNGU2YS1hOGVjLTgxODU2YjVmNjU1ZFwiLz48L21lZGljYXRpb25SZWZlcmVuY2U+PHN1YmplY3Q+PHJlZmVyZW5jZSB2YWx1ZT1cIlBhdGllbnQvNzU0NmZhNWUtNTBhYy00MWM1LTg1YzgtMzNiNjM4MjkwNzdiXCIvPjwvc3ViamVjdD48YXV0aG9yZWRPbiB2YWx1ZT1cIjIwMjQtMDctMDJcIi8+PHJlcXVlc3Rlcj48cmVmZXJlbmNlIHZhbHVlPVwiUHJhY3RpdGlvbmVyLzFlOTVmNGFiLTdmYmItNDY3Mi05ZjRhLWQzMDAyODdkNjg0YlwiLz48L3JlcXVlc3Rlcj48aW5zdXJhbmNlPjxyZWZlcmVuY2UgdmFsdWU9XCJDb3ZlcmFnZS85YzEzYzNmYi0xMjkyLTQ3MjQtYWI1OS1mYWJiZWJjYjYwNWNcIi8+PC9pbnN1cmFuY2U+PGRvc2FnZUluc3RydWN0aW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9FWF9FUlBfRG9zYWdlRmxhZ1wiPjx2YWx1ZUJvb2xlYW4gdmFsdWU9XCJ0cnVlXCIvPjwvZXh0ZW5zaW9uPjx0ZXh0IHZhbHVlPVwiMS0xLTFcIi8+PC9kb3NhZ2VJbnN0cnVjdGlvbj48ZGlzcGVuc2VSZXF1ZXN0PjxxdWFudGl0eT48dmFsdWUgdmFsdWU9XCIxXCIvPjxzeXN0ZW0gdmFsdWU9XCJodHRwOi8vdW5pdHNvZm1lYXN1cmUub3JnXCIvPjxjb2RlIHZhbHVlPVwie1BhY2thZ2V9XCIvPjwvcXVhbnRpdHk+PC9kaXNwZW5zZVJlcXVlc3Q+PHN1YnN0aXR1dGlvbj48YWxsb3dlZEJvb2xlYW4gdmFsdWU9XCJ0cnVlXCIvPjwvc3Vic3RpdHV0aW9uPjwvTWVkaWNhdGlvblJlcXVlc3Q+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvUHJhY3RpdGlvbmVyLzFlOTVmNGFiLTdmYmItNDY3Mi05ZjRhLWQzMDAyODdkNjg0YlwiLz48cmVzb3VyY2U+PFByYWN0aXRpb25lciB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCIxZTk1ZjRhYi03ZmJiLTQ2NzItOWY0YS1kMzAwMjg3ZDY4NGJcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0ZPUl9QcmFjdGl0aW9uZXJ8MS4xLjBcIi8+PC9tZXRhPjxpZGVudGlmaWVyPjx0eXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly90ZXJtaW5vbG9neS5obDcub3JnL0NvZGVTeXN0ZW0vdjItMDIwM1wiLz48Y29kZSB2YWx1ZT1cIkxBTlJcIi8+PC9jb2Rpbmc+PC90eXBlPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL05hbWluZ1N5c3RlbS9LQlZfTlNfQmFzZV9BTlJcIi8+PHZhbHVlIHZhbHVlPVwiOTk5OTk5OTk5XCIvPjwvaWRlbnRpZmllcj48bmFtZT48dXNlIHZhbHVlPVwib2ZmaWNpYWxcIi8+PGZhbWlseSB2YWx1ZT1cIk9sZGVuYnVyZ1wiPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2hsNy5vcmcvZmhpci9TdHJ1Y3R1cmVEZWZpbml0aW9uL2h1bWFubmFtZS1vd24tbmFtZVwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIk9sZGVuYnVyZ1wiLz48L2V4dGVuc2lvbj48L2ZhbWlseT48Z2l2ZW4gdmFsdWU9XCJNw6NyaWFubmUgR3LDpGZpblwiLz48L25hbWU+PHF1YWxpZmljYXRpb24+PGNvZGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9Db2RlU3lzdGVtL0tCVl9DU19GT1JfUXVhbGlmaWNhdGlvbl9UeXBlXCIvPjxjb2RlIHZhbHVlPVwiMDBcIi8+PC9jb2Rpbmc+PC9jb2RlPjwvcXVhbGlmaWNhdGlvbj48cXVhbGlmaWNhdGlvbj48Y29kZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0ZPUl9CZXJ1ZnNiZXplaWNobnVuZ1wiLz48Y29kZSB2YWx1ZT1cIkJlcnVmc2JlemVpY2hudW5nXCIvPjwvY29kaW5nPjx0ZXh0IHZhbHVlPVwiQXJ6dFwiLz48L2NvZGU+PC9xdWFsaWZpY2F0aW9uPjwvUHJhY3RpdGlvbmVyPjwvcmVzb3VyY2U+PC9lbnRyeT48ZW50cnk+PGZ1bGxVcmwgdmFsdWU9XCJodHRwOi8vcHZzLnByYXhpcy5sb2NhbC9maGlyL09yZ2FuaXphdGlvbi9lYTkzOTU3NS0zNDQzLTRiMWUtYjlkYS02ZTI5NGQyMDYzYzZcIi8+PHJlc291cmNlPjxPcmdhbml6YXRpb24geG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiZWE5Mzk1NzUtMzQ0My00YjFlLWI5ZGEtNmUyOTRkMjA2M2M2XCIvPjxtZXRhPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9QUl9GT1JfT3JnYW5pemF0aW9ufDEuMS4wXCIvPjwvbWV0YT48aWRlbnRpZmllcj48dHlwZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwOi8vdGVybWlub2xvZ3kuaGw3Lm9yZy9Db2RlU3lzdGVtL3YyLTAyMDNcIi8+PGNvZGUgdmFsdWU9XCJCU05SXCIvPjwvY29kaW5nPjwvdHlwZT48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9OYW1pbmdTeXN0ZW0vS0JWX05TX0Jhc2VfQlNOUlwiLz48dmFsdWUgdmFsdWU9XCI5OTk5OTk5OTlcIi8+PC9pZGVudGlmaWVyPjxuYW1lIHZhbHVlPVwiQmFkIEFwb3RoZWtlVEVTVC1PTkxZXCIvPjx0ZWxlY29tPjxzeXN0ZW0gdmFsdWU9XCJwaG9uZVwiLz48dmFsdWUgdmFsdWU9XCIwMTczNjMyMjYyMVwiLz48L3RlbGVjb20+PGFkZHJlc3M+PHR5cGUgdmFsdWU9XCJib3RoXCIvPjxsaW5lIHZhbHVlPVwiRGFuemlnZXIgU3RyYcOfZSAxM1wiPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2hsNy5vcmcvZmhpci9TdHJ1Y3R1cmVEZWZpbml0aW9uL2lzbzIxMDkwLUFEWFAtc3RyZWV0TmFtZVwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIkRhbnppZ2VyIFN0cmHDn2VcIi8+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vaGw3Lm9yZy9maGlyL1N0cnVjdHVyZURlZmluaXRpb24vaXNvMjEwOTAtQURYUC1ob3VzZU51bWJlclwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIjEzXCIvPjwvZXh0ZW5zaW9uPjwvbGluZT48Y2l0eSB2YWx1ZT1cIkfDtnR0aW5nZW5cIi8+PHBvc3RhbENvZGUgdmFsdWU9XCIzNzA4M1wiLz48Y291bnRyeSB2YWx1ZT1cIkRcIi8+PC9hZGRyZXNzPjwvT3JnYW5pemF0aW9uPjwvcmVzb3VyY2U+PC9lbnRyeT48ZW50cnk+PGZ1bGxVcmwgdmFsdWU9XCJodHRwOi8vcHZzLnByYXhpcy5sb2NhbC9maGlyL0NvdmVyYWdlLzljMTNjM2ZiLTEyOTItNDcyNC1hYjU5LWZhYmJlYmNiNjA1Y1wiLz48cmVzb3VyY2U+PENvdmVyYWdlIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cIjljMTNjM2ZiLTEyOTItNDcyNC1hYjU5LWZhYmJlYmNiNjA1Y1wiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRk9SX0NvdmVyYWdlfDEuMS4wXCIvPjwvbWV0YT48ZXh0ZW5zaW9uIHVybD1cImh0dHA6Ly9maGlyLmRlL1N0cnVjdHVyZURlZmluaXRpb24vZ2t2L2Jlc29uZGVyZS1wZXJzb25lbmdydXBwZVwiPjx2YWx1ZUNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9Db2RlU3lzdGVtL0tCVl9DU19TRkhJUl9LQlZfUEVSU09ORU5HUlVQUEVcIi8+PGNvZGUgdmFsdWU9XCIwOFwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2ZoaXIuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9na3YvZG1wLWtlbm56ZWljaGVuXCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0tCVl9ETVBcIi8+PGNvZGUgdmFsdWU9XCIwMFwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2ZoaXIuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9na3Yvd29wXCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0lUQV9XT1BcIi8+PGNvZGUgdmFsdWU9XCIwMlwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2ZoaXIuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9na3YvdmVyc2ljaGVydGVuYXJ0XCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0tCVl9WRVJTSUNIRVJURU5TVEFUVVNcIi8+PGNvZGUgdmFsdWU9XCIzXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PHN0YXR1cyB2YWx1ZT1cImFjdGl2ZVwiLz48dHlwZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwOi8vZmhpci5kZS9Db2RlU3lzdGVtL3ZlcnNpY2hlcnVuZ3NhcnQtZGUtYmFzaXNcIi8+PGNvZGUgdmFsdWU9XCJHS1ZcIi8+PC9jb2Rpbmc+PC90eXBlPjxiZW5lZmljaWFyeT48cmVmZXJlbmNlIHZhbHVlPVwiUGF0aWVudC83NTQ2ZmE1ZS01MGFjLTQxYzUtODVjOC0zM2I2MzgyOTA3N2JcIi8+PC9iZW5lZmljaWFyeT48cGF5b3I+PGlkZW50aWZpZXI+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL3NpZC9hcmdlLWlrL2lrbnJcIi8+PHZhbHVlIHZhbHVlPVwiMTA4MzEwNDAwXCIvPjwvaWRlbnRpZmllcj48ZGlzcGxheSB2YWx1ZT1cIlRlc3QgR0tWLVNWXCIvPjwvcGF5b3I+PC9Db3ZlcmFnZT48L3Jlc291cmNlPjwvZW50cnk+PC9CdW5kbGU+IiwiPEJ1bmRsZSB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCIyODNmNjU3Mi05ODc1LTRmMTUtYTc4Yi0xYTUwZjMyODE0Y2RcIi8+PG1ldGE+PGxhc3RVcGRhdGVkIHZhbHVlPVwiMjAyNC0wNi0wNFQxMzowOToxMy44NTIrMDI6MDBcIi8+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0VSUF9CdW5kbGV8MS4xLjBcIi8+PC9tZXRhPjxpZGVudGlmaWVyPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2dlbWF0aWsuZGUvZmhpci9lcnAvTmFtaW5nU3lzdGVtL0dFTV9FUlBfTlNfUHJlc2NyaXB0aW9uSWRcIi8+PHZhbHVlIHZhbHVlPVwiMTYwLjAwMC4yMjYuMzYwLjA1NC4xN1wiLz48L2lkZW50aWZpZXI+PHR5cGUgdmFsdWU9XCJkb2N1bWVudFwiLz48dGltZXN0YW1wIHZhbHVlPVwiMjAyNC0wNi0wNFQxMzowOToxMy44NTIrMDI6MDBcIi8+PGVudHJ5PjxmdWxsVXJsIHZhbHVlPVwiaHR0cDovL3B2cy5wcmF4aXMubG9jYWwvZmhpci9Db21wb3NpdGlvbi9mODRhOTQ5Yy04NDA0LTRiNDItYTFkYS1lNTZhNWYwOGU4MTFcIi8+PHJlc291cmNlPjxDb21wb3NpdGlvbiB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCJmODRhOTQ5Yy04NDA0LTRiNDItYTFkYS1lNTZhNWYwOGU4MTFcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0VSUF9Db21wb3NpdGlvbnwxLjEuMFwiLz48L21ldGE+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0ZPUl9MZWdhbF9iYXNpc1wiPjx2YWx1ZUNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9Db2RlU3lzdGVtL0tCVl9DU19TRkhJUl9LQlZfU1RBVFVTS0VOTlpFSUNIRU5cIi8+PGNvZGUgdmFsdWU9XCIwMFwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxzdGF0dXMgdmFsdWU9XCJmaW5hbFwiLz48dHlwZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0tCVl9GT1JNVUxBUl9BUlRcIi8+PGNvZGUgdmFsdWU9XCJlMTZBXCIvPjwvY29kaW5nPjwvdHlwZT48c3ViamVjdD48cmVmZXJlbmNlIHZhbHVlPVwiUGF0aWVudC9iZDM0OGQ3MC1jZmM3LTRkNzQtYTQ2Mi02Nzc0OGM3MmNmYzVcIi8+PC9zdWJqZWN0PjxkYXRlIHZhbHVlPVwiMjAyNC0wNi0wNFQxMzowOToxMyswMjowMFwiLz48YXV0aG9yPjxyZWZlcmVuY2UgdmFsdWU9XCJQcmFjdGl0aW9uZXIvYTE2MTUxZDgtYTA3My00YjgyLTg3YTUtZmY2MGIwMmJmMDM0XCIvPjx0eXBlIHZhbHVlPVwiUHJhY3RpdGlvbmVyXCIvPjwvYXV0aG9yPjxhdXRob3I+PHR5cGUgdmFsdWU9XCJEZXZpY2VcIi8+PGlkZW50aWZpZXI+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvTmFtaW5nU3lzdGVtL0tCVl9OU19GT1JfUHJ1ZWZudW1tZXJcIi8+PHZhbHVlIHZhbHVlPVwiWS80MDAvMTkwNC8zNi8xMTJcIi8+PC9pZGVudGlmaWVyPjwvYXV0aG9yPjx0aXRsZSB2YWx1ZT1cImVsZWt0cm9uaXNjaGUgQXJ6bmVpbWl0dGVsdmVyb3JkbnVuZ1wiLz48Y3VzdG9kaWFuPjxyZWZlcmVuY2UgdmFsdWU9XCJPcmdhbml6YXRpb24vNjYxN2VlNDEtYzY0OS00Y2RjLWEzZmEtOTExNTI1YzcxZDk2XCIvPjwvY3VzdG9kaWFuPjxzZWN0aW9uPjxjb2RlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfRVJQX1NlY3Rpb25fVHlwZVwiLz48Y29kZSB2YWx1ZT1cIlByZXNjcmlwdGlvblwiLz48L2NvZGluZz48L2NvZGU+PGVudHJ5PjxyZWZlcmVuY2UgdmFsdWU9XCJNZWRpY2F0aW9uUmVxdWVzdC84NGIwNGU1Zi1lZTg0LTQ0NjUtODRlNi03NjExZjU1MThlNmFcIi8+PC9lbnRyeT48L3NlY3Rpb24+PHNlY3Rpb24+PGNvZGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9Db2RlU3lzdGVtL0tCVl9DU19FUlBfU2VjdGlvbl9UeXBlXCIvPjxjb2RlIHZhbHVlPVwiQ292ZXJhZ2VcIi8+PC9jb2Rpbmc+PC9jb2RlPjxlbnRyeT48cmVmZXJlbmNlIHZhbHVlPVwiQ292ZXJhZ2UvZjBkNWFlYWYtMzI3Yi00MDZkLTg4MjYtMjhjNTgzMjdiMzczXCIvPjwvZW50cnk+PC9zZWN0aW9uPjwvQ29tcG9zaXRpb24+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvUGF0aWVudC9iZDM0OGQ3MC1jZmM3LTRkNzQtYTQ2Mi02Nzc0OGM3MmNmYzVcIi8+PHJlc291cmNlPjxQYXRpZW50IHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cImJkMzQ4ZDcwLWNmYzctNGQ3NC1hNDYyLTY3NzQ4YzcyY2ZjNVwiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRk9SX1BhdGllbnR8MS4xLjBcIi8+PC9tZXRhPjxpZGVudGlmaWVyPjx0eXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL0NvZGVTeXN0ZW0vaWRlbnRpZmllci10eXBlLWRlLWJhc2lzXCIvPjxjb2RlIHZhbHVlPVwiR0tWXCIvPjwvY29kaW5nPjwvdHlwZT48c3lzdGVtIHZhbHVlPVwiaHR0cDovL2ZoaXIuZGUvc2lkL2drdi9rdmlkLTEwXCIvPjx2YWx1ZSB2YWx1ZT1cIkEwMTA2ODQwNTRcIi8+PC9pZGVudGlmaWVyPjxuYW1lPjx1c2UgdmFsdWU9XCJvZmZpY2lhbFwiLz48ZmFtaWx5IHZhbHVlPVwiR3LDpGZpbiBBbmdlcm3DpG5uXCI+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2h1bWFubmFtZS1uYW1lbnN6dXNhdHpcIj48dmFsdWVTdHJpbmcgdmFsdWU9XCJHcsOkZmluXCIvPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2hsNy5vcmcvZmhpci9TdHJ1Y3R1cmVEZWZpbml0aW9uL2h1bWFubmFtZS1vd24tbmFtZVwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIkFuZ2VybcOkbm5cIi8+PC9leHRlbnNpb24+PC9mYW1pbHk+PGdpdmVuIHZhbHVlPVwiRWxpc2FiZXRoIFNvcGhpZSBBZGVsaGVpZCBBbm5lbWFyaWVcIi8+PC9uYW1lPjxiaXJ0aERhdGUgdmFsdWU9XCIxOTk2LTEwLTA5XCIvPjxhZGRyZXNzPjx0eXBlIHZhbHVlPVwiYm90aFwiLz48bGluZSB2YWx1ZT1cIkxlbXNhaGxlciBMYW5kc3RyLiAxMThcIj48ZXh0ZW5zaW9uIHVybD1cImh0dHA6Ly9obDcub3JnL2ZoaXIvU3RydWN0dXJlRGVmaW5pdGlvbi9pc28yMTA5MC1BRFhQLXN0cmVldE5hbWVcIj48dmFsdWVTdHJpbmcgdmFsdWU9XCJMZW1zYWhsZXIgTGFuZHN0ci5cIi8+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vaGw3Lm9yZy9maGlyL1N0cnVjdHVyZURlZmluaXRpb24vaXNvMjEwOTAtQURYUC1ob3VzZU51bWJlclwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIjExOFwiLz48L2V4dGVuc2lvbj48L2xpbmU+PGNpdHkgdmFsdWU9XCJIYW1idXJnXCIvPjxwb3N0YWxDb2RlIHZhbHVlPVwiMjIzOTdcIi8+PGNvdW50cnkgdmFsdWU9XCJEXCIvPjwvYWRkcmVzcz48L1BhdGllbnQ+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvTWVkaWNhdGlvbi83M2E1MTM0OS1kYWQ4LTRkOGItYmY4MS04NjllMjM3M2JlMjZcIi8+PHJlc291cmNlPjxNZWRpY2F0aW9uIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cIjczYTUxMzQ5LWRhZDgtNGQ4Yi1iZjgxLTg2OWUyMzczYmUyNlwiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRVJQX01lZGljYXRpb25fUFpOfDEuMS4wXCIvPjwvbWV0YT48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfQmFzZV9NZWRpY2F0aW9uX1R5cGVcIj48dmFsdWVDb2RlYWJsZUNvbmNlcHQ+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cDovL3Nub21lZC5pbmZvL3NjdFwiLz48dmVyc2lvbiB2YWx1ZT1cImh0dHA6Ly9zbm9tZWQuaW5mby9zY3QvOTAwMDAwMDAwMDAwMjA3MDA4L3ZlcnNpb24vMjAyMjAzMzFcIi8+PGNvZGUgdmFsdWU9XCI3NjMxNTgwMDNcIi8+PGRpc3BsYXkgdmFsdWU9XCJNZWRpY2luYWwgcHJvZHVjdCAocHJvZHVjdClcIi8+PC9jb2Rpbmc+PC92YWx1ZUNvZGVhYmxlQ29uY2VwdD48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX01lZGljYXRpb25fQ2F0ZWdvcnlcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfRVJQX01lZGljYXRpb25fQ2F0ZWdvcnlcIi8+PGNvZGUgdmFsdWU9XCIwMFwiLz48L3ZhbHVlQ29kaW5nPjwvZXh0ZW5zaW9uPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9FWF9FUlBfTWVkaWNhdGlvbl9WYWNjaW5lXCI+PHZhbHVlQm9vbGVhbiB2YWx1ZT1cImZhbHNlXCIvPjwvZXh0ZW5zaW9uPjxjb2RlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL0NvZGVTeXN0ZW0vaWZhL3B6blwiLz48Y29kZSB2YWx1ZT1cIjAwMDI3OTUwXCIvPjwvY29kaW5nPjx0ZXh0IHZhbHVlPVwiSWJ1cHJvZmVuIEF0aWQgNjAwbWcgMTAgU1RcIi8+PC9jb2RlPjxmb3JtPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX0RBUlJFSUNIVU5HU0ZPUk1cIi8+PGNvZGUgdmFsdWU9XCJGVEFcIi8+PC9jb2Rpbmc+PC9mb3JtPjxhbW91bnQ+PG51bWVyYXRvcj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX01lZGljYXRpb25fUGFja2FnaW5nU2l6ZVwiPjx2YWx1ZVN0cmluZyB2YWx1ZT1cIjFcIi8+PC9leHRlbnNpb24+PHVuaXQgdmFsdWU9XCJQYWtldFwiLz48c3lzdGVtIHZhbHVlPVwiaHR0cDovL3VuaXRzb2ZtZWFzdXJlLm9yZ1wiLz48Y29kZSB2YWx1ZT1cIntQYWNrYWdlfVwiLz48L251bWVyYXRvcj48ZGVub21pbmF0b3I+PHZhbHVlIHZhbHVlPVwiMVwiLz48L2Rlbm9taW5hdG9yPjwvYW1vdW50PjwvTWVkaWNhdGlvbj48L3Jlc291cmNlPjwvZW50cnk+PGVudHJ5PjxmdWxsVXJsIHZhbHVlPVwiaHR0cDovL3B2cy5wcmF4aXMubG9jYWwvZmhpci9NZWRpY2F0aW9uUmVxdWVzdC84NGIwNGU1Zi1lZTg0LTQ0NjUtODRlNi03NjExZjU1MThlNmFcIi8+PHJlc291cmNlPjxNZWRpY2F0aW9uUmVxdWVzdCB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCI4NGIwNGU1Zi1lZTg0LTQ0NjUtODRlNi03NjExZjU1MThlNmFcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0VSUF9QcmVzY3JpcHRpb258MS4xLjBcIi8+PC9tZXRhPjxleHRlbnNpb24gdXJsPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9FWF9GT1JfU3RhdHVzQ29QYXltZW50XCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0ZPUl9TdGF0dXNDb1BheW1lbnRcIi8+PGNvZGUgdmFsdWU9XCIwXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9FbWVyZ2VuY3lTZXJ2aWNlc0ZlZVwiPjx2YWx1ZUJvb2xlYW4gdmFsdWU9XCJmYWxzZVwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX0JWR1wiPjx2YWx1ZUJvb2xlYW4gdmFsdWU9XCJmYWxzZVwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfRVhfRVJQX011bHRpcGxlX1ByZXNjcmlwdGlvblwiPjxleHRlbnNpb24gdXJsPVwiS2VubnplaWNoZW5cIj48dmFsdWVCb29sZWFuIHZhbHVlPVwiZmFsc2VcIi8+PC9leHRlbnNpb24+PC9leHRlbnNpb24+PHN0YXR1cyB2YWx1ZT1cImFjdGl2ZVwiLz48aW50ZW50IHZhbHVlPVwib3JkZXJcIi8+PG1lZGljYXRpb25SZWZlcmVuY2U+PHJlZmVyZW5jZSB2YWx1ZT1cIk1lZGljYXRpb24vNzNhNTEzNDktZGFkOC00ZDhiLWJmODEtODY5ZTIzNzNiZTI2XCIvPjwvbWVkaWNhdGlvblJlZmVyZW5jZT48c3ViamVjdD48cmVmZXJlbmNlIHZhbHVlPVwiUGF0aWVudC9iZDM0OGQ3MC1jZmM3LTRkNzQtYTQ2Mi02Nzc0OGM3MmNmYzVcIi8+PC9zdWJqZWN0PjxhdXRob3JlZE9uIHZhbHVlPVwiMjAyNC0wNi0wNFwiLz48cmVxdWVzdGVyPjxyZWZlcmVuY2UgdmFsdWU9XCJQcmFjdGl0aW9uZXIvYTE2MTUxZDgtYTA3My00YjgyLTg3YTUtZmY2MGIwMmJmMDM0XCIvPjwvcmVxdWVzdGVyPjxpbnN1cmFuY2U+PHJlZmVyZW5jZSB2YWx1ZT1cIkNvdmVyYWdlL2YwZDVhZWFmLTMyN2ItNDA2ZC04ODI2LTI4YzU4MzI3YjM3M1wiLz48L2luc3VyYW5jZT48ZG9zYWdlSW5zdHJ1Y3Rpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX0VYX0VSUF9Eb3NhZ2VGbGFnXCI+PHZhbHVlQm9vbGVhbiB2YWx1ZT1cInRydWVcIi8+PC9leHRlbnNpb24+PHRleHQgdmFsdWU9XCIxLTEtMVwiLz48L2Rvc2FnZUluc3RydWN0aW9uPjxkaXNwZW5zZVJlcXVlc3Q+PHF1YW50aXR5Pjx2YWx1ZSB2YWx1ZT1cIjFcIi8+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly91bml0c29mbWVhc3VyZS5vcmdcIi8+PGNvZGUgdmFsdWU9XCJ7UGFja2FnZX1cIi8+PC9xdWFudGl0eT48L2Rpc3BlbnNlUmVxdWVzdD48c3Vic3RpdHV0aW9uPjxhbGxvd2VkQm9vbGVhbiB2YWx1ZT1cInRydWVcIi8+PC9zdWJzdGl0dXRpb24+PC9NZWRpY2F0aW9uUmVxdWVzdD48L3Jlc291cmNlPjwvZW50cnk+PGVudHJ5PjxmdWxsVXJsIHZhbHVlPVwiaHR0cDovL3B2cy5wcmF4aXMubG9jYWwvZmhpci9QcmFjdGl0aW9uZXIvYTE2MTUxZDgtYTA3My00YjgyLTg3YTUtZmY2MGIwMmJmMDM0XCIvPjxyZXNvdXJjZT48UHJhY3RpdGlvbmVyIHhtbG5zPVwiaHR0cDovL2hsNy5vcmcvZmhpclwiPjxpZCB2YWx1ZT1cImExNjE1MWQ4LWEwNzMtNGI4Mi04N2E1LWZmNjBiMDJiZjAzNFwiLz48bWV0YT48cHJvZmlsZSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9LQlZfUFJfRk9SX1ByYWN0aXRpb25lcnwxLjEuMFwiLz48L21ldGE+PGlkZW50aWZpZXI+PHR5cGU+PGNvZGluZz48c3lzdGVtIHZhbHVlPVwiaHR0cDovL3Rlcm1pbm9sb2d5LmhsNy5vcmcvQ29kZVN5c3RlbS92Mi0wMjAzXCIvPjxjb2RlIHZhbHVlPVwiTEFOUlwiLz48L2NvZGluZz48L3R5cGU+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvTmFtaW5nU3lzdGVtL0tCVl9OU19CYXNlX0FOUlwiLz48dmFsdWUgdmFsdWU9XCI5OTk5OTk5OTlcIi8+PC9pZGVudGlmaWVyPjxuYW1lPjx1c2UgdmFsdWU9XCJvZmZpY2lhbFwiLz48ZmFtaWx5IHZhbHVlPVwiT2xkZW5idXJnXCI+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vaGw3Lm9yZy9maGlyL1N0cnVjdHVyZURlZmluaXRpb24vaHVtYW5uYW1lLW93bi1uYW1lXCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiT2xkZW5idXJnXCIvPjwvZXh0ZW5zaW9uPjwvZmFtaWx5PjxnaXZlbiB2YWx1ZT1cIk3Do3JpYW5uZSBHcsOkZmluXCIvPjwvbmFtZT48cXVhbGlmaWNhdGlvbj48Y29kZT48Y29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX0ZPUl9RdWFsaWZpY2F0aW9uX1R5cGVcIi8+PGNvZGUgdmFsdWU9XCIwMFwiLz48L2NvZGluZz48L2NvZGU+PC9xdWFsaWZpY2F0aW9uPjxxdWFsaWZpY2F0aW9uPjxjb2RlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfRk9SX0JlcnVmc2JlemVpY2hudW5nXCIvPjxjb2RlIHZhbHVlPVwiQmVydWZzYmV6ZWljaG51bmdcIi8+PC9jb2Rpbmc+PHRleHQgdmFsdWU9XCJBcnp0XCIvPjwvY29kZT48L3F1YWxpZmljYXRpb24+PC9QcmFjdGl0aW9uZXI+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvT3JnYW5pemF0aW9uLzY2MTdlZTQxLWM2NDktNGNkYy1hM2ZhLTkxMTUyNWM3MWQ5NlwiLz48cmVzb3VyY2U+PE9yZ2FuaXphdGlvbiB4bWxucz1cImh0dHA6Ly9obDcub3JnL2ZoaXJcIj48aWQgdmFsdWU9XCI2NjE3ZWU0MS1jNjQ5LTRjZGMtYTNmYS05MTE1MjVjNzFkOTZcIi8+PG1ldGE+PHByb2ZpbGUgdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL1N0cnVjdHVyZURlZmluaXRpb24vS0JWX1BSX0ZPUl9Pcmdhbml6YXRpb258MS4xLjBcIi8+PC9tZXRhPjxpZGVudGlmaWVyPjx0eXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly90ZXJtaW5vbG9neS5obDcub3JnL0NvZGVTeXN0ZW0vdjItMDIwM1wiLz48Y29kZSB2YWx1ZT1cIkJTTlJcIi8+PC9jb2Rpbmc+PC90eXBlPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL05hbWluZ1N5c3RlbS9LQlZfTlNfQmFzZV9CU05SXCIvPjx2YWx1ZSB2YWx1ZT1cIjk5OTk5OTk5OVwiLz48L2lkZW50aWZpZXI+PG5hbWUgdmFsdWU9XCJCYWQgQXBvdGhla2VURVNULU9OTFlcIi8+PHRlbGVjb20+PHN5c3RlbSB2YWx1ZT1cInBob25lXCIvPjx2YWx1ZSB2YWx1ZT1cIjAxNzM2MzIyNjIxXCIvPjwvdGVsZWNvbT48YWRkcmVzcz48dHlwZSB2YWx1ZT1cImJvdGhcIi8+PGxpbmUgdmFsdWU9XCJEYW56aWdlciBTdHJhw59lIDEzXCI+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vaGw3Lm9yZy9maGlyL1N0cnVjdHVyZURlZmluaXRpb24vaXNvMjEwOTAtQURYUC1zdHJlZXROYW1lXCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiRGFuemlnZXIgU3RyYcOfZVwiLz48L2V4dGVuc2lvbj48ZXh0ZW5zaW9uIHVybD1cImh0dHA6Ly9obDcub3JnL2ZoaXIvU3RydWN0dXJlRGVmaW5pdGlvbi9pc28yMTA5MC1BRFhQLWhvdXNlTnVtYmVyXCI+PHZhbHVlU3RyaW5nIHZhbHVlPVwiMTNcIi8+PC9leHRlbnNpb24+PC9saW5lPjxjaXR5IHZhbHVlPVwiR8O2dHRpbmdlblwiLz48cG9zdGFsQ29kZSB2YWx1ZT1cIjM3MDgzXCIvPjxjb3VudHJ5IHZhbHVlPVwiRFwiLz48L2FkZHJlc3M+PC9Pcmdhbml6YXRpb24+PC9yZXNvdXJjZT48L2VudHJ5PjxlbnRyeT48ZnVsbFVybCB2YWx1ZT1cImh0dHA6Ly9wdnMucHJheGlzLmxvY2FsL2ZoaXIvQ292ZXJhZ2UvZjBkNWFlYWYtMzI3Yi00MDZkLTg4MjYtMjhjNTgzMjdiMzczXCIvPjxyZXNvdXJjZT48Q292ZXJhZ2UgeG1sbnM9XCJodHRwOi8vaGw3Lm9yZy9maGlyXCI+PGlkIHZhbHVlPVwiZjBkNWFlYWYtMzI3Yi00MDZkLTg4MjYtMjhjNTgzMjdiMzczXCIvPjxtZXRhPjxwcm9maWxlIHZhbHVlPVwiaHR0cHM6Ly9maGlyLmtidi5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL0tCVl9QUl9GT1JfQ292ZXJhZ2V8MS4xLjBcIi8+PC9tZXRhPjxleHRlbnNpb24gdXJsPVwiaHR0cDovL2ZoaXIuZGUvU3RydWN0dXJlRGVmaW5pdGlvbi9na3YvYmVzb25kZXJlLXBlcnNvbmVuZ3J1cHBlXCI+PHZhbHVlQ29kaW5nPjxzeXN0ZW0gdmFsdWU9XCJodHRwczovL2ZoaXIua2J2LmRlL0NvZGVTeXN0ZW0vS0JWX0NTX1NGSElSX0tCVl9QRVJTT05FTkdSVVBQRVwiLz48Y29kZSB2YWx1ZT1cIjAwXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2drdi9kbXAta2VubnplaWNoZW5cIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX0RNUFwiLz48Y29kZSB2YWx1ZT1cIjAwXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2drdi93b3BcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfSVRBX1dPUFwiLz48Y29kZSB2YWx1ZT1cIjAyXCIvPjwvdmFsdWVDb2Rpbmc+PC9leHRlbnNpb24+PGV4dGVuc2lvbiB1cmw9XCJodHRwOi8vZmhpci5kZS9TdHJ1Y3R1cmVEZWZpbml0aW9uL2drdi92ZXJzaWNoZXJ0ZW5hcnRcIj48dmFsdWVDb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHBzOi8vZmhpci5rYnYuZGUvQ29kZVN5c3RlbS9LQlZfQ1NfU0ZISVJfS0JWX1ZFUlNJQ0hFUlRFTlNUQVRVU1wiLz48Y29kZSB2YWx1ZT1cIjVcIi8+PC92YWx1ZUNvZGluZz48L2V4dGVuc2lvbj48c3RhdHVzIHZhbHVlPVwiYWN0aXZlXCIvPjx0eXBlPjxjb2Rpbmc+PHN5c3RlbSB2YWx1ZT1cImh0dHA6Ly9maGlyLmRlL0NvZGVTeXN0ZW0vdmVyc2ljaGVydW5nc2FydC1kZS1iYXNpc1wiLz48Y29kZSB2YWx1ZT1cIkdLVlwiLz48L2NvZGluZz48L3R5cGU+PGJlbmVmaWNpYXJ5PjxyZWZlcmVuY2UgdmFsdWU9XCJQYXRpZW50L2JkMzQ4ZDcwLWNmYzctNGQ3NC1hNDYyLTY3NzQ4YzcyY2ZjNVwiLz48L2JlbmVmaWNpYXJ5PjxwYXlvcj48aWRlbnRpZmllcj48c3lzdGVtIHZhbHVlPVwiaHR0cDovL2ZoaXIuZGUvc2lkL2FyZ2UtaWsvaWtuclwiLz48dmFsdWUgdmFsdWU9XCIxMDgzMTA0MDBcIi8+PC9pZGVudGlmaWVyPjxkaXNwbGF5IHZhbHVlPVwiVGVzdCBHS1YtU1ZcIi8+PC9wYXlvcj48L0NvdmVyYWdlPjwvcmVzb3VyY2U+PC9lbnRyeT48L0J1bmRsZT4iXX0="
    },
    null,
    "88066610-e4a5-457d-930e-9b89807d0b0d"
]
```

#### Decoded base64 payload

```
{
    "slotId": 2,
    "ctId": "e7a8a095-1613-4bff-a714-212b72adfdad",
    "bundles": [
        "<Bundle xmlns=\"http://hl7.org/fhir\">
        <id value=\"3a6e5597-e492-4ac5-b654-932194895cb1\"/>
        <meta>
            <lastUpdated value=\"2024-07-02T17:05:20.228+02:00\"/>
            <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Bundle|1.1.0\"/>
        </meta>
        <identifier>
            <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId\"/>
            <value value=\"160.000.226.438.033.44\"/>
        </identifier>
        <type value=\"document\"/>
        <timestamp value=\"2024-07-02T17:05:20.228+02:00\"/>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Composition/545de40d-ef35-4d03-b8d7-a60a5cd6ca2e\"/>
            <resource>
                <Composition
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"545de40d-ef35-4d03-b8d7-a60a5cd6ca2e\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Composition|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_FOR_Legal_basis\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_STATUSKENNZEICHEN\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <status value=\"final\"/>
                    <type>
                        <coding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_FORMULAR_ART\"/>
                            <code value=\"e16A\"/>
                        </coding>
                    </type>
                    <subject>
                        <reference value=\"Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    </subject>
                    <date value=\"2024-07-02T17:05:20+02:00\"/>
                    <author>
                        <reference value=\"Practitioner/1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
                        <type value=\"Practitioner\"/>
                    </author>
                    <author>
                        <type value=\"Device\"/>
                        <identifier>
                            <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_FOR_Pruefnummer\"/>
                            <value value=\"Y/400/1904/36/112\"/>
                        </identifier>
                    </author>
                    <title value=\"elektronische Arzneimittelverordnung\"/>
                    <custodian>
                        <reference value=\"Organization/ea939575-3443-4b1e-b9da-6e294d2063c6\"/>
                    </custodian>
                    <section>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Section_Type\"/>
                                <code value=\"Prescription\"/>
                            </coding>
                        </code>
                        <entry>
                            <reference value=\"MedicationRequest/bd51985a-f8f4-4a9d-9a2e-b9a9ceed74c1\"/>
                        </entry>
                    </section>
                    <section>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Section_Type\"/>
                                <code value=\"Coverage\"/>
                            </coding>
                        </code>
                        <entry>
                            <reference value=\"Coverage/9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
                        </entry>
                    </section>
                </Composition>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
            <resource>
                <Patient
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Patient|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://fhir.de/CodeSystem/identifier-type-de-basis\"/>
                                <code value=\"GKV\"/>
                            </coding>
                        </type>
                        <system value=\"http://fhir.de/sid/gkv/kvid-10\"/>
                        <value value=\"A010684054\"/>
                    </identifier>
                    <name>
                        <use value=\"official\"/>
                        <family value=\"Graf Ürban\">
                            <extension url=\"http://fhir.de/StructureDefinition/humanname-namenszusatz\">
                                <valueString value=\"Graf\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/humanname-own-name\">
                                <valueString value=\"Ürban\"/>
                            </extension>
                        </family>
                        <given value=\"Johann Alfons Simon Heider\"/>
                        <prefix value=\"Prof. Dr.\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-EN-qualifier\">
                                <valueCode value=\"AC\"/>
                            </extension>
                        </prefix>
                    </name>
                    <birthDate value=\"1978-04-27\"/>
                    <address>
                        <type value=\"both\"/>
                        <line value=\"Holstenwall 30\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-streetName\">
                                <valueString value=\"Holstenwall\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-houseNumber\">
                                <valueString value=\"30\"/>
                            </extension>
                        </line>
                        <city value=\"Hamburg\"/>
                        <postalCode value=\"20355\"/>
                        <country value=\"D\"/>
                    </address>
                </Patient>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Medication/ef7a9cde-5cfc-46c2-9ec6-3f20511bac43\"/>
            <resource>
                <Medication
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"ef7a9cde-5cfc-46c2-9ec6-3f20511bac43\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Medication_PZN|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_Base_Medication_Type\">
                        <valueCodeableConcept>
                            <coding>
                                <system value=\"http://snomed.info/sct\"/>
                                <version value=\"http://snomed.info/sct/900000000000207008/version/20220331\"/>
                                <code value=\"763158003\"/>
                                <display value=\"Medicinal product (product)\"/>
                            </coding>
                        </valueCodeableConcept>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_Category\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Medication_Category\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_Vaccine\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <code>
                        <coding>
                            <system value=\"http://fhir.de/CodeSystem/ifa/pzn\"/>
                            <code value=\"00027950\"/>
                        </coding>
                        <text value=\"Ibuprofen Atid 600mg 10 ST\"/>
                    </code>
                    <form>
                        <coding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_DARREICHUNGSFORM\"/>
                            <code value=\"FTA\"/>
                        </coding>
                    </form>
                    <amount>
                        <numerator>
                            <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_PackagingSize\">
                                <valueString value=\"1\"/>
                            </extension>
                            <unit value=\"Paket\"/>
                            <system value=\"http://unitsofmeasure.org\"/>
                            <code value=\"{Package}\"/>
                        </numerator>
                        <denominator>
                            <value value=\"1\"/>
                        </denominator>
                    </amount>
                </Medication>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/MedicationRequest/bd51985a-f8f4-4a9d-9a2e-b9a9ceed74c1\"/>
            <resource>
                <MedicationRequest
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"bd51985a-f8f4-4a9d-9a2e-b9a9ceed74c1\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Prescription|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_FOR_StatusCoPayment\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_StatusCoPayment\"/>
                            <code value=\"0\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_EmergencyServicesFee\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_BVG\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Multiple_Prescription\">
                        <extension url=\"Kennzeichen\">
                            <valueBoolean value=\"false\"/>
                        </extension>
                    </extension>
                    <status value=\"active\"/>
                    <intent value=\"order\"/>
                    <medicationReference>
                        <reference value=\"Medication/ef7a9cde-5cfc-46c2-9ec6-3f20511bac43\"/>
                    </medicationReference>
                    <subject>
                        <reference value=\"Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    </subject>
                    <authoredOn value=\"2024-07-02\"/>
                    <requester>
                        <reference value=\"Practitioner/1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
                    </requester>
                    <insurance>
                        <reference value=\"Coverage/9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
                    </insurance>
                    <dosageInstruction>
                        <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_DosageFlag\">
                            <valueBoolean value=\"true\"/>
                        </extension>
                        <text value=\"1-1-1\"/>
                    </dosageInstruction>
                    <dispenseRequest>
                        <quantity>
                            <value value=\"1\"/>
                            <system value=\"http://unitsofmeasure.org\"/>
                            <code value=\"{Package}\"/>
                        </quantity>
                    </dispenseRequest>
                    <substitution>
                        <allowedBoolean value=\"true\"/>
                    </substitution>
                </MedicationRequest>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Practitioner/1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
            <resource>
                <Practitioner
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Practitioner|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://terminology.hl7.org/CodeSystem/v2-0203\"/>
                                <code value=\"LANR\"/>
                            </coding>
                        </type>
                        <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_Base_ANR\"/>
                        <value value=\"999999999\"/>
                    </identifier>
                    <name>
                        <use value=\"official\"/>
                        <family value=\"Oldenburg\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/humanname-own-name\">
                                <valueString value=\"Oldenburg\"/>
                            </extension>
                        </family>
                        <given value=\"Mãrianne Gräfin\"/>
                    </name>
                    <qualification>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_Qualification_Type\"/>
                                <code value=\"00\"/>
                            </coding>
                        </code>
                    </qualification>
                    <qualification>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_Berufsbezeichnung\"/>
                                <code value=\"Berufsbezeichnung\"/>
                            </coding>
                            <text value=\"Arzt\"/>
                        </code>
                    </qualification>
                </Practitioner>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Organization/ea939575-3443-4b1e-b9da-6e294d2063c6\"/>
            <resource>
                <Organization
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"ea939575-3443-4b1e-b9da-6e294d2063c6\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Organization|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://terminology.hl7.org/CodeSystem/v2-0203\"/>
                                <code value=\"BSNR\"/>
                            </coding>
                        </type>
                        <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_Base_BSNR\"/>
                        <value value=\"999999999\"/>
                    </identifier>
                    <name value=\"Bad ApothekeTEST-ONLY\"/>
                    <telecom>
                        <system value=\"phone\"/>
                        <value value=\"01736322621\"/>
                    </telecom>
                    <address>
                        <type value=\"both\"/>
                        <line value=\"Danziger Straße 13\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-streetName\">
                                <valueString value=\"Danziger Straße\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-houseNumber\">
                                <valueString value=\"13\"/>
                            </extension>
                        </line>
                        <city value=\"Göttingen\"/>
                        <postalCode value=\"37083\"/>
                        <country value=\"D\"/>
                    </address>
                </Organization>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Coverage/9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
            <resource>
                <Coverage
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Coverage|1.1.0\"/>
                    </meta>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/besondere-personengruppe\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_PERSONENGRUPPE\"/>
                            <code value=\"08\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/dmp-kennzeichen\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_DMP\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/wop\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_ITA_WOP\"/>
                            <code value=\"02\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/versichertenart\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_VERSICHERTENSTATUS\"/>
                            <code value=\"3\"/>
                        </valueCoding>
                    </extension>
                    <status value=\"active\"/>
                    <type>
                        <coding>
                            <system value=\"http://fhir.de/CodeSystem/versicherungsart-de-basis\"/>
                            <code value=\"GKV\"/>
                        </coding>
                    </type>
                    <beneficiary>
                        <reference value=\"Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    </beneficiary>
                    <payor>
                        <identifier>
                            <system value=\"http://fhir.de/sid/arge-ik/iknr\"/>
                            <value value=\"108310400\"/>
                        </identifier>
                        <display value=\"Test GKV-SV\"/>
                    </payor>
                </Coverage>
            </resource>
        </entry>
    </Bundle>",
        "
    <Bundle
        xmlns=\"http://hl7.org/fhir\">
        <id value=\"3a6e5597-e492-4ac5-b654-932194895cb1\"/>
        <meta>
            <lastUpdated value=\"2024-07-02T17:05:20.228+02:00\"/>
            <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Bundle|1.1.0\"/>
        </meta>
        <identifier>
            <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId\"/>
            <value value=\"160.000.226.438.032.47\"/>
        </identifier>
        <type value=\"document\"/>
        <timestamp value=\"2024-07-02T17:05:20.228+02:00\"/>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Composition/545de40d-ef35-4d03-b8d7-a60a5cd6ca2e\"/>
            <resource>
                <Composition
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"545de40d-ef35-4d03-b8d7-a60a5cd6ca2e\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Composition|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_FOR_Legal_basis\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_STATUSKENNZEICHEN\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <status value=\"final\"/>
                    <type>
                        <coding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_FORMULAR_ART\"/>
                            <code value=\"e16A\"/>
                        </coding>
                    </type>
                    <subject>
                        <reference value=\"Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    </subject>
                    <date value=\"2024-07-02T17:05:20+02:00\"/>
                    <author>
                        <reference value=\"Practitioner/1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
                        <type value=\"Practitioner\"/>
                    </author>
                    <author>
                        <type value=\"Device\"/>
                        <identifier>
                            <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_FOR_Pruefnummer\"/>
                            <value value=\"Y/400/1904/36/112\"/>
                        </identifier>
                    </author>
                    <title value=\"elektronische Arzneimittelverordnung\"/>
                    <custodian>
                        <reference value=\"Organization/ea939575-3443-4b1e-b9da-6e294d2063c6\"/>
                    </custodian>
                    <section>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Section_Type\"/>
                                <code value=\"Prescription\"/>
                            </coding>
                        </code>
                        <entry>
                            <reference value=\"MedicationRequest/e2846b42-1dc0-4ada-9612-85fcef15b0a1\"/>
                        </entry>
                    </section>
                    <section>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Section_Type\"/>
                                <code value=\"Coverage\"/>
                            </coding>
                        </code>
                        <entry>
                            <reference value=\"Coverage/9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
                        </entry>
                    </section>
                </Composition>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
            <resource>
                <Patient
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Patient|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://fhir.de/CodeSystem/identifier-type-de-basis\"/>
                                <code value=\"GKV\"/>
                            </coding>
                        </type>
                        <system value=\"http://fhir.de/sid/gkv/kvid-10\"/>
                        <value value=\"A010684054\"/>
                    </identifier>
                    <name>
                        <use value=\"official\"/>
                        <family value=\"Graf Ürban\">
                            <extension url=\"http://fhir.de/StructureDefinition/humanname-namenszusatz\">
                                <valueString value=\"Graf\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/humanname-own-name\">
                                <valueString value=\"Ürban\"/>
                            </extension>
                        </family>
                        <given value=\"Johann Alfons Simon Heider\"/>
                        <prefix value=\"Prof. Dr.\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-EN-qualifier\">
                                <valueCode value=\"AC\"/>
                            </extension>
                        </prefix>
                    </name>
                    <birthDate value=\"1978-04-27\"/>
                    <address>
                        <type value=\"both\"/>
                        <line value=\"Holstenwall 30\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-streetName\">
                                <valueString value=\"Holstenwall\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-houseNumber\">
                                <valueString value=\"30\"/>
                            </extension>
                        </line>
                        <city value=\"Hamburg\"/>
                        <postalCode value=\"20355\"/>
                        <country value=\"D\"/>
                    </address>
                </Patient>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Medication/d40191d8-f786-4e6a-a8ec-81856b5f655d\"/>
            <resource>
                <Medication
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"d40191d8-f786-4e6a-a8ec-81856b5f655d\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Medication_PZN|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_Base_Medication_Type\">
                        <valueCodeableConcept>
                            <coding>
                                <system value=\"http://snomed.info/sct\"/>
                                <version value=\"http://snomed.info/sct/900000000000207008/version/20220331\"/>
                                <code value=\"763158003\"/>
                                <display value=\"Medicinal product (product)\"/>
                            </coding>
                        </valueCodeableConcept>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_Category\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Medication_Category\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_Vaccine\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <code>
                        <coding>
                            <system value=\"http://fhir.de/CodeSystem/ifa/pzn\"/>
                            <code value=\"00027950\"/>
                        </coding>
                        <text value=\"Ibuprofen Atid 600mg 10 ST\"/>
                    </code>
                    <form>
                        <coding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_DARREICHUNGSFORM\"/>
                            <code value=\"FTA\"/>
                        </coding>
                    </form>
                    <amount>
                        <numerator>
                            <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_PackagingSize\">
                                <valueString value=\"1\"/>
                            </extension>
                            <unit value=\"Paket\"/>
                            <system value=\"http://unitsofmeasure.org\"/>
                            <code value=\"{Package}\"/>
                        </numerator>
                        <denominator>
                            <value value=\"1\"/>
                        </denominator>
                    </amount>
                </Medication>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/MedicationRequest/e2846b42-1dc0-4ada-9612-85fcef15b0a1\"/>
            <resource>
                <MedicationRequest
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"e2846b42-1dc0-4ada-9612-85fcef15b0a1\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Prescription|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_FOR_StatusCoPayment\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_StatusCoPayment\"/>
                            <code value=\"0\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_EmergencyServicesFee\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_BVG\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Multiple_Prescription\">
                        <extension url=\"Kennzeichen\">
                            <valueBoolean value=\"false\"/>
                        </extension>
                    </extension>
                    <status value=\"active\"/>
                    <intent value=\"order\"/>
                    <medicationReference>
                        <reference value=\"Medication/d40191d8-f786-4e6a-a8ec-81856b5f655d\"/>
                    </medicationReference>
                    <subject>
                        <reference value=\"Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    </subject>
                    <authoredOn value=\"2024-07-02\"/>
                    <requester>
                        <reference value=\"Practitioner/1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
                    </requester>
                    <insurance>
                        <reference value=\"Coverage/9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
                    </insurance>
                    <dosageInstruction>
                        <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_DosageFlag\">
                            <valueBoolean value=\"true\"/>
                        </extension>
                        <text value=\"1-1-1\"/>
                    </dosageInstruction>
                    <dispenseRequest>
                        <quantity>
                            <value value=\"1\"/>
                            <system value=\"http://unitsofmeasure.org\"/>
                            <code value=\"{Package}\"/>
                        </quantity>
                    </dispenseRequest>
                    <substitution>
                        <allowedBoolean value=\"true\"/>
                    </substitution>
                </MedicationRequest>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Practitioner/1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
            <resource>
                <Practitioner
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"1e95f4ab-7fbb-4672-9f4a-d300287d684b\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Practitioner|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://terminology.hl7.org/CodeSystem/v2-0203\"/>
                                <code value=\"LANR\"/>
                            </coding>
                        </type>
                        <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_Base_ANR\"/>
                        <value value=\"999999999\"/>
                    </identifier>
                    <name>
                        <use value=\"official\"/>
                        <family value=\"Oldenburg\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/humanname-own-name\">
                                <valueString value=\"Oldenburg\"/>
                            </extension>
                        </family>
                        <given value=\"Mãrianne Gräfin\"/>
                    </name>
                    <qualification>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_Qualification_Type\"/>
                                <code value=\"00\"/>
                            </coding>
                        </code>
                    </qualification>
                    <qualification>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_Berufsbezeichnung\"/>
                                <code value=\"Berufsbezeichnung\"/>
                            </coding>
                            <text value=\"Arzt\"/>
                        </code>
                    </qualification>
                </Practitioner>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Organization/ea939575-3443-4b1e-b9da-6e294d2063c6\"/>
            <resource>
                <Organization
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"ea939575-3443-4b1e-b9da-6e294d2063c6\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Organization|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://terminology.hl7.org/CodeSystem/v2-0203\"/>
                                <code value=\"BSNR\"/>
                            </coding>
                        </type>
                        <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_Base_BSNR\"/>
                        <value value=\"999999999\"/>
                    </identifier>
                    <name value=\"Bad ApothekeTEST-ONLY\"/>
                    <telecom>
                        <system value=\"phone\"/>
                        <value value=\"01736322621\"/>
                    </telecom>
                    <address>
                        <type value=\"both\"/>
                        <line value=\"Danziger Straße 13\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-streetName\">
                                <valueString value=\"Danziger Straße\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-houseNumber\">
                                <valueString value=\"13\"/>
                            </extension>
                        </line>
                        <city value=\"Göttingen\"/>
                        <postalCode value=\"37083\"/>
                        <country value=\"D\"/>
                    </address>
                </Organization>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Coverage/9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
            <resource>
                <Coverage
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"9c13c3fb-1292-4724-ab59-fabbebcb605c\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Coverage|1.1.0\"/>
                    </meta>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/besondere-personengruppe\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_PERSONENGRUPPE\"/>
                            <code value=\"08\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/dmp-kennzeichen\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_DMP\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/wop\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_ITA_WOP\"/>
                            <code value=\"02\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/versichertenart\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_VERSICHERTENSTATUS\"/>
                            <code value=\"3\"/>
                        </valueCoding>
                    </extension>
                    <status value=\"active\"/>
                    <type>
                        <coding>
                            <system value=\"http://fhir.de/CodeSystem/versicherungsart-de-basis\"/>
                            <code value=\"GKV\"/>
                        </coding>
                    </type>
                    <beneficiary>
                        <reference value=\"Patient/7546fa5e-50ac-41c5-85c8-33b63829077b\"/>
                    </beneficiary>
                    <payor>
                        <identifier>
                            <system value=\"http://fhir.de/sid/arge-ik/iknr\"/>
                            <value value=\"108310400\"/>
                        </identifier>
                        <display value=\"Test GKV-SV\"/>
                    </payor>
                </Coverage>
            </resource>
        </entry>
    </Bundle>",
        "
    <Bundle
        xmlns=\"http://hl7.org/fhir\">
        <id value=\"283f6572-9875-4f15-a78b-1a50f32814cd\"/>
        <meta>
            <lastUpdated value=\"2024-06-04T13:09:13.852+02:00\"/>
            <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Bundle|1.1.0\"/>
        </meta>
        <identifier>
            <system value=\"https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId\"/>
            <value value=\"160.000.226.360.054.17\"/>
        </identifier>
        <type value=\"document\"/>
        <timestamp value=\"2024-06-04T13:09:13.852+02:00\"/>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Composition/f84a949c-8404-4b42-a1da-e56a5f08e811\"/>
            <resource>
                <Composition
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"f84a949c-8404-4b42-a1da-e56a5f08e811\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Composition|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_FOR_Legal_basis\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_STATUSKENNZEICHEN\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <status value=\"final\"/>
                    <type>
                        <coding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_FORMULAR_ART\"/>
                            <code value=\"e16A\"/>
                        </coding>
                    </type>
                    <subject>
                        <reference value=\"Patient/bd348d70-cfc7-4d74-a462-67748c72cfc5\"/>
                    </subject>
                    <date value=\"2024-06-04T13:09:13+02:00\"/>
                    <author>
                        <reference value=\"Practitioner/a16151d8-a073-4b82-87a5-ff60b02bf034\"/>
                        <type value=\"Practitioner\"/>
                    </author>
                    <author>
                        <type value=\"Device\"/>
                        <identifier>
                            <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_FOR_Pruefnummer\"/>
                            <value value=\"Y/400/1904/36/112\"/>
                        </identifier>
                    </author>
                    <title value=\"elektronische Arzneimittelverordnung\"/>
                    <custodian>
                        <reference value=\"Organization/6617ee41-c649-4cdc-a3fa-911525c71d96\"/>
                    </custodian>
                    <section>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Section_Type\"/>
                                <code value=\"Prescription\"/>
                            </coding>
                        </code>
                        <entry>
                            <reference value=\"MedicationRequest/84b04e5f-ee84-4465-84e6-7611f5518e6a\"/>
                        </entry>
                    </section>
                    <section>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Section_Type\"/>
                                <code value=\"Coverage\"/>
                            </coding>
                        </code>
                        <entry>
                            <reference value=\"Coverage/f0d5aeaf-327b-406d-8826-28c58327b373\"/>
                        </entry>
                    </section>
                </Composition>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Patient/bd348d70-cfc7-4d74-a462-67748c72cfc5\"/>
            <resource>
                <Patient
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"bd348d70-cfc7-4d74-a462-67748c72cfc5\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Patient|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://fhir.de/CodeSystem/identifier-type-de-basis\"/>
                                <code value=\"GKV\"/>
                            </coding>
                        </type>
                        <system value=\"http://fhir.de/sid/gkv/kvid-10\"/>
                        <value value=\"A010684054\"/>
                    </identifier>
                    <name>
                        <use value=\"official\"/>
                        <family value=\"Gräfin Angermänn\">
                            <extension url=\"http://fhir.de/StructureDefinition/humanname-namenszusatz\">
                                <valueString value=\"Gräfin\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/humanname-own-name\">
                                <valueString value=\"Angermänn\"/>
                            </extension>
                        </family>
                        <given value=\"Elisabeth Sophie Adelheid Annemarie\"/>
                    </name>
                    <birthDate value=\"1996-10-09\"/>
                    <address>
                        <type value=\"both\"/>
                        <line value=\"Lemsahler Landstr. 118\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-streetName\">
                                <valueString value=\"Lemsahler Landstr.\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-houseNumber\">
                                <valueString value=\"118\"/>
                            </extension>
                        </line>
                        <city value=\"Hamburg\"/>
                        <postalCode value=\"22397\"/>
                        <country value=\"D\"/>
                    </address>
                </Patient>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Medication/73a51349-dad8-4d8b-bf81-869e2373be26\"/>
            <resource>
                <Medication
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"73a51349-dad8-4d8b-bf81-869e2373be26\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Medication_PZN|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_Base_Medication_Type\">
                        <valueCodeableConcept>
                            <coding>
                                <system value=\"http://snomed.info/sct\"/>
                                <version value=\"http://snomed.info/sct/900000000000207008/version/20220331\"/>
                                <code value=\"763158003\"/>
                                <display value=\"Medicinal product (product)\"/>
                            </coding>
                        </valueCodeableConcept>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_Category\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_ERP_Medication_Category\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_Vaccine\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <code>
                        <coding>
                            <system value=\"http://fhir.de/CodeSystem/ifa/pzn\"/>
                            <code value=\"00027950\"/>
                        </coding>
                        <text value=\"Ibuprofen Atid 600mg 10 ST\"/>
                    </code>
                    <form>
                        <coding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_DARREICHUNGSFORM\"/>
                            <code value=\"FTA\"/>
                        </coding>
                    </form>
                    <amount>
                        <numerator>
                            <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Medication_PackagingSize\">
                                <valueString value=\"1\"/>
                            </extension>
                            <unit value=\"Paket\"/>
                            <system value=\"http://unitsofmeasure.org\"/>
                            <code value=\"{Package}\"/>
                        </numerator>
                        <denominator>
                            <value value=\"1\"/>
                        </denominator>
                    </amount>
                </Medication>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/MedicationRequest/84b04e5f-ee84-4465-84e6-7611f5518e6a\"/>
            <resource>
                <MedicationRequest
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"84b04e5f-ee84-4465-84e6-7611f5518e6a\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_ERP_Prescription|1.1.0\"/>
                    </meta>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_FOR_StatusCoPayment\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_StatusCoPayment\"/>
                            <code value=\"0\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_EmergencyServicesFee\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_BVG\">
                        <valueBoolean value=\"false\"/>
                    </extension>
                    <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_Multiple_Prescription\">
                        <extension url=\"Kennzeichen\">
                            <valueBoolean value=\"false\"/>
                        </extension>
                    </extension>
                    <status value=\"active\"/>
                    <intent value=\"order\"/>
                    <medicationReference>
                        <reference value=\"Medication/73a51349-dad8-4d8b-bf81-869e2373be26\"/>
                    </medicationReference>
                    <subject>
                        <reference value=\"Patient/bd348d70-cfc7-4d74-a462-67748c72cfc5\"/>
                    </subject>
                    <authoredOn value=\"2024-06-04\"/>
                    <requester>
                        <reference value=\"Practitioner/a16151d8-a073-4b82-87a5-ff60b02bf034\"/>
                    </requester>
                    <insurance>
                        <reference value=\"Coverage/f0d5aeaf-327b-406d-8826-28c58327b373\"/>
                    </insurance>
                    <dosageInstruction>
                        <extension url=\"https://fhir.kbv.de/StructureDefinition/KBV_EX_ERP_DosageFlag\">
                            <valueBoolean value=\"true\"/>
                        </extension>
                        <text value=\"1-1-1\"/>
                    </dosageInstruction>
                    <dispenseRequest>
                        <quantity>
                            <value value=\"1\"/>
                            <system value=\"http://unitsofmeasure.org\"/>
                            <code value=\"{Package}\"/>
                        </quantity>
                    </dispenseRequest>
                    <substitution>
                        <allowedBoolean value=\"true\"/>
                    </substitution>
                </MedicationRequest>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Practitioner/a16151d8-a073-4b82-87a5-ff60b02bf034\"/>
            <resource>
                <Practitioner
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"a16151d8-a073-4b82-87a5-ff60b02bf034\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Practitioner|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://terminology.hl7.org/CodeSystem/v2-0203\"/>
                                <code value=\"LANR\"/>
                            </coding>
                        </type>
                        <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_Base_ANR\"/>
                        <value value=\"999999999\"/>
                    </identifier>
                    <name>
                        <use value=\"official\"/>
                        <family value=\"Oldenburg\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/humanname-own-name\">
                                <valueString value=\"Oldenburg\"/>
                            </extension>
                        </family>
                        <given value=\"Mãrianne Gräfin\"/>
                    </name>
                    <qualification>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_Qualification_Type\"/>
                                <code value=\"00\"/>
                            </coding>
                        </code>
                    </qualification>
                    <qualification>
                        <code>
                            <coding>
                                <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_FOR_Berufsbezeichnung\"/>
                                <code value=\"Berufsbezeichnung\"/>
                            </coding>
                            <text value=\"Arzt\"/>
                        </code>
                    </qualification>
                </Practitioner>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Organization/6617ee41-c649-4cdc-a3fa-911525c71d96\"/>
            <resource>
                <Organization
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"6617ee41-c649-4cdc-a3fa-911525c71d96\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Organization|1.1.0\"/>
                    </meta>
                    <identifier>
                        <type>
                            <coding>
                                <system value=\"http://terminology.hl7.org/CodeSystem/v2-0203\"/>
                                <code value=\"BSNR\"/>
                            </coding>
                        </type>
                        <system value=\"https://fhir.kbv.de/NamingSystem/KBV_NS_Base_BSNR\"/>
                        <value value=\"999999999\"/>
                    </identifier>
                    <name value=\"Bad ApothekeTEST-ONLY\"/>
                    <telecom>
                        <system value=\"phone\"/>
                        <value value=\"01736322621\"/>
                    </telecom>
                    <address>
                        <type value=\"both\"/>
                        <line value=\"Danziger Straße 13\">
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-streetName\">
                                <valueString value=\"Danziger Straße\"/>
                            </extension>
                            <extension url=\"http://hl7.org/fhir/StructureDefinition/iso21090-ADXP-houseNumber\">
                                <valueString value=\"13\"/>
                            </extension>
                        </line>
                        <city value=\"Göttingen\"/>
                        <postalCode value=\"37083\"/>
                        <country value=\"D\"/>
                    </address>
                </Organization>
            </resource>
        </entry>
        <entry>
            <fullUrl value=\"http://pvs.praxis.local/fhir/Coverage/f0d5aeaf-327b-406d-8826-28c58327b373\"/>
            <resource>
                <Coverage
                    xmlns=\"http://hl7.org/fhir\">
                    <id value=\"f0d5aeaf-327b-406d-8826-28c58327b373\"/>
                    <meta>
                        <profile value=\"https://fhir.kbv.de/StructureDefinition/KBV_PR_FOR_Coverage|1.1.0\"/>
                    </meta>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/besondere-personengruppe\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_PERSONENGRUPPE\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/dmp-kennzeichen\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_DMP\"/>
                            <code value=\"00\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/wop\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_ITA_WOP\"/>
                            <code value=\"02\"/>
                        </valueCoding>
                    </extension>
                    <extension url=\"http://fhir.de/StructureDefinition/gkv/versichertenart\">
                        <valueCoding>
                            <system value=\"https://fhir.kbv.de/CodeSystem/KBV_CS_SFHIR_KBV_VERSICHERTENSTATUS\"/>
                            <code value=\"5\"/>
                        </valueCoding>
                    </extension>
                    <status value=\"active\"/>
                    <type>
                        <coding>
                            <system value=\"http://fhir.de/CodeSystem/versicherungsart-de-basis\"/>
                            <code value=\"GKV\"/>
                        </coding>
                    </type>
                    <beneficiary>
                        <reference value=\"Patient/bd348d70-cfc7-4d74-a462-67748c72cfc5\"/>
                    </beneficiary>
                    <payor>
                        <identifier>
                            <system value=\"http://fhir.de/sid/arge-ik/iknr\"/>
                            <value value=\"108310400\"/>
                        </identifier>
                        <display value=\"Test GKV-SV\"/>
                    </payor>
                </Coverage>
            </resource>
        </entry>
        </Bundle>"
    ]
}
```

---
