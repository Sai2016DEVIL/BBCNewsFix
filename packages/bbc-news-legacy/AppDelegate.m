#import "AppDelegate.h"
#import "NewsViewController.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];

    NSArray *titles = @[@"Top", @"UK", @"World", @"Business", @"Tech", @"Science"];
    NSArray *feeds = @[
        @"https://feeds.bbci.co.uk/news/rss.xml",
        @"https://feeds.bbci.co.uk/news/uk/rss.xml",
        @"https://feeds.bbci.co.uk/news/world/rss.xml",
        @"https://feeds.bbci.co.uk/news/business/rss.xml",
        @"https://feeds.bbci.co.uk/news/technology/rss.xml",
        @"https://feeds.bbci.co.uk/news/science_and_environment/rss.xml"
    ];

    NSMutableArray *controllers = [NSMutableArray array];
    for (NSUInteger i = 0; i < [titles count]; i++) {
        NewsViewController *news = [[NewsViewController alloc] initWithFeedTitle:[titles objectAtIndex:i]
                                                                         feedURL:[NSURL URLWithString:[feeds objectAtIndex:i]]];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:news];
        news.tabBarItem.title = [titles objectAtIndex:i];
        nav.navigationBar.tintColor = [UIColor colorWithRed:0.72 green:0.02 blue:0.04 alpha:1.0];
        [controllers addObject:nav];
    }

    UITabBarController *tabs = [[UITabBarController alloc] init];
    tabs.viewControllers = controllers;
    tabs.tabBar.tintColor = [UIColor colorWithRed:0.72 green:0.02 blue:0.04 alpha:1.0];
    self.window.rootViewController = tabs;
    [self.window makeKeyAndVisible];
    return YES;
}

@end
