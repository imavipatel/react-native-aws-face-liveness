
#import "AwsFaceLiveness.h"
#import "AwsFaceLiveness-Swift.h"

@implementation AwsFaceLiveness

#pragma mark - Store temporary credentials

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

#pragma mark - Clear temporary credentials

- (void)clearAwsAuthCredentials
{
    [[AwsFaceLivenessCredentialManager shared] resetCredentials];
}

#pragma mark - Start face liveness

- (void)start:(NSString *)sessionId
        region:(NSString *)region
        disableStartView:(BOOL)disableStartView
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
        disableStartView:disableStartView
        resolve:resolve
        reject:reject];
}

#pragma mark - Cancel face liveness

- (void)cancel:(RCTPromiseResolveBlock)resolve
        reject:(RCTPromiseRejectBlock)reject
{
    [AwsFaceLivenessPresenter cancel];
    resolve(nil);
}

#pragma mark - TurboModule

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
