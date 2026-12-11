#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface SamFPSOverlayWindow : UIWindow
@end

@implementation SamFPSOverlayWindow
- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    // Не перехватываем касания игры.
    return NO;
}
- (BOOL)canBecomeKeyWindow {
    return NO;
}
@end

@interface SamFPSController : UIViewController
@property(nonatomic, strong) UILabel *fpsLabel;
@end

@implementation SamFPSController

- (void)loadView {
    UIView *view = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    view.backgroundColor = UIColor.clearColor;
    view.userInteractionEnabled = NO;
    self.view = view;

    _fpsLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 54, 112, 27)];
    _fpsLabel.text = @"FPS --";
    _fpsLabel.textColor = UIColor.whiteColor;
    _fpsLabel.font = [UIFont monospacedDigitSystemFontOfSize:13
                                                       weight:UIFontWeightSemibold];
    _fpsLabel.textAlignment = NSTextAlignmentCenter;
    _fpsLabel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.62];
    _fpsLabel.layer.cornerRadius = 7;
    _fpsLabel.layer.masksToBounds = YES;
    _fpsLabel.userInteractionEnabled = NO;
    [self.view addSubview:_fpsLabel];
}

- (BOOL)prefersStatusBarHidden {
    return NO;
}

@end

@interface SamFPSManager : NSObject
@property(nonatomic, strong) SamFPSOverlayWindow *window;
@property(nonatomic, strong) CADisplayLink *displayLink;
@property(nonatomic) NSInteger frames;
@property(nonatomic) CFTimeInterval intervalStart;
@end

@implementation SamFPSManager

+ (instancetype)shared {
    static SamFPSManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [SamFPSManager new];
    });
    return manager;
}

- (void)start {
    if (self.window) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.window) return;

        SamFPSController *controller = [SamFPSController new];
        self.window = [[SamFPSOverlayWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
        self.window.rootViewController = controller;
        self.window.windowLevel = UIWindowLevelStatusBar + 1;
        self.window.backgroundColor = UIColor.clearColor;
        self.window.hidden = NO;

        self.frames = 0;
        self.intervalStart = CACurrentMediaTime();

        self.displayLink = [CADisplayLink displayLinkWithTarget:self
                                                       selector:@selector(onFrame:)];
        [self.displayLink addToRunLoop:NSRunLoop.mainRunLoop
                               forMode:NSRunLoopCommonModes];
    });
}

- (void)onFrame:(CADisplayLink *)link {
    self.frames++;

    CFTimeInterval now = CACurrentMediaTime();
    CFTimeInterval elapsed = now - self.intervalStart;
    if (elapsed < 1.0) return;

    NSInteger measuredRate = (NSInteger)llround((double)self.frames / elapsed);
    self.frames = 0;
    self.intervalStart = now;

    SamFPSController *controller = (SamFPSController *)self.window.rootViewController;
    // Это частота вызовов CADisplayLink, а не гарантированное число
    // кадров, реально отрисованных игровым движком/GPU.
    controller.fpsLabel.text = [NSString stringWithFormat:@"FPS ~%ld",
                                (long)measuredRate];
}

@end

static void SamFPSStart(void) {
    [[SamFPSManager shared] start];
}

__attribute__((constructor))
static void SamFPSInit(void) {
    @autoreleasepool {
        dispatch_async(dispatch_get_main_queue(), ^{
            SamFPSStart();
            [[NSNotificationCenter defaultCenter]
                addObserverForName:UIApplicationDidBecomeActiveNotification
                            object:nil
                             queue:[NSOperationQueue mainQueue]
                        usingBlock:^(__unused NSNotification *note) {
                SamFPSStart();
            }];
        });
    }
}
