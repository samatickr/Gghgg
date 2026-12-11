
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface SamFPSOverlayWindow : UIWindow
@end

@implementation SamFPSOverlayWindow

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    return NO;
}

- (BOOL)canBecomeKeyWindow {
    return NO;
}

@end

@interface SamFPSController : UIViewController
@property(nonatomic, strong) UILabel *fpsLabel;
- (void)updateLayout;
@end

@implementation SamFPSController

- (void)loadView {
    UIView *view = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    view.backgroundColor = UIColor.clearColor;
    view.userInteractionEnabled = NO;
    self.view = view;

    _fpsLabel = [[UILabel alloc] init];
    _fpsLabel.text = @"FPS --";
    _fpsLabel.textColor = UIColor.whiteColor;
    _fpsLabel.font = [UIFont monospacedDigitSystemFontOfSize:13
                                                       weight:UIFontWeightSemibold];
    _fpsLabel.textAlignment = NSTextAlignmentCenter;
    _fpsLabel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.72];
    _fpsLabel.layer.cornerRadius = 7;
    _fpsLabel.layer.masksToBounds = YES;
    _fpsLabel.userInteractionEnabled = NO;

    [self.view addSubview:_fpsLabel];
    [self updateLayout];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self updateLayout];
}

- (void)updateLayout {
    CGFloat safeTop = self.view.safeAreaInsets.top;
    CGFloat x = 12;
    CGFloat y = MAX(12, safeTop + 6);

    _fpsLabel.frame = CGRectMake(x, y, 112, 27);
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end

@interface SamFPSManager : NSObject
@property(nonatomic, strong) SamFPSOverlayWindow *window;
@property(nonatomic, strong) CADisplayLink *displayLink;
@property(nonatomic, strong) UILabel *fpsLabel;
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
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self.window) {
            [self createWindow];
        }

        [self updateWindow];

        if (!self.displayLink) {
            self.frames = 0;
            self.intervalStart = CACurrentMediaTime();

            self.displayLink =
                [CADisplayLink displayLinkWithTarget:self
                                            selector:@selector(onFrame:)];

            [self.displayLink addToRunLoop:NSRunLoop.mainRunLoop
                                   forMode:NSRunLoopCommonModes];
        }
    });
}

- (void)createWindow {
    SamFPSController *controller = [SamFPSController new];

    self.window = [[SamFPSOverlayWindow alloc]
        initWithFrame:UIScreen.mainScreen.bounds];

    self.window.rootViewController = controller;
    self.window.windowLevel = UIWindowLevelAlert + 1;
    self.window.backgroundColor = UIColor.clearColor;
    self.window.opaque = NO;
    self.window.userInteractionEnabled = YES;
    self.window.hidden = NO;

    self.fpsLabel = controller.fpsLabel;
}

- (void)updateWindow {
    if (!self.window) return;

    UIWindowScene *scene = nil;

    for (UIScene *candidate in UIApplication.sharedApplication.connectedScenes) {
        if (candidate.activationState == UISceneActivationStateForegroundActive &&
            [candidate isKindOfClass:UIWindowScene.class]) {
            scene = (UIWindowScene *)candidate;
            break;
        }
    }

    if (scene && self.window.windowScene != scene) {
        self.window.windowScene = scene;
    }

    CGRect bounds = scene ? scene.coordinateSpace.bounds
                          : UIScreen.mainScreen.bounds;

    self.window.frame = bounds;
    self.window.hidden = NO;

    [self.window.rootViewController.view setNeedsLayout];
    [self.window.rootViewController.view layoutIfNeeded];
}

- (void)onFrame:(CADisplayLink *)link {
    self.frames++;

    CFTimeInterval now = CACurrentMediaTime();
    CFTimeInterval elapsed = now - self.intervalStart;

    if (elapsed < 1.0) return;

    NSInteger measuredRate =
        (NSInteger)llround((double)self.frames / elapsed);

    self.frames = 0;
    self.intervalStart = now;

    dispatch_async(dispatch_get_main_queue(), ^{
        self.fpsLabel.text =
            [NSString stringWithFormat:@"FPS ~%ld",
                                       (long)measuredRate];
    });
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

            NSNotificationCenter *center =
                NSNotificationCenter.defaultCenter;

            [center addObserverForName:UIApplicationDidBecomeActiveNotification
                                object:nil
                                 queue:NSOperationQueue.mainQueue
                            usingBlock:^(__unused NSNotification *note) {
                SamFPSStart();
            }];

            [center addObserverForName:UIDeviceOrientationDidChangeNotification
                                object:nil
                                 queue:NSOperationQueue.mainQueue
                            usingBlock:^(__unused NSNotification *note) {
                SamFPSStart();
            }];

            [center addObserverForName:UIWindowDidBecomeVisibleNotification
                                object:nil
                                 queue:NSOperationQueue.mainQueue
                            usingBlock:^(__unused NSNotification *note) {
                SamFPSStart();
            }];
        });
    }
}
