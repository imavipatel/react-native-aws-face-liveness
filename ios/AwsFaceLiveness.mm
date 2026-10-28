
#import "AwsFaceLiveness.h"
#import "AwsFaceLiveness-Swift.h"

@implementation AwsFaceLiveness

// MARK: - Store temporary credentials

- (void)setAwsAuthCredentials:(NSString *)accessKeyId
              secretAccessKey:(NSString *)secretAccessKey
                 sessionToken:(NSString *)sessionToken
                   expiration:(double)expiration
                      resolve:(RCTPromiseResolveBlock)resolve
                       reject:(RCTPromiseRejectBlock)reject
{
  NSError *error = nil;

  [[AwsFaceLivenessCredentialManager shared]
      updateCredentialsWithAccessKeyId:accessKeyId
      secretAccessKey:secretAccessKey
      sessionToken:sessionToken
      expirationMilliseconds:expiration
      error:&error];

  if (error != nil) {
    reject(
      @"INVALID_CREDENTIALS",
      error.localizedDescription,
      error
    );
    return;
  }

  resolve(@YES);
}

// MARK: - Clear credentials

- (void)clearAwsAuthCredentials
{
  [[AwsFaceLivenessCredentialManager shared] resetCredentials];
}

// MARK: - Start liveness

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

  [AwsFaceLivenessPresenter
      startWithSessionId:sessionId
      region:region
      resolve:resolve
      reject:reject];
}

// MARK: - Cancel liveness

- (void)cancel:(RCTPromiseResolveBlock)resolve
        reject:(RCTPromiseRejectBlock)reject
{
  [AwsFaceLivenessPresenter cancel];

  // The presenter must reject the pending start Promise with
  // USER_CANCELLED. This Promise belongs to cancel() itself.
  resolve(nil);
}

// MARK: - TurboModule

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
