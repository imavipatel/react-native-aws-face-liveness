
#import "AwsFaceLiveness.h"
#import "AwsFaceLiveness-Swift.h"

@implementation AwsFaceLiveness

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
        reject(@"INVALID_CREDENTIALS", error.localizedDescription, error);
        return;
    }

    resolve(@YES);
}

- (void)clearAwsAuthCredentials
{
    [[AwsFaceLivenessCredentialManager shared] resetCredentials];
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

    [AwsFaceLivenessPresenter
        startWithSessionId:sessionId
        region:region
        resolve:resolve
        reject:reject];
}

- (void)cancel:(RCTPromiseResolveBlock)resolve
        reject:(RCTPromiseRejectBlock)reject
{
    [AwsFaceLivenessPresenter cancel];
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
