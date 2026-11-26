# @imavipatel/react-native-aws-face-liveness

A React Native TurboModule for integrating **AWS Amplify Face Liveness** into Android and iOS applications.

The library provides a JavaScript API to configure temporary AWS credentials, launch the native face liveness experience, and handle verification results.

## Features

- Native Android Face Liveness UI powered by AWS Amplify.
- React Native TurboModule integration.
- Temporary AWS credentials support, including session tokens and expiration.
- Promise-based API for starting and cancelling liveness sessions.
- Camera permission handling.
- Structured session results and error codes.
- TypeScript type definitions.

## Platform Support

| Platform                  | Support      |
| ------------------------- | ------------ |
| Android                   | ✅ Completed |
| iOS                       | ✅ Completed |
| React Native TurboModules | ✅ Supported |
| TypeScript                | ✅ Supported |

## Requirements

- React Native `0.88.0` or a compatible version.
- Node.js `22.11.0` or newer.
- Android development environment configured for your React Native version.
- An AWS backend that creates Face Liveness sessions and provides temporary AWS credentials.

## Installation

Install the package in your React Native project:

```sh
npm install @imavipatel/react-native-aws-face-liveness
```

Or using Yarn:

```bash
yarn add @imavipatel/react-native-aws-face-liveness
```

### iOS Setup

Install CocoaPods dependencies:

```bash
cd ios
pod install
cd ..
```

Then rebuild your iOS application:

```bash
npx react-native run-ios
```

### Android Setup

Rebuild your Android application:

```bash
npx react-native run-android
```

The library handles the native integration and camera permission flow. Ensure your application has the required Android camera permission configuration.

## AWS setup

Face Liveness requires a session created through AWS Rekognition and temporary AWS credentials authorized to perform the required operation.

**Important security requirements:**

- Create Face Liveness sessions from your backend using AWS credentials that remain server-side.
- Never embed permanent AWS access keys or secret keys in your mobile application.
- Provide temporary credentials, including the session token and expiration time.
- Use the same AWS region for the session and the client-side liveness flow.
- Ensure the temporary credentials have the minimum permissions required by your integration.

Your backend should create the session and return the session ID and temporary credentials to the application through an authenticated, secure API.

## Usage

### 1. Import the API

```ts
import {
  setAwsAuthCredentials,
  clearAwsAuthCredentials,
  startLiveness,
  cancelLiveness,
} from '@imavipatel/react-native-aws-face-liveness';
```

### 2. Set temporary AWS credentials

```ts
await setAwsAuthCredentials({
  accessKeyId: response.credentials.accessKeyId,
  secretAccessKey: response.credentials.secretAccessKey,
  sessionToken: response.credentials.sessionToken,
  expiration: new Date(response.credentials.expiration).getTime(),
});
```

The `expiration` value must be a Unix timestamp in **milliseconds**. If your backend already returns a millisecond timestamp, pass it directly.

### 3. Start a liveness session

```ts
try {
  const result = await startLiveness({
    sessionId: response.sessionId,
    region: response.region,
  });

  console.log('Liveness result:', result);
  // Example:
  // {
  //   sessionId: 'your-session-id',
  //   completed: true
  // }
} catch (error) {
  console.error('Liveness failed:', error);
}
```

The `startLiveness()` promise resolves when the native SDK reports successful completion. It rejects when the session fails or is cancelled.

**Note:** A completed client-side liveness flow does not replace backend verification of the session result. Your backend should retrieve and evaluate the Face Liveness result using the appropriate AWS API before making identity or access decisions.

### 4. Cancel a session

```ts
import { cancelLiveness } from '@imavipatel/react-native-aws-face-liveness';

await cancelLiveness();
```

Cancellation rejects the active `startLiveness()` promise with the `USER_CANCELLED` error code.

### 5. Clear credentials

```ts
import { clearAwsAuthCredentials } from '@imavipatel/react-native-aws-face-liveness';

clearAwsAuthCredentials();
```

Call this when temporary credentials should no longer be retained by the native module, such as during logout.

## API reference

### `setAwsAuthCredentials(credentials)`

Stores temporary AWS credentials for use by the native SDK.

| Property          | Type     | Description                          |
| ----------------- | -------- | ------------------------------------ |
| `accessKeyId`     | `string` | Temporary AWS access key ID          |
| `secretAccessKey` | `string` | Temporary AWS secret access key      |
| `sessionToken`    | `string` | Temporary AWS session token          |
| `expiration`      | `number` | Expiration timestamp in milliseconds |

Returns a promise that resolves when the native module accepts the credentials.

### `startLiveness(config)`

Starts the native Face Liveness experience.

| Property    | Type     | Description                         |
| ----------- | -------- | ----------------------------------- |
| `sessionId` | `string` | Session ID created by your backend |
| `region`    | `string` | AWS region used for the session    |

Returns a promise resolving to:

```ts
interface AwsFaceLivenessResult {
  sessionId: string;
  completed: boolean;
}
```

### `cancelLiveness()`

Requests cancellation of the active liveness session.

### `clearAwsAuthCredentials()`

Clears the temporary credentials held by the native module.

## Error handling

The library defines these error codes:

| Error code                 | Meaning                                      |
| -------------------------- | -------------------------------------------- |
| `USER_CANCELLED`           | The user cancelled the session               |
| `CAMERA_PERMISSION_DENIED` | Camera permission was denied                 |
| `INVALID_CONFIGURATION`    | Required configuration is missing or invalid |
| `CREDENTIALS_EXPIRED`      | Credentials have expired                     |
| `NETWORK_ERROR`            | A network request failed                     |
| `SESSION_ERROR`            | The liveness session encountered an error    |
| `SDK_ERROR`                | An error occurred in the native SDK          |
| `BUSY`                     | Another liveness session is already active   |
| `UNSUPPORTED_PLATFORM`     | The current platform is unsupported          |

The exact error code depends on how the native platform maps SDK errors. Always handle promise rejections in application code.

## Android configuration

The Android library integrates the AWS Amplify Face Liveness UI and uses Jetpack Compose.

Ensure your Android project:

- Uses a React Native-compatible Android Gradle Plugin and Gradle configuration.
- Includes the required AndroidX Activity Compose and Jetpack Compose dependencies through the library.
- Declares camera permission requirements.
- Uses an Android SDK version compatible with the selected AWS Amplify Liveness SDK.
- Runs on a supported Android device or emulator with camera access.

The library requests camera permission before displaying the liveness experience.

## iOS Configuration

The library includes native iOS integration for AWS Amplify Face Liveness.

Ensure your iOS project:

- Uses a compatible Xcode version.
- Has CocoaPods dependencies installed.
- Uses an iOS deployment target compatible with the AWS Amplify SDK dependencies.
- Has camera permission configured in `Info.plist`.

Add the following camera usage description to your application's `Info.plist` if it is not already present:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required for face liveness verification.</string>
```

## Example project

The repository includes an example application for local development and testing.

Start Metro:

```sh
cd example
npm install
npm start
```

In another terminal, run the Android example:

```sh
cd example
npm run android
```

For native Android builds, you can also run:

```sh
cd example/android
./gradlew :app:assembleDebug
```

## Development

Build the package using the repository's configured scripts:

```sh
npm install
npm run build
```

Available scripts may vary by the package configuration. Check `package.json` for the supported build, lint, and test commands.

## Contributing

Contributions are welcome.

- [Development workflow](CONTRIBUTING.md#development-workflow)
- [Sending a pull request](CONTRIBUTING.md#sending-a-pull-request)
- [Code of conduct](CODE_OF_CONDUCT.md)

## License

MIT

---

Made with [react-native-builder-bob](https://github.com/callstack/react-native-builder-bob).