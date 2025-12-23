
#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>
#import "skegn.h"
#import <Foundation/Foundation.h>
#import "RNSkegn.h"

struct skegn *engine;

NSString *appKey = @"Insert your appKey";
NSString *secretKey = @"Insert your secretKey";

@interface RNSkegn ()

@property (nonatomic, assign) AudioQueueRef audioQueue;
@property (nonatomic, assign) BOOL isRunning;
@property (nonatomic, strong) NSFileHandle *fileHandle;
@property (nonatomic, strong) NSString *recordPath;
@property (nonatomic, strong) AVAudioPlayer *audioPlayer;

@end

@implementation RNSkegn

- (dispatch_queue_t)methodQueue
{
  return dispatch_get_main_queue();
}

+ (BOOL)requiresMainQueueSetup
{
  return YES;
}
 
// To export a module named CalendarManager
RCT_EXPORT_MODULE();
 
// This would name the module AwesomeCalendarManager instead
// RCT_EXPORT_MODULE(AwesomeCalendarManager);
 
RCT_EXPORT_METHOD(skegnNewWithAppKey:(NSString *)appKey
                  secretKey:(NSString *)secretKey
                  engineType:(NSString *)engineType userId:(NSString *)userId
                  withCallback:(RCTResponseSenderBlock)callback)
{
    //Configure and initialize engine parameters
    NSMutableDictionary *paramDic = [NSMutableDictionary dictionary];
    [paramDic setValue:appKey forKey:@"appKey"];
    [paramDic setValue:secretKey forKey:@"secretKey"];
    
    NSString *resourcePath = [[NSBundle mainBundle] pathForResource:@"native.res" ofType:nil];
    [paramDic setValue:resourcePath forKey:@"native"];

    NSString *resourcePathcn = [[NSBundle mainBundle] pathForResource:@"native_cn.res" ofType:nil];
    [paramDic setValue:resourcePathcn forKey:@"native_cn"];
    
    NSDictionary *logDic = @{
                             @"enable":@1,
                             @"output":[[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"sdkLog.txt"],
                             @"level":@3
                             };
    [paramDic setValue:logDic forKey:@"sdkLog"];

    NSString *jsonString = [self objectToJsonString:paramDic];
    NSLog(@"%@", jsonString);
    
    const char *params_char = jsonString.UTF8String;
    
    engine = skegn_new(params_char); //init engine
    callback(@[engine != nil ? @1 : @0]);
}

- (NSString *)objectToJsonString:(id)object {
    NSString *jsonString = nil;
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:object
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    if (!jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    }
    return jsonString;
}

RCT_EXPORT_METHOD(skegnNew:(NSString *)engineType userId:(NSString *)userId callback:(RCTResponseSenderBlock)callback)
{
    //Configure and initialize engine parameters
    NSMutableDictionary *paramDic = [NSMutableDictionary dictionary];
    [paramDic setValue:appKey forKey:@"appKey"];
    [paramDic setValue:secretKey forKey:@"secretKey"];
    
    NSString *resourcePath = [[NSBundle mainBundle] pathForResource:@"native.res" ofType:nil];
    [paramDic setValue:resourcePath forKey:@"native"];

    NSString *resourcePathcn = [[NSBundle mainBundle] pathForResource:@"native_cn.res" ofType:nil];
    [paramDic setValue:resourcePathcn forKey:@"native_cn"];
    
    NSDictionary *logDic = @{
                             @"enable":@1,
                             @"output":[[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"sdkLog.txt"],
                             @"level":@3
                             };
    [paramDic setValue:logDic forKey:@"sdkLog"];

    NSString *jsonString = [self objectToJsonString:paramDic];
    NSLog(@"%@", jsonString);
    
    const char *params_char = jsonString.UTF8String;
    
    engine = skegn_new(params_char); //init engine

    callback(@[engine != nil ? @1 : @0]);
}
 
//RCT_EXPORT_METHOD(skegnStart:(NSDictionary *) param resolve:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject) {

RCT_EXPORT_METHOD(skegnStart:(NSDictionary *) param) {
  NSString* coreType = param[@"coreType"] == nil ? @"" : param[@"coreType"];
  NSString* refText = param[@"refText"] == nil ? @"" : param[@"refText"];
  
  NSMutableDictionary *appDic = [NSMutableDictionary dictionary];
  [appDic setValue:@"userId" forKey:@"userId"];
  
  NSMutableDictionary *audioDic = [NSMutableDictionary dictionary];
  [audioDic setValue:@"wav" forKey:@"audioType"];
  [audioDic setValue:@16000 forKey:@"sampleRate"];
  [audioDic setValue:@1 forKey:@"channel"];
  [audioDic setValue:@2 forKey:@"sampleBytes"];
  
  NSMutableDictionary *requestDic = [NSMutableDictionary dictionary];
  [requestDic setValue:coreType forKey:@"coreType"];
  [requestDic setValue:refText forKey:@"refText"];
  
  NSMutableDictionary *paramDic = [NSMutableDictionary dictionary];
  [paramDic setValue:appDic forKey:@"app"];
  [paramDic setValue:audioDic forKey:@"audio"];
  [paramDic setValue:requestDic forKey:@"request"];
  
  [paramDic setValue:@"native" forKey:@"coreProvideType"];
  NSString *jsonString = [self objectToJsonString:paramDic];
  
  char record_id[64] = {0};
  const char *params_char = jsonString.UTF8String;
  printf("====params:%s", params_char);
  if (engine) {
    int rv = skegn_start(engine, params_char, record_id, (skegn_callback)_skegn_callback, (__bridge const void *)(self)); //start
    if (rv) {
      NSLog(@"start fail");
      skegn_cancel(engine);
      return;
    }
  }
  
  NSString *docDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
  NSString *folderPath = [docDir stringByAppendingPathComponent:@"record"];
  [[NSFileManager defaultManager] createDirectoryAtPath:folderPath withIntermediateDirectories:YES attributes:nil error:nil];

  self.recordPath = [folderPath stringByAppendingFormat:@"/%s.wav", record_id];

  [self prepareFileForRecording];
  [self recordStart];
}
 
RCT_EXPORT_METHOD(skegnStop) {
  if(self.isRunning && self.audioQueue){
    NSLog(@"complete");
    
    self.isRunning = NO;
    AudioQueueStop(self.audioQueue, true);
    skegn_stop(engine);  //stop
  }
  
  if (self.audioQueue) {
    AudioQueueDispose(self.audioQueue, true);
    self.audioQueue = nil;
  }
  
  if (self.fileHandle) {
    [self.fileHandle closeFile];
    self.fileHandle = nil;
    NSData *pcmData = [NSData dataWithContentsOfFile:self.recordPath];
    if (pcmData.length > 0) {
      NSData *wavHeader = [self getWavHeaderWithDataLength:(uint32_t)pcmData.length];
      NSMutableData *wavData = [NSMutableData dataWithData:wavHeader];
      [wavData appendData:pcmData];
      [wavData writeToFile:self.recordPath atomically:YES];
    }
  }
  self.isRunning = NO;
}
 
RCT_EXPORT_METHOD(skegnCancel) {
  if(self.isRunning && self.audioQueue){
    NSLog(@"complete");
    
    self.isRunning = NO;
    AudioQueueStop(self.audioQueue, true);
    skegn_cancel(engine);  //stop
  }
  
  if (self.audioQueue) {
    AudioQueueDispose(self.audioQueue, true);
    self.audioQueue = nil;
  }
  if (self.fileHandle) {
    [self.fileHandle closeFile];
    self.fileHandle = nil;
  }
  self.isRunning = NO;
}
 
RCT_EXPORT_METHOD(skegnDelete) {
  if(self.isRunning && self.audioQueue){
    NSLog(@"complete");
    
    self.isRunning = NO;
    AudioQueueStop(self.audioQueue, true);
    skegn_delete(engine);  //stop
  }
  
  if (self.audioQueue) {
    AudioQueueDispose(self.audioQueue, true);
    self.audioQueue = nil;
  }
  if (self.fileHandle) {
    [self.fileHandle closeFile];
    self.fileHandle = nil;
  }
  self.isRunning = NO;
}

RCT_EXPORT_METHOD(skegnPlayBack) {
  if (self.audioPlayer.isPlaying) [self.audioPlayer stop];
  NSError *error;
  self.audioPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:self.recordPath] error:&error];
  [self.audioPlayer play];
}

RCT_EXPORT_METHOD(skegnStopPlay) {
}

RCT_EXPORT_METHOD(skegnActiveAudioSession) {
}

RCT_EXPORT_METHOD(skegnGetEngineStatus:(RCTResponseSenderBlock)callback) {
  callback(@[engine != nil ? @1 : @0]);
}
 

RCT_EXPORT_METHOD(checkPermissionIOS:(RCTPromiseResolveBlock)resolve rejecter:(RCTPromiseRejectBlock)reject) {
   
}

RCT_EXPORT_METHOD(requestPermissionIOS) {
  [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]];
}

static int _skegn_callback(const void *usrdata, const char *id, int type, const void *message, int size) {
    if (message != NULL) {
        NSString *result = [[NSString alloc] initWithUTF8String:(char *)message];
        RNSkegn *selfInstance = (__bridge RNSkegn *)(usrdata);
        [selfInstance sendEventWithName:@"onScore" body:result];
    }
    return 0;
}

- (NSArray<NSString *> *)supportedEvents {
  return @[@"onScore"];
}

static void audioQueueCallback(void *userdata, AudioQueueRef audioQueue, AudioQueueBufferRef buffer, const AudioTimeStamp *startTime, UInt32 packetNum, const AudioStreamPacketDescription *packetDesc) {
  RNSkegn *self = (__bridge RNSkegn *)userdata;
  if (buffer->mAudioDataByteSize > 0 && self.isRunning) {
    skegn_feed(engine, (void *)buffer->mAudioData, buffer->mAudioDataByteSize);
  }
  if (self.isRunning) {
    AudioQueueEnqueueBuffer(self.audioQueue, buffer, 0, NULL);
  }
  if (self.fileHandle) {
    NSData *data = [NSData dataWithBytes:buffer->mAudioData length:buffer->mAudioDataByteSize];
    [self.fileHandle writeData:data];
  }
}

- (void)prepareFileForRecording {
  NSFileManager *fileManager = [NSFileManager defaultManager];
  if ([fileManager fileExistsAtPath:self.recordPath]) {
    [fileManager removeItemAtPath:self.recordPath error:nil];
  }
  [fileManager createFileAtPath:self.recordPath contents:nil attributes:nil];
  self.fileHandle = [NSFileHandle fileHandleForWritingAtPath:self.recordPath];
}

- (void)recordStart {
  if(self.isRunning) {
    NSLog(@"wait record end");
    return;
  }
  NSLog(@"start record");
  AVAudioSession *session = [AVAudioSession sharedInstance];
  NSError *sessionError;
  [session setCategory:AVAudioSessionCategoryPlayAndRecord error:&sessionError];
  if(session == nil)
    NSLog(@"Error creating session: %@", [sessionError description]);
  else
    [session setActive:YES error:nil];
  
  int rv = -1;
  
  AudioStreamBasicDescription audioFormat;
  
  audioFormat.mFormatID = kAudioFormatLinearPCM;
  audioFormat.mSampleRate = 16000;
  audioFormat.mChannelsPerFrame = 1;
  audioFormat.mBitsPerChannel = 16;
  audioFormat.mFramesPerPacket = 1;
  audioFormat.mBytesPerFrame = audioFormat.mChannelsPerFrame * audioFormat.mBitsPerChannel/8;
  audioFormat.mBytesPerPacket = audioFormat.mBytesPerFrame * audioFormat.mFramesPerPacket;
  audioFormat.mFormatFlags = kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked;
  
  
  if (self.audioQueue) {
    AudioQueueDispose(self.audioQueue, true);
    self.audioQueue = nil;
  }
  
  rv = AudioQueueNewInput(&audioFormat, audioQueueCallback, (__bridge void * _Nullable)(self), NULL, kCFRunLoopCommonModes, 0, &_audioQueue);
  
  if (rv != noErr) {
    NSLog(@"start record fail:%d", rv);
    return;
  }
  self.isRunning = YES;
  
  UInt32 buffer_size = (UInt32)(audioFormat.mBytesPerFrame * audioFormat.mSampleRate * 100/1000.0);
  
  AudioQueueBufferRef buffer = NULL;
  
  for (int i = 0; i<5; ++i) {
    int rv = AudioQueueAllocateBuffer(self.audioQueue, buffer_size, &buffer);
    if (rv != noErr) {
      return;
    }
    
    rv = AudioQueueEnqueueBuffer(self.audioQueue, buffer, 0, NULL);
    if (rv != noErr) {
      return;
    }
  }

  rv = AudioQueueStart(self.audioQueue, NULL);
  
  if(rv != 0) {
    self.isRunning = NO;
  }
}
//create wav head
- (NSData *)getWavHeaderWithDataLength:(uint32_t)dataLength {
    int sampleRate = 16000;
    short channels = 1;
    short bitsPerSample = 16;
    
    Byte header[44];
    header[0] = 'R'; header[1] = 'I'; header[2] = 'F'; header[3] = 'F';
    uint32_t fileSize = dataLength + 36;
    header[4] = (Byte)(fileSize & 0xff);
    header[5] = (Byte)((fileSize >> 8) & 0xff);
    header[6] = (Byte)((fileSize >> 16) & 0xff);
    header[7] = (Byte)((fileSize >> 24) & 0xff);
    header[8] = 'W'; header[9] = 'A'; header[10] = 'V'; header[11] = 'E';
    header[12] = 'f'; header[13] = 'm'; header[14] = 't'; header[15] = ' ';
    header[16] = 16; header[17] = 0; header[18] = 0; header[19] = 0;
    header[20] = 1; header[21] = 0;
    header[22] = channels; header[23] = 0;
    header[24] = (Byte)(sampleRate & 0xff);
    header[25] = (Byte)((sampleRate >> 8) & 0xff);
    header[26] = (Byte)((sampleRate >> 16) & 0xff);
    header[27] = (Byte)((sampleRate >> 24) & 0xff);
    uint32_t byteRate = sampleRate * channels * bitsPerSample / 8;
    header[28] = (Byte)(byteRate & 0xff);
    header[29] = (Byte)((byteRate >> 8) & 0xff);
    header[30] = (Byte)((byteRate >> 16) & 0xff);
    header[31] = (Byte)((byteRate >> 24) & 0xff);
    header[32] = (Byte)(channels * bitsPerSample / 8); header[33] = 0;
    header[34] = bitsPerSample; header[35] = 0;
    header[36] = 'd'; header[37] = 'a'; header[38] = 't'; header[39] = 'a';
    header[40] = (Byte)(dataLength & 0xff);
    header[41] = (Byte)((dataLength >> 8) & 0xff);
    header[42] = (Byte)((dataLength >> 16) & 0xff);
    header[43] = (Byte)((dataLength >> 24) & 0xff);
    
    return [NSData dataWithBytes:header length:44];
}

- (NSString *)createUUID
{
  CFUUIDRef uuidObject = CFUUIDCreate(kCFAllocatorDefault);
  NSString *uuidStr = (NSString *)CFBridgingRelease(CFUUIDCreateString(kCFAllocatorDefault, uuidObject));
  CFRelease(uuidObject);
  return uuidStr;
}
  
- (void)dealloc {
   
}
@end
