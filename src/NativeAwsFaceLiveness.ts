import { TurboModuleRegistry, type TurboModule } from 'react-native';

export interface Spec extends TurboModule {
  setAwsAuthCredentials(
    accessKeyId: string,
    secretAccessKey: string,
    sessionToken: string,
    expiration: number
  ): Promise<boolean>;

  clearAwsAuthCredentials(): void;

  start(
    sessionId: string,
    region: string,
    disableStartView: boolean
  ): Promise<string>;

  cancel(): Promise<void>;
}

export default TurboModuleRegistry.getEnforcing<Spec>('AwsFaceLiveness');
