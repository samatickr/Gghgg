
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>

#pragma mark - Overlay Window

@interface SamFPSOverlayWindow : UIWindow
@end

@implementation SamFPSOverlayWindow

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];

    // Прозрачная область окна не должна блокировать игру.
    if (hit == self || hit == self.rootViewController.view) {
        return nil;
    }

    return hit;
}

- (BOOL)canBecomeKeyWindow {
    return NO;
}

@end

#pragma mark - Controller

@interface SamFPSController : UIViewController

@property(nonatomic, strong) UIButton *bubble;
@property(nonatomic, strong) UIView *panel;
@property(nonatomic, strong) UIView *header;
@property(nonatomic, strong) UIView *content;

@property(nonatomic, strong) UIButton *espTab;
@property(nonatomic, strong) UIButton *fpsTab;

@property(nonatomic, strong) UILabel *fpsValue;
@property(nonatomic, strong) UILabel *statusLabel;

@property(nonatomic, strong) UISwitch *fpsSwitch;
@property(nonatomic, strong) UISwitch *debugSwitch;
@property(nonatomic, strong) UISwitch *labelsSwitch;

@property(nonatomic) BOOL panelVisible;
@property(nonatomic) NSInteger selectedTab;
@property(nonatomic) BOOL fpsEnabled;

- (void)updateFPS:(NSInteger)fps;
- (void)updateLayout;

@end

@implementation SamFPSController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = UIColor.clearColor;
    self.view.userInteractionEnabled = YES;

    self.selectedTab = 0;
    self.fpsEnabled = YES;

    [self createBubble];
    [self createPanel];
    [self updateLayout];
}

#pragma mark Bubble

- (void)createBubble {
    self.bubble = [UIButton buttonWithType:UIButtonTypeCustom];

    self.bubble.backgroundColor =
        [UIColor colorWithRed:0.20 green:0.42 blue:0.85 alpha:0.96];

    self.bubble.layer.cornerRadius = 23;
    self.bubble.layer.borderWidth = 1.5;
    self.bubble.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.35].CGColor;

    [self.bubble setTitle:@"S" forState:UIControlStateNormal];
    self.bubble.titleLabel.font =
        [UIFont boldSystemFontOfSize:20];

    [self.bubble addTarget:self
                    action:@selector(togglePanel)
          forControlEvents:UIControlEventTouchUpInside];

    [self.view addSubview:self.bubble];

    UIPanGestureRecognizer *pan =
        [[UIPanGestureRecognizer alloc]
            initWithTarget:self
                    action:@selector(dragBubble:)];

    [self.bubble addGestureRecognizer:pan];
}

- (void)dragBubble:(UIPanGestureRecognizer *)gesture {
    CGPoint translation = [gesture translationInView:self.view];

    CGPoint center = self.bubble.center;
    center.x += translation.x;
    center.y += translation.y;

    CGFloat half = 23;

    center.x = MAX(half, MIN(self.view.bounds.size.width - half, center.x));
    center.y = MAX(half, MIN(self.view.bounds.size.height - half, center.y));

    self.bubble.center = center;

    [gesture setTranslation:CGPointZero inView:self.view];
}

#pragma mark Panel

- (void)createPanel {
    self.panel = [[UIView alloc] init];

    self.panel.backgroundColor =
        [UIColor colorWithRed:0.055 green:0.075 blue:0.12 alpha:0.97];

    self.panel.layer.cornerRadius = 15;
    self.panel.layer.borderWidth = 1;
    self.panel.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.13].CGColor;

    self.panel.clipsToBounds = YES;
    self.panel.hidden = YES;

    [self.view addSubview:self.panel];

    [self createHeader];
    [self createTabs];
    [self createContent];

    UIPanGestureRecognizer *drag =
        [[UIPanGestureRecognizer alloc]
            initWithTarget:self
                    action:@selector(dragPanel:)];

    [self.header addGestureRecognizer:drag];
}

- (void)createHeader {
    self.header = [[UIView alloc] init];
    self.header.backgroundColor =
        [UIColor colorWithRed:0.09 green:0.13 blue:0.22 alpha:1];

    [self.panel addSubview:self.header];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"SAMFPS";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:17];

    [self.header addSubview:title];

    title.frame = CGRectMake(14, 0, 130, 48);

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    [close setTitle:@"×" forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont systemFontOfSize:27];
    [close setTitleColor:UIColor.whiteColor
                forState:UIControlStateNormal];

    [close addTarget:self
              action:@selector(togglePanel)
    forControlEvents:UIControlEventTouchUpInside];

    [self.header addSubview:close];

    close.frame = CGRectMake(245, 0, 40, 48);
}

- (void)createTabs {
    self.espTab = [UIButton buttonWithType:UIButtonTypeSystem];
    self.fpsTab = [UIButton buttonWithType:UIButtonTypeSystem];

    [self.espTab setTitle:@"ESP" forState:UIControlStateNormal];
    [self.fpsTab setTitle:@"FPS" forState:UIControlStateNormal];

    self.espTab.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    self.fpsTab.titleLabel.font = [UIFont boldSystemFontOfSize:14];

    [self.espTab addTarget:self
                    action:@selector(showESPTab)
          forControlEvents:UIControlEventTouchUpInside];

    [self.fpsTab addTarget:self
                    action:@selector(showFPSTab)
          forControlEvents:UIControlEventTouchUpInside];

    [self.panel addSubview:self.espTab];
    [self.panel addSubview:self.fpsTab];
}

#pragma mark Content

- (void)createContent {
    self.content = [[UIView alloc] init];
    [self.panel addSubview:self.content];

    [self renderESPTab];
}

- (UILabel *)makeLabel:(NSString *)text
                  size:(CGFloat)size {
    UILabel *label = [[UILabel alloc] init];

    label.text = text;
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:size];

    return label;
}

- (UISwitch *)makeSwitch:(BOOL)enabled {
    UISwitch *control = [[UISwitch alloc] init];
    control.on = enabled;

    return control;
}

- (void)clearContent {
    for (UIView *view in self.content.subviews) {
        [view removeFromSuperview];
    }
}

- (void)addSetting:(NSString *)title
             y:(CGFloat)y
          control:(UISwitch *)control {

    UILabel *label = [self makeLabel:title size:13];
    label.frame = CGRectMake(14, y, 195, 32);

    control.frame = CGRectMake(220, y, 50, 32);

    [self.content addSubview:label];
    [self.content addSubview:control];
}

#pragma mark ESP Tab

- (void)renderESPTab {
    [self clearContent];

    UILabel *heading = [self makeLabel:@"ESP / DEBUG"
                                  size:15];

    heading.font = [UIFont boldSystemFontOfSize:15];
    heading.frame = CGRectMake(14, 12, 240, 28);

    [self.content addSubview:heading];

    self.debugSwitch = [self makeSwitch:NO];
    self.labelsSwitch = [self makeSwitch:NO];

    [self addSetting:@"Test object markers"
                   y:52
             control:self.debugSwitch];

    [self addSetting:@"Object labels"
                   y:99
             control:self.labelsSwitch];

    UILabel *note = [self makeLabel:
        @"Для собственных тестовых игровых сцен."
                                size:10];

    note.textColor = [UIColor colorWithWhite:1 alpha:0.55];
    note.frame = CGRectMake(14, 150, 260, 25);

    [self.content addSubview:note];

    UILabel *info = [self makeLabel:
        @"Маркеры требуют подключения кода тестовой игры."
                                size:10];

    info.textColor = [UIColor colorWithWhite:1 alpha:0.45];
    info.numberOfLines = 2;
    info.frame = CGRectMake(14, 177, 260, 35);

    [self.content addSubview:info];
}

#pragma mark FPS Tab

- (void)renderFPSTab {
    [self clearContent];

    UILabel *heading = [self makeLabel:@"FPS MONITOR"
                                  size:15];

    heading.font = [UIFont boldSystemFontOfSize:15];
    heading.frame = CGRectMake(14, 12, 240, 28);

    [self.content addSubview:heading];

    self.fpsValue = [self makeLabel:@"FPS --"
                               size:31];

    self.fpsValue.font =
        [UIFont monospacedDigitSystemFontOfSize:30
                                          weight:UIFontWeightBold];

    self.fpsValue.textColor =
        [UIColor colorWithRed:0.35 green:0.95 blue:0.62 alpha:1];

    self.fpsValue.frame = CGRectMake(14, 48, 240, 48);

    [self.content addSubview:self.fpsValue];

    self.fpsSwitch = [self makeSwitch:self.fpsEnabled];

    [self addSetting:@"Show FPS"
                   y:112
             control:self.fpsSwitch];

    [self.fpsSwitch addTarget:self
                       action:@selector(fpsSwitchChanged:)
             forControlEvents:UIControlEventValueChanged];

    UILabel *note = [self makeLabel:
        @"Display refresh callback estimate."
                                size:10];

    note.textColor = [UIColor colorWithWhite:1 alpha:0.55];
    note.frame = CGRectMake(14, 158, 260, 25);

    [self.content addSubview:note];
}

#pragma mark Tabs

- (void)showESPTab {
    self.selectedTab = 0;
    [self renderESPTab];
    [self updateTabAppearance];
}

- (void)showFPSTab {
    self.selectedTab = 1;
    [self renderFPSTab];
    [self updateTabAppearance];
}

- (void)updateTabAppearance {
    UIColor *active =
        [UIColor colorWithRed:0.20 green:0.42 blue:0.85 alpha:1];

    UIColor *inactive =
        [UIColor colorWithWhite:1 alpha:0.55];

    [self.espTab setTitleColor:
        self.selectedTab == 0 ? UIColor.whiteColor : inactive
                     forState:UIControlStateNormal];

    [self.fpsTab setTitleColor:
        self.selectedTab == 1 ? UIColor.whiteColor : inactive
                     forState:UIControlStateNormal];

    self.espTab.backgroundColor =
        self.selectedTab == 0 ? active : UIColor.clearColor;

    self.fpsTab.backgroundColor =
        self.selectedTab == 1 ? active : UIColor.clearColor;
}

#pragma mark FPS

- (void)fpsSwitchChanged:(UISwitch *)sender {
    self.fpsEnabled = sender.isOn;
}

- (void)updateFPS:(NSInteger)fps {
    if (!self.fpsEnabled) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.selectedTab == 1 && self.fpsValue) {
            self.fpsValue.text =
                [NSString stringWithFormat:@"FPS %ld", (long)fps];
        }
    });
}

#pragma mark Drag Panel

- (void)dragPanel:(UIPanGestureRecognizer *)gesture {
    CGPoint translation = [gesture translationInView:self.view];

    CGRect frame = self.panel.frame;

    frame.origin.x += translation.x;
    frame.origin.y += translation.y;

    CGFloat maxX = self.view.bounds.size.width - frame.size.width;
    CGFloat maxY = self.view.bounds.size.height - frame.size.height;

    frame.origin.x = MAX(0, MIN(maxX, frame.origin.x));
    frame.origin.y = MAX(0, MIN(maxY, frame.origin.y));

    self.panel.frame = frame;

    [gesture setTranslation:CGPointZero inView:self.view];
}

#pragma mark Layout

- (void)updateLayout {
    if (!self.isViewLoaded) return;

    CGSize size = self.view.bounds.size;

    self.bubble.frame = CGRectMake(
        size.width - 65,
        size.height * 0.45,
        46,
        46
    );

    self.panel.frame = CGRectMake(
        (size.width - 285) / 2,
        (size.height - 285) / 2,
        285,
        285
    );

    self.header.frame = CGRectMake(0, 0, 285, 48);

    self.espTab.frame = CGRectMake(0, 48, 142, 38);
    self.fpsTab.frame = CGRectMake(143, 48, 142, 38);

    self.content.frame = CGRectMake(0, 86, 285, 199);

    [self updateTabAppearance];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self updateLayout];
}

#pragma mark Open / Close

- (void)togglePanel {
    self.panelVisible = !self.panelVisible;
    self.panel.hidden = !self.panelVisible;
}

@end

#pragma mark - Manager

@interface SamFPSManager : NSObject

@property(nonatomic, strong) SamFPSOverlayWindow *window;
@property(nonatomic, strong) CADisplayLink *displayLink;
@property(nonatomic, weak) SamFPSController *controller;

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
            SamFPSController *controller = [SamFPSController new];

            self.window = [[SamFPSOverlayWindow alloc]
                initWithFrame:UIScreen.mainScreen.bounds];

            self.window.rootViewController = controller;
            self.window.windowLevel = UIWindowLevelAlert + 1;
            self.window.backgroundColor = UIColor.clearColor;
            self.window.opaque = NO;
            self.window.hidden = NO;

            self.controller = controller;
        } else {
            self.window.hidden = NO;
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

- (void)updateWindow {
    if (!self.window) return;

    self.window.frame = UIScreen.mainScreen.bounds;

    [self.controller.view setNeedsLayout];
    [self.controller.view layoutIfNeeded];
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

    [self.controller updateFPS:measuredRate];
}

@end

#pragma mark - Initialization

__attribute__((constructor))
static void SamFPSInit(void) {
    @autoreleasepool {
        dispatch_async(dispatch_get_main_queue(), ^{
            [UIDevice.currentDevice beginGeneratingDeviceOrientationNotifications];

            [[SamFPSManager shared] start];

            NSNotificationCenter *center =
                NSNotificationCenter.defaultCenter;

            [center addObserverForName:
                UIApplicationDidBecomeActiveNotification
                                object:nil
                                 queue:NSOperationQueue.mainQueue
                            usingBlock:^(__unused NSNotification *note) {
                [[SamFPSManager shared] start];
            }];

            [center addObserverForName:
                UIDeviceOrientationDidChangeNotification
                                object:nil
                                 queue:NSOperationQueue.mainQueue
                            usingBlock:^(__unused NSNotification *note) {
                [[SamFPSManager shared] updateWindow];
            }];
        });
    }
}
