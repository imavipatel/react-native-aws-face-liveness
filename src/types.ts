export interface AuthCredentials {
  accessKeyId: string;
  secretAccessKey: string;
  sessionToken: string;

  /** Unix timestamp in milliseconds */
  expiration: number;
}

export interface AwsFaceLivenessConfig {
  sessionId: string;
  region: string;
}

export interface AwsFaceLivenessResult {
  sessionId: string;
  completed: boolean;
}

export type AwsFaceLivenessErrorCode =
  | 'USER_CANCELLED'
  | 'CAMERA_PERMISSION_DENIED'
  | 'INVALID_CONFIGURATION'
  | 'CREDENTIALS_EXPIRED'
  | 'NETWORK_ERROR'
  | 'SESSION_ERROR'
  | 'SDK_ERROR'
  | 'BUSY'
  | 'UNSUPPORTED_PLATFORM';

export interface AwsFaceLivenessError {
  code: AwsFaceLivenessErrorCode;
  message: string;
  nativeErrorCode?: string;
}
