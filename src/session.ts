import NativeAwsFaceLiveness from './NativeAwsFaceLiveness';

import type {
  AuthCredentials,
  AwsFaceLivenessConfig,
  AwsFaceLivenessResult,
} from './types';

export async function setAwsAuthCredentials(
  credentials: AuthCredentials
): Promise<void> {
  if (
    !credentials.accessKeyId ||
    !credentials.secretAccessKey ||
    !credentials.sessionToken
  ) {
    throw new Error('Invalid temporary AWS credentials');
  }

  if (
    !Number.isFinite(credentials.expiration) ||
    credentials.expiration <= Date.now()
  ) {
    throw new Error('AWS credentials have expired');
  }

  const accepted = await NativeAwsFaceLiveness.setAwsAuthCredentials(
    credentials.accessKeyId,
    credentials.secretAccessKey,
    credentials.sessionToken,
    credentials.expiration
  );

  if (!accepted) {
    throw new Error('Native module rejected AWS credentials');
  }
}

export function clearAwsAuthCredentials(): void {
  NativeAwsFaceLiveness.clearAwsAuthCredentials();
}

export async function startLiveness(
  config: AwsFaceLivenessConfig
): Promise<AwsFaceLivenessResult> {
  if (!config.sessionId?.trim() || !config.region?.trim()) {
    throw new Error('A session ID and AWS region are required');
  }

  const rawResult = await NativeAwsFaceLiveness.start(
    config.sessionId,
    config.region,
    config.disableStartView ?? false
  );

  try {
    return JSON.parse(rawResult) as AwsFaceLivenessResult;
  } catch {
    throw new Error('Native module returned an invalid result');
  }
}

export async function cancelLiveness(): Promise<void> {
  await NativeAwsFaceLiveness.cancel();
}
