
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Foundation/Foundation.h>
#import <malloc/malloc.h>

#pragma mark - SamFPS Window

@interface SamFPSOverlayWindow : UIWindow
@end

@implementation SamFPSOverlayWindow

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];

    // Пропускаем касания через прозрачную область.
    if (hit == self.rootViewController.view) {
        return nil;
    }

    return hit;
}

@end

#pragma mark - SamFPS Controller

@interface SamFPSController : UIViewController

@property(nonatomic, strong) UILabel *fpsLabel;
@property(nonatomic, strong) UILabel *statusLabel;
@property(nonatomic, strong) UILabel *memoryLabel;

@property(nonatomic, strong) UIButton *bubbleButton;
@property(nonatomic, strong) UIButton *boostButton;
@property(nonatomic, strong) UIButton *ultraButton;
@property(nonatomic, strong) UIButton *closeButton;

@property(nonatomic, strong) UIView *panel;
@property(nonatomic, strong) CADisplayLink *displayLink;

@property(nonatomic, assign) NSUInteger frameCount;
@property(nonatomic, assign) CFTimeInterval lastTime;
@property(nonatomic, assign) BOOL panelVisible;

@end

@implementation SamFPSController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = UIColor.clearColor;
    self.view.userInteractionEnabled = YES;

    [self createFPSCounter];
    [self createFloatingButton];
    [self createBoostPanel];
    [self startFPSCounter];
}

#pragma mark - FPS Counter

- (void)createFPSCounter {
    self.fpsLabel = [[UILabel alloc] init];

    self.fpsLabel.text = @"-- FPS";
    self.fpsLabel.textColor = [UIColor colorWithRed:0.30
                                               green:1.0
                                                blue:0.60
                                               alpha:1.0];

    self.fpsLabel.font = [UIFont boldSystemFontOfSize:17];
    self.fpsLabel.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.85];
    self.fpsLabel.textAlignment = NSTextAlignmentCenter;

    self.fpsLabel.layer.cornerRadius = 8;
    self.fpsLabel.layer.masksToBounds = YES;

    self.fpsLabel.userInteractionEnabled = NO;

    [self.view addSubview:self.fpsLabel];
}

- (void)startFPSCounter {
    self.frameCount = 0;
    self.lastTime = 0;

    self.displayLink =
        [CADisplayLink displayLinkWithTarget:self
                                    selector:@selector(updateFPS:)];

    [self.displayLink addToRunLoop:[NSRunLoop mainRunLoop]
                           forMode:NSRunLoopCommonModes];
}

- (void)updateFPS:(CADisplayLink *)link {
    self.frameCount++;

    if (self.lastTime == 0) {
        self.lastTime = link.timestamp;
        return;
    }

    CFTimeInterval elapsed = link.timestamp - self.lastTime;

    if (elapsed >= 1.0) {
        NSUInteger fps = (NSUInteger)round(
            (double)self.frameCount / elapsed
        );

        self.fpsLabel.text = [NSString stringWithFormat:@"%lu FPS",
                              (unsigned long)fps];

        self.frameCount = 0;
        self.lastTime = link.timestamp;
    }
}

#pragma mark - Floating S Button

- (void)createFloatingButton {
    self.bubbleButton = [UIButton buttonWithType:UIButtonTypeCustom];

    [self.bubbleButton setTitle:@"S" forState:UIControlStateNormal];

    self.bubbleButton.titleLabel.font =
        [UIFont boldSystemFontOfSize:22];

    self.bubbleButton.backgroundColor =
        [UIColor colorWithRed:0.10 green:0.48 blue:1.0 alpha:0.95];

    self.bubbleButton.layer.cornerRadius = 24;
    self.bubbleButton.layer.shadowColor = UIColor.blackColor.CGColor;
    self.bubbleButton.layer.shadowOpacity = 0.3;
    self.bubbleButton.layer.shadowRadius = 5;

    [self.bubbleButton addTarget:self
                          action:@selector(togglePanel)
                forControlEvents:UIControlEventTouchUpInside];

    [self.view addSubview:self.bubbleButton];
}

- (void)togglePanel {
    self.panelVisible = !self.panelVisible;

    self.panel.hidden = !self.panelVisible;
}

#pragma mark - Boost Panel

- (void)createBoostPanel {
    self.panel = [[UIView alloc] init];

    self.panel.backgroundColor =
        [UIColor colorWithRed:0.07 green:0.09 blue:0.13 alpha:0.97];

    self.panel.layer.cornerRadius = 16;
    self.panel.layer.borderWidth = 1;

    self.panel.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.12].CGColor;

    self.panel.hidden = YES;

    [self.view addSubview:self.panel];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"SamFPS Boost";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:20];

    [self.panel addSubview:title];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"Ready";
    self.statusLabel.textColor =
        [UIColor colorWithWhite:0.8 alpha:1];

    self.statusLabel.font = [UIFont systemFontOfSize:12];
    self.statusLabel.numberOfLines = 0;

    [self.panel addSubview:self.statusLabel];

    self.memoryLabel = [[UILabel alloc] init];
    self.memoryLabel.text = @"Memory: --";
    self.memoryLabel.textColor =
        [UIColor colorWithWhite:0.75 alpha:1];

    self.memoryLabel.font = [UIFont systemFontOfSize:12];

    [self.panel addSubview:self.memoryLabel];

    self.boostButton = [self makeButton:@"SAFE BOOST"
                                  color:[UIColor colorWithRed:0.10
                                                        green:0.55
                                                         blue:0.35
                                                        alpha:1]];

    [self.boostButton addTarget:self
                         action:@selector(runSafeBoost)
               forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:self.boostButton];

    self.ultraButton = [self makeButton:@"ULTRA TEXTURE BOOST"
                                  color:[UIColor colorWithRed:0.12
                                                        green:0.35
                                                         blue:0.85
                                                        alpha:1]];

    [self.ultraButton addTarget:self
                         action:@selector(runUltraBoost)
               forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:self.ultraButton];

    self.closeButton = [UIButton buttonWithType:UIButtonTypeSystem];

    [self.closeButton setTitle:@"CLOSE" forState:UIControlStateNormal];
    [self.closeButton setTitleColor:UIColor.whiteColor
                           forState:UIControlStateNormal];

    self.closeButton.titleLabel.font =
        [UIFont boldSystemFontOfSize:12];

    [self.closeButton addTarget:self
                         action:@selector(togglePanel)
               forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:self.closeButton];
}

- (UIButton *)makeButton:(NSString *)title color:(UIColor *)color {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];

    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor
                 forState:UIControlStateNormal];

    button.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    button.backgroundColor = color;
    button.layer.cornerRadius = 9;

    return button;
}

#pragma mark - Safe Boost

- (void)runSafeBoost {
    // Освобождает свободные страницы аллокатора
    // только внутри текущего процесса.
    size_t released = malloc_zone_pressure_relief(
        malloc_default_zone(), 0
    );

    double releasedMB = (double)released / (1024.0 * 1024.0);

    self.statusLabel.text = [NSString stringWithFormat:
        @"Safe Boost completed.\nAllocator released: %.2f MB",
        releasedMB];

    self.memoryLabel.text = @"Memory cleanup: completed";
}

#pragma mark - Ultra Texture Boost

- (void)runUltraBoost {
    self.statusLabel.text =
        @"Texture optimization unavailable.\n"
         "This game needs SamFPS integration.";

    self.memoryLabel.text =
        @"No game textures were modified.";
}

#pragma mark - Layout

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;

    self.fpsLabel.frame = CGRectMake(
        12, 45, 105, 30
    );

    self.bubbleButton.frame = CGRectMake(
        width - 62, 65, 48, 48
    );

    CGFloat panelWidth = MIN(290, width - 24);
    CGFloat panelHeight = 270;

    self.panel.frame = CGRectMake(
        (width - panelWidth) / 2,
        (height - panelHeight) / 2,
        panelWidth,
        panelHeight
    );

    CGFloat innerWidth = panelWidth - 32;

    UIView *title = self.panel.subviews[0];
    title.frame = CGRectMake(16, 15, innerWidth, 28);

    self.statusLabel.frame = CGRectMake(
        16, 52, innerWidth, 48
    );

    self.memoryLabel.frame = CGRectMake(
        16, 103, innerWidth, 25
    );

    self.boostButton.frame = CGRectMake(
        16, 137, innerWidth, 38
    );

    self.ultraButton.frame = CGRectMake(
        16, 184, innerWidth, 38
    );

    self.closeButton.frame = CGRectMake(
        16, 230, innerWidth, 25
    );
}

- (void)dealloc {
    [self.displayLink invalidate];
}

@end

#pragma mark - Initialization

static SamFPSOverlayWindow *samFPSWindow = nil;

static void SamFPSStart(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (samFPSWindow != nil) {
            return;
        }

        SamFPSController *controller =
            [[SamFPSController alloc] init];

        if (@available(iOS 13.0, *)) {
            UIWindowScene *activeScene = nil;

            for (UIScene *scene in
                 UIApplication.sharedApplication.connectedScenes) {

                if (scene.activationState ==
                    UISceneActivationStateForegroundActive &&
                    [scene isKindOfClass:[UIWindowScene class]]) {

                    activeScene = (UIWindowScene *)scene;
                    break;
                }
            }

            if (activeScene != nil) {
                samFPSWindow =
                    [[SamFPSOverlayWindow alloc]
                     initWithWindowScene:activeScene];
            }
        }

        if (samFPSWindow == nil) {
            samFPSWindow =
                [[SamFPSOverlayWindow alloc]
                 initWithFrame:UIScreen.mainScreen.bounds];
        }

        samFPSWindow.rootViewController = controller;
        samFPSWindow.backgroundColor = UIColor.clearColor;
        samFPSWindow.windowLevel = UIWindowLevelAlert - 1;
        samFPSWindow.hidden = NO;
    });
}

%ctor {
    @autoreleasepool {
        dispatch_after(
            dispatch_time(DISPATCH_TIME_NOW,
                          (int64_t)(1.5 * NSEC_PER_SEC)),
            dispatch_get_main_queue(),
            ^{
                SamFPSStart();
            }
        );
    }
}
