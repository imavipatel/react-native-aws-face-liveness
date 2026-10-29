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
  disableStartView?: boolean;
}

export interface AwsFaceLivenessResult {
  sessionId: string;
  completed: boolean;
}

export type AwsFaceLivenessErrorCode =
  | 'USER_CANCELLED'
  | 'CAMERA_PERMISSION_DENIED'
  | 'INVALID_CONFIGURATION'
  | 'INVALID_CREDENTIALS'
  | 'INVALID_SESSION_ID'
  | 'CREDENTIALS_EXPIRED'
  | 'NETWORK_ERROR'
  | 'SESSION_ERROR'
  | 'SDK_ERROR'
  | 'PRESENTATION_ERROR'
  | 'INTERNAL_ERROR'
  | 'BUSY'
  | 'UNSUPPORTED_PLATFORM';

export interface AwsFaceLivenessError {
  code: AwsFaceLivenessErrorCode;
  message: string;
  nativeErrorCode?: string;
}
