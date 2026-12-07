#import <UIKit/UIKit.h>
@interface ArticleViewController : UIViewController <UIWebViewDelegate>
- (id)initWithURL:(NSURL *)url title:(NSString *)title;
@end
