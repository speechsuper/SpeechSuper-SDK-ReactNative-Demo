# React Native SDK Demo (iOS)

## 1. Prepare the Environment

### Prerequisites
Make sure the following are installed:

- Node.js
- Xcode

## 2. Install Dependencies

### JavaScript Dependencies
1. Open a terminal.
2. Navigate to the project root directory (where `package.json` is located).
3. Run:
	```bash
	yarn install
	```
> By default, the latest version of React Native will be installed.

4. Install the required React version:

```bash
yarn add react@18.2.0
```
>⚠️ Make sure the React version strictly matches the version specified in the warning message. Do not use a higher or lower version.

### iOS Dependencies

1. Navigate to the iOS directory (where the `Podfile` is located).
2. Run:
```bash
pod install
```

## 3. Run the Demo

###  Run with Command Line (Option A)

1. **Important:** Replace the two **zero-byte** `.a` files in `reactNativeDemo-edited/ios/SpeechSuperEngine` with the two **correct** `.a` files from our iOS SDK: [link](https://github.com/speechsuper/SpeechSuper-SDK-iOS/tree/main/SDK).


2.	Open the iOS project in Xcode and set a Development Team for the reactNativeDemo target.


3. Open the following file and set your `appKey` and `secretKey`:
`ios/reactNativeDemo/RNSkegn.m`
4. From the project root folder, run

	```
	cd ios && pod install
	cd ..
	yarn ios
	```

### Run with Xcode (Option B)

#### Add Libraries

1. **Important:** Replace the two **zero-byte** `.a` files in `reactNativeDemo-edited/ios/SpeechSuperEngine` with the two **correct** `.a` files from our iOS SDK: [link](https://github.com/speechsuper/SpeechSuper-SDK-iOS/tree/main/SDK).

2.	In Xcode, go to:
```
TARGETS → Build Phases → Link Binary With Libraries
```

3. Add one of the following libraries from the SpeechSuperEngine directory:

	- libskegn-iphoneos.a
	- libskegn-iphonesimulator.a

3. Add the system library:
	- 	SystemConfiguration.framework

#### Add Offline Resources
1.	In Xcode, go to: ```TARGETS → Build Phases → Copy Bundle Resources```
2. Add the following files from the SpeechSuperEngine directory:
  - `native.res`
  - `native_cn.res`

#### Final Configuration
1.	Set a **Development Team** for the reactNativeDemo target.
2. Open the following file and confirm your `appKey` and `secretKey`: `ios/reactNativeDemo/RNSkegn.m`
3. Build and run the project in Xcode.


