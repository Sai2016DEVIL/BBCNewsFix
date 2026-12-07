#import "NewsViewController.h"
#import "FeedParser.h"
#import "Article.h"
#import "ArticleViewController.h"

@interface NewsViewController () <UISearchBarDelegate>
@property (nonatomic, strong) NSURL *feedURL;
@property (nonatomic, strong) NSArray *articles;
@property (nonatomic, copy) NSString *statusMessage;
@property (nonatomic, assign) BOOL loading;
@property (nonatomic, strong) NSArray *visibleArticles;
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) NSCache *imageCache;
@end

@implementation NewsViewController

- (id)initWithFeedTitle:(NSString *)title feedURL:(NSURL *)url {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) { self.title = title; self.feedURL = url; self.articles = @[]; self.visibleArticles = @[]; self.imageCache = [[NSCache alloc] init]; }
    return self;
}

- (NSString *)cacheKey {
    return [NSString stringWithFormat:@"BBCNewsLegacy.Cache.%@", self.feedURL.absoluteString ?: @"feed"];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.97 alpha:1.0];
    self.tableView.separatorColor = [UIColor colorWithWhite:0.86 alpha:1.0];
    self.tableView.rowHeight = 116.0;
    self.tableView.estimatedRowHeight = 116.0;
    UIImage *wordmark = [UIImage imageNamed:@"BBCNewsWordmark"];
    UIImageView *masthead = [[UIImageView alloc] initWithImage:wordmark];
    masthead.frame = CGRectMake(0, 0, 132, 40);
    masthead.contentMode = UIViewContentModeScaleAspectFit;
    masthead.accessibilityLabel = @"BBC News logo-style wordmark";
    self.navigationItem.titleView = masthead;
    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectMake(0, 0, self.tableView.bounds.size.width, 44)];
    self.searchBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.searchBar.placeholder = @"Search stories";
    self.searchBar.delegate = self;
    self.tableView.tableHeaderView = self.searchBar;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh
                                                                                           target:self action:@selector(loadFeed)];
    self.refreshControl = [[UIRefreshControl alloc] init];
    [self.refreshControl addTarget:self action:@selector(loadFeed) forControlEvents:UIControlEventValueChanged];
    [self loadCachedArticles];
    [self loadFeed];
}

- (void)loadCachedArticles {
    NSArray *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:[self cacheKey]];
    if (![saved isKindOfClass:[NSArray class]]) return;
    NSMutableArray *items = [NSMutableArray array];
    for (id value in saved) if ([value isKindOfClass:[NSDictionary class]]) [items addObject:[Article articleFromDictionary:value]];
    self.articles = items; self.visibleArticles = items;
    if ([items count] > 0) self.statusMessage = @"Showing saved stories while checking for updates…";
    [self.tableView reloadData];
}

- (void)finishLoadingWithMessage:(NSString *)message {
    self.loading = NO;
    self.statusMessage = message;
    [self.refreshControl endRefreshing];
    UILabel *footer = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, self.tableView.bounds.size.width - 24, 42)];
    footer.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    footer.textAlignment = NSTextAlignmentCenter;
    footer.textColor = [UIColor grayColor];
    footer.font = [UIFont systemFontOfSize:11.0];
    footer.numberOfLines = 2;
    footer.text = message;
    self.tableView.tableFooterView = footer;
    [self.tableView reloadData];
}

- (void)loadFeed {
    if (self.loading || !self.feedURL) return;
    self.loading = YES;
    self.statusMessage = @"Loading stories…";
    [self.tableView reloadData];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:self.feedURL
                                                           cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                                       timeoutInterval:25.0];
    [request setValue:@"BBCNewsLegacy/1.0 (legacy iOS RSS reader)" forHTTPHeaderField:@"User-Agent"];
    [NSURLConnection sendAsynchronousRequest:request queue:[NSOperationQueue mainQueue]
                           completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
        if (error || !data) {
            NSString *message = [NSString stringWithFormat:@"Could not load the feed. %@", error.localizedDescription ?: @"No response received."];
            [self finishLoadingWithMessage:message];
            return;
        }
        if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
            NSInteger code = [(NSHTTPURLResponse *)response statusCode];
            if (code < 200 || code >= 300) {
                [self finishLoadingWithMessage:[NSString stringWithFormat:@"The feed server returned HTTP %ld.", (long)code]];
                return;
            }
        }
        FeedParser *parser = [[FeedParser alloc] init];
        NSError *parseError = nil;
        NSArray *parsed = [parser parseData:data error:&parseError];
        if (![parsed count]) {
            [self finishLoadingWithMessage:parseError.localizedDescription ?: @"The feed contained no readable stories."];
            return;
        }
        self.articles = parsed; [self applySearch:self.searchBar.text];
        NSMutableArray *saved = [NSMutableArray array];
        for (Article *article in parsed) [saved addObject:[article dictionaryRepresentation]];
        [[NSUserDefaults standardUserDefaults] setObject:saved forKey:[self cacheKey]];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [self finishLoadingWithMessage:[NSString stringWithFormat:@"Updated %@ · %@ stories", [self formattedNow], @([parsed count])]];
    }];
}

- (NSString *)formattedNow {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_GB"];
    formatter.dateStyle = NSDateFormatterNoStyle;
    formatter.timeStyle = NSDateFormatterShortStyle;
    return [formatter stringFromDate:[NSDate date]];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.visibleArticles count] ? [self.visibleArticles count] : 1;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tableView.bounds.size.width, 42)];
    header.backgroundColor = [UIColor colorWithWhite:0.94 alpha:1.0];
    UIButton *source = [UIButton buttonWithType:UIButtonTypeCustom];
    source.frame = CGRectInset(header.bounds, 12, 3);
    source.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    source.titleLabel.font = [UIFont systemFontOfSize:12.0];
    [source setTitle:@"BBC News feed · Tap to visit bbc.co.uk/news" forState:UIControlStateNormal];
    [source setTitleColor:[UIColor colorWithRed:0.66 green:0.02 blue:0.04 alpha:1.0] forState:UIControlStateNormal];
    [source addTarget:self action:@selector(openBBCSite) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:source];
    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section { return 42.0; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (![self.articles count]) {
        static NSString *EmptyID = @"EmptyCell";
        UITableViewCell *empty = [tableView dequeueReusableCellWithIdentifier:EmptyID];
        if (!empty) empty = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:EmptyID];
        empty.selectionStyle = UITableViewCellSelectionStyleNone;
        empty.textLabel.text = self.loading ? @"Loading BBC News…" : @"No stories available";
        empty.detailTextLabel.text = self.statusMessage ?: @"Pull down to retry.";
        empty.detailTextLabel.numberOfLines = 0;
        empty.textLabel.font = [UIFont boldSystemFontOfSize:16.0];
        return empty;
    }
    static NSString *CellID = @"StoryCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellID];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:CellID];
    Article *article = [self.visibleArticles objectAtIndex:indexPath.row];
    cell.textLabel.text = article.title;
    cell.textLabel.font = [UIFont boldSystemFontOfSize:15.0];
    cell.textLabel.numberOfLines = 3;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@  %@", article.date ?: @"", article.summary ?: @""];
    cell.detailTextLabel.font = [UIFont systemFontOfSize:11.0];
    cell.detailTextLabel.textColor = [UIColor darkGrayColor];
    cell.detailTextLabel.numberOfLines = 2;
    cell.imageView.image = [self placeholderImage];
    cell.imageView.contentMode = UIViewContentModeScaleAspectFill;
    cell.imageView.clipsToBounds = YES;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    cell.accessibilityIdentifier = article.imageURL ?: @"";
    if ([article.imageURL length] > 0) {
        UIImage *cached = [self.imageCache objectForKey:article.imageURL];
        if (cached) cell.imageView.image = cached;
        else {
            NSURL *imageURL = [NSURL URLWithString:article.imageURL];
            if (imageURL && ([imageURL.scheme.lowercaseString isEqualToString:@"https"] || [imageURL.scheme.lowercaseString isEqualToString:@"http"])) {
                NSURLRequest *imageRequest = [NSURLRequest requestWithURL:imageURL cachePolicy:NSURLRequestReturnCacheDataElseLoad timeoutInterval:15.0];
                [NSURLConnection sendAsynchronousRequest:imageRequest queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
                    if (!error && data) {
                        UIImage *image = [UIImage imageWithData:data];
                        if (image) {
                            [self.imageCache setObject:image forKey:article.imageURL];
                            UITableViewCell *visibleCell = [self.tableView cellForRowAtIndexPath:indexPath];
                            if ([visibleCell.accessibilityIdentifier isEqualToString:article.imageURL]) {
                                visibleCell.imageView.image = image;
                                [visibleCell setNeedsLayout];
                            }
                        }
                    }
                }];
            }
        }
    }
    return cell;
}

- (UIImage *)placeholderImage {
    CGSize size = CGSizeMake(96, 72);
    UIGraphicsBeginImageContextWithOptions(size, YES, 0.0);
    [[UIColor colorWithWhite:0.91 alpha:1.0] setFill];
    UIRectFill(CGRectMake(0, 0, size.width, size.height));
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (![self.articles count]) { [self loadFeed]; return; }
    Article *article = [self.visibleArticles objectAtIndex:indexPath.row];
    NSURL *url = [NSURL URLWithString:article.link];
    if (!url || !([url.scheme.lowercaseString isEqualToString:@"https"] || [url.scheme.lowercaseString isEqualToString:@"http"])) return;
    ArticleViewController *view = [[ArticleViewController alloc] initWithURL:url title:article.title];
    [self.navigationController pushViewController:view animated:YES];
}

- (void)applySearch:(NSString *)query {
    NSString *needle = [[query ?: @""] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (![needle length]) self.visibleArticles = self.articles;
    else {
        NSPredicate *predicate = [NSPredicate predicateWithBlock:^BOOL(Article *a, NSDictionary *bindings) {
            return [a.title rangeOfString:needle options:NSCaseInsensitiveSearch].location != NSNotFound ||
                   [a.summary rangeOfString:needle options:NSCaseInsensitiveSearch].location != NSNotFound;
        }];
        self.visibleArticles = [self.articles filteredArrayUsingPredicate:predicate];
    }
    [self.tableView reloadData];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText { [self applySearch:searchText]; }
- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar { [searchBar resignFirstResponder]; }

- (void)openBBCSite {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://www.bbc.co.uk/news"]];
}

@end
