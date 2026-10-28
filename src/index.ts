export {
  setAwsAuthCredentials,
  clearAwsAuthCredentials,
  startLiveness,
  cancelLiveness,
} from './session';

export type {
  AuthCredentials,
  AwsFaceLivenessConfig,
  AwsFaceLivenessResult,
  AwsFaceLivenessError,
  AwsFaceLivenessErrorCode,
} from './types';
