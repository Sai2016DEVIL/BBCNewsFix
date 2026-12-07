#import <Foundation/Foundation.h>
@interface FeedParser : NSObject <NSXMLParserDelegate>
@property (nonatomic, strong) NSMutableArray *articles;
@property (nonatomic, strong) NSMutableDictionary *currentItem;
@property (nonatomic, strong) NSMutableString *fieldText;
@property (nonatomic, copy) NSString *activeField;
- (NSArray *)parseData:(NSData *)data error:(NSError **)error;
@end
