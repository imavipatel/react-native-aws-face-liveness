
#import "AwsFaceLiveness.h"

@interface AwsFaceLiveness ()

@property(nonatomic, copy, nullable) NSString *accessKeyId;
@property(nonatomic, copy, nullable) NSString *secretAccessKey;
@property(nonatomic, copy, nullable) NSString *sessionToken;
@property(nonatomic, assign) double credentialExpiration;

@end

@implementation AwsFaceLiveness

- (void)setAwsAuthCredentials:(NSString *)accessKeyId
              secretAccessKey:(NSString *)secretAccessKey
                 sessionToken:(NSString *)sessionToken
                   expiration:(double)expiration
                      resolve:(RCTPromiseResolveBlock)resolve
                       reject:(RCTPromiseRejectBlock)reject
{
  double nowMilliseconds = [[NSDate date] timeIntervalSince1970] * 1000.0;

  if (accessKeyId.length == 0 ||
      secretAccessKey.length == 0 ||
      sessionToken.length == 0 ||
      !isfinite(expiration) ||
      expiration <= nowMilliseconds) {
    resolve(@NO);
    return;
  }

  self.accessKeyId = accessKeyId;
  self.secretAccessKey = secretAccessKey;
  self.sessionToken = sessionToken;
  self.credentialExpiration = expiration;

  resolve(@YES);
}

- (void)clearAwsAuthCredentials
{
  self.accessKeyId = nil;
  self.secretAccessKey = nil;
  self.sessionToken = nil;
  self.credentialExpiration = 0;
}

- (void)start:(NSString *)sessionId
       region:(NSString *)region
      resolve:(RCTPromiseResolveBlock)resolve
       reject:(RCTPromiseRejectBlock)reject
{
  if (sessionId.length == 0 || region.length == 0) {
    reject(
      @"INVALID_CONFIGURATION",
      @"Session ID and AWS region are required.",
      nil
    );
    return;
  }

  if (self.accessKeyId.length == 0 ||
      self.secretAccessKey.length == 0 ||
      self.sessionToken.length == 0) {
    reject(
      @"INVALID_CREDENTIALS",
      @"Set temporary AWS credentials before starting liveness.",
      nil
    );
    return;
  }

  double nowMilliseconds = [[NSDate date] timeIntervalSince1970] * 1000.0;
  if (self.credentialExpiration <= nowMilliseconds) {
    [self clearAwsAuthCredentials];
    reject(
      @"CREDENTIALS_EXPIRED",
      @"Temporary AWS credentials have expired.",
      nil
    );
    return;
  }

  // TODO: Launch the AWS Face Liveness UI and resolve with its result.
  reject(
    @"SDK_NOT_IMPLEMENTED",
    @"AWS Face Liveness SDK has not been integrated yet.",
    nil
  );
}

- (void)cancel:(RCTPromiseResolveBlock)resolve
        reject:(RCTPromiseRejectBlock)reject
{
  // TODO: Cancel the active AWS Face Liveness session.
  resolve(nil);
}

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
  return std::make_shared<facebook::react::NativeAwsFaceLivenessSpecJSI>(params);
}

+ (NSString *)moduleName
{
  return @"AwsFaceLiveness";
}

@end
