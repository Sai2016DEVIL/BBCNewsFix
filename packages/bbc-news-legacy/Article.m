#import "Article.h"
@implementation Article
- (NSDictionary *)dictionaryRepresentation {
    return @{ @"title": self.title ?: @"", @"summary": self.summary ?: @"", @"link": self.link ?: @"", @"date": self.date ?: @"", @"imageURL": self.imageURL ?: @"" };
}
+ (Article *)articleFromDictionary:(NSDictionary *)dictionary {
    Article *article = [[Article alloc] init];
    article.title = [dictionary objectForKey:@"title"] ?: @"Untitled";
    article.summary = [dictionary objectForKey:@"summary"] ?: @"";
    article.link = [dictionary objectForKey:@"link"] ?: @"";
    article.date = [dictionary objectForKey:@"date"] ?: @"";
    article.imageURL = [dictionary objectForKey:@"imageURL"] ?: @"";
    return article;
}
@end
