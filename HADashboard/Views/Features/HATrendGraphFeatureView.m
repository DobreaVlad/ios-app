#import "HATrendGraphFeatureView.h"
#import "HAGraphView.h"
#import "HAHistoryManager.h"
#import "HAEntity.h"
#import "HATheme.h"
#import "HAEntityDisplayHelper.h"

@interface HATrendGraphFeatureView ()
@property (nonatomic, strong) HAGraphView *graphView;
@property (nonatomic, copy) NSString *loadingEntityId;
@end

@implementation HATrendGraphFeatureView

+ (CGFloat)preferredHeight {
    return 64.0;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.graphView = [[HAGraphView alloc] init];
        self.graphView.translatesAutoresizingMaskIntoConstraints = NO;
        self.graphView.showAxisLabels = NO;
        self.graphView.inspectionEnabled = NO;
        [self addSubview:self.graphView];

        NSLayoutConstraint *height = [self.heightAnchor constraintEqualToConstant:[[self class] preferredHeight]];
        height.priority = UILayoutPriorityDefaultHigh;
        [NSLayoutConstraint activateConstraints:@[
            [self.graphView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:8],
            [self.graphView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-8],
            [self.graphView.topAnchor constraintEqualToAnchor:self.topAnchor constant:2],
            [self.graphView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-2],
            height
        ]];
    }
    return self;
}

- (void)configureWithEntity:(HAEntity *)entity featureConfig:(NSDictionary *)config {
    [super configureWithEntity:entity featureConfig:config];
    self.graphView.dataPoints = nil;
    self.loadingEntityId = entity.entityId;
    self.hidden = (entity.entityId.length == 0 || !entity.isAvailable);
    if (self.hidden) return;

    NSInteger hours = [config[@"hours_to_show"] isKindOfClass:[NSNumber class]]
        ? [config[@"hours_to_show"] integerValue] : 24;
    hours = MAX(1, MIN(hours, 168));
    NSString *entityId = entity.entityId;
    __weak typeof(self) weakSelf = self;
    [[HAHistoryManager sharedManager] fetchHistoryForEntityId:entityId hoursBack:hours completion:^(NSArray *points, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf || ![strongSelf.loadingEntityId isEqualToString:entityId]) return;
            if (points.count == 0) return;
            strongSelf.graphView.lineColor = [HAEntityDisplayHelper iconColorForEntity:entity];
            strongSelf.graphView.fillColor = [strongSelf.graphView.lineColor colorWithAlphaComponent:0.18];
            [strongSelf.graphView setDataPoints:points animated:NO];
        });
    }];
}

@end
