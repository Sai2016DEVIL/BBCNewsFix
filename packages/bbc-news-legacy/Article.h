#import <Foundation/Foundation.h>
@interface Article : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *summary;
@property (nonatomic, copy) NSString *link;
@property (nonatomic, copy) NSString *date;
@property (nonatomic, copy) NSString *imageURL;
- (NSDictionary *)dictionaryRepresentation;
+ (Article *)articleFromDictionary:(NSDictionary *)dictionary;
@end
