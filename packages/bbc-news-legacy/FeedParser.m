#import "FeedParser.h"
#import "Article.h"

@implementation FeedParser

- (NSArray *)parseData:(NSData *)data error:(NSError **)error {
    self.articles = [NSMutableArray array];
    self.currentItem = nil;
    self.activeField = nil;
    NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
    parser.delegate = self;
    parser.shouldResolveExternalEntities = NO;
    BOOL ok = [parser parse];
    if (!ok && error) *error = parser.parserError;
    return ok ? self.articles : nil;
}

- (void)parser:(NSXMLParser *)parser didStartElement:(NSString *)elementName
  namespaceURI:(NSString *)namespaceURI qualifiedName:(NSString *)qName attributes:(NSDictionary *)attributeDict {
    if ([elementName isEqualToString:@"item"] || [elementName isEqualToString:@"entry"]) {
        self.currentItem = [NSMutableDictionary dictionary];
    } else if (self.currentItem && ([elementName isEqualToString:@"thumbnail"] || [elementName isEqualToString:@"content"] || [elementName isEqualToString:@"enclosure"])) {
        NSString *candidate = [attributeDict objectForKey:@"url"] ?: [attributeDict objectForKey:@"href"];
        if ([candidate length] && ![self.currentItem objectForKey:@"imageURL"]) [self.currentItem setObject:candidate forKey:@"imageURL"];
    } else if (self.currentItem && ([@[@"title", @"description", @"link", @"pubDate", @"summary", @"published", @"updated"] containsObject:elementName])) {
        self.activeField = elementName;
        self.fieldText = [NSMutableString string];
    }
}

- (void)parser:(NSXMLParser *)parser foundCharacters:(NSString *)string {
    if (self.currentItem && self.fieldText) [self.fieldText appendString:string];
}

- (NSString *)cleanSummary:(NSString *)value {
    NSString *clean = value ?: @"";
    NSRegularExpression *tags = [NSRegularExpression regularExpressionWithPattern:@"<[^>]*>" options:0 error:NULL];
    clean = [tags stringByReplacingMatchesInString:clean options:0 range:NSMakeRange(0, [clean length]) withTemplate:@" "];
    NSArray *entities = @[@[@"&nbsp;", @" "], @[@"&quot;", @"\""], @[@"&#39;", @"'"], @[@"&apos;", @"'"], @[@"&amp;", @"&"], @[@"&lt;", @"<"], @[@"&gt;", @">"]];
    for (NSArray *pair in entities) clean = [clean stringByReplacingOccurrencesOfString:[pair objectAtIndex:0] withString:[pair objectAtIndex:1]];
    clean = [clean stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    return clean;
}

- (void)parser:(NSXMLParser *)parser didEndElement:(NSString *)elementName
  namespaceURI:(NSString *)namespaceURI qualifiedName:(NSString *)qName {
    if (self.currentItem && self.activeField && [elementName isEqualToString:self.activeField]) {
        NSString *value = [self.fieldText copy] ?: @"";
        if ([elementName isEqualToString:@"description"]) value = [self cleanSummary:value];
        [self.currentItem setObject:value forKey:elementName];
        self.activeField = nil;
        self.fieldText = nil;
    }
    if ([elementName isEqualToString:@"item"] && self.currentItem) {
        Article *article = [[Article alloc] init];
        article.title = [self.currentItem objectForKey:@"title"] ?: @"Untitled";
        article.summary = [self.currentItem objectForKey:@"description"] ?: @"";
        article.link = [self.currentItem objectForKey:@"link"] ?: @"";
        article.date = [self.currentItem objectForKey:@"pubDate"] ?: ([self.currentItem objectForKey:@"published"] ?: ([self.currentItem objectForKey:@"updated"] ?: @""));
        article.imageURL = [self.currentItem objectForKey:@"imageURL"] ?: @"";
        if ([article.link length] > 0) [self.articles addObject:article];
        self.currentItem = nil;
    }
}

@end
