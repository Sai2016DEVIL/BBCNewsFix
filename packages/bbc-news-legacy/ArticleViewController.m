#import "ArticleViewController.h"

@interface ArticleViewController ()
@property (nonatomic, strong) NSURL *articleURL;
@property (nonatomic, strong) UIWebView *webView;
@property (nonatomic, strong) UIActivityIndicatorView *activity;
@end

@implementation ArticleViewController

- (id)initWithURL:(NSURL *)url title:(NSString *)title {
    self = [super init];
    if (self) { self.articleURL = url; self.title = title; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.webView = [[UIWebView alloc] initWithFrame:self.view.bounds];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.webView.delegate = self;
    self.webView.scalesPageToFit = YES;
    self.webView.mediaPlaybackRequiresUserAction = NO;
    [self.view addSubview:self.webView];

    self.activity = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.activity];
    UIBarButtonItem *open = [[UIBarButtonItem alloc] initWithTitle:@"Open in Safari" style:UIBarButtonItemStyleBordered target:self action:@selector(openInSafari)];
    UIBarButtonItem *flex = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    UIBarButtonItem *bookmark = [[UIBarButtonItem alloc] initWithTitle:@"Save" style:UIBarButtonItemStyleBordered target:self action:@selector(toggleBookmark)];
    self.toolbarItems = @[flex, bookmark, flex, open];
    self.navigationController.toolbarHidden = NO;

    if (self.articleURL) [self.webView loadRequest:[NSURLRequest requestWithURL:self.articleURL cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:30.0]];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.toolbarHidden = YES;
}

- (void)webViewDidStartLoad:(UIWebView *)webView { [self.activity startAnimating]; }
- (void)webViewDidFinishLoad:(UIWebView *)webView { [self.activity stopAnimating]; }
- (void)webView:(UIWebView *)webView didFailLoadWithError:(NSError *)error {
    [self.activity stopAnimating];
    if (error.code == NSURLErrorCancelled) return;
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Page could not load"
                                                    message:[NSString stringWithFormat:@"%@\n\nOlder iOS versions may not support the site's current TLS or web features.", error.localizedDescription ?: @"Unknown error"]
                                                   delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
    [alert show];
}

- (void)toggleBookmark {
    if (!self.articleURL) return;
    NSMutableArray *saved = [[[NSUserDefaults standardUserDefaults] arrayForKey:@"BBCNewsLegacy.Bookmarks"] mutableCopy];
    if (!saved) saved = [NSMutableArray array];
    NSString *link = self.articleURL.absoluteString;
    NSUInteger index = [saved indexOfObject:link];
    if (index == NSNotFound) { [saved addObject:link]; [self showMessage:@"Story saved" message:@"This story link has been added to your bookmarks."]; }
    else { [saved removeObjectAtIndex:index]; [self showMessage:@"Bookmark removed" message:@"This story is no longer bookmarked."]; }
    [[NSUserDefaults standardUserDefaults] setObject:saved forKey:@"BBCNewsLegacy.Bookmarks"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)showMessage:(NSString *)title message:(NSString *)message {
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:title message:message delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil]; [alert show];
}

- (void)openInSafari {
    if (self.articleURL) [[UIApplication sharedApplication] openURL:self.articleURL];
}

@end
