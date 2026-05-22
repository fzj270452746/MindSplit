#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The "coins" asset catalog image resource.
static NSString * const ACImageNameCoins AC_SWIFT_PRIVATE = @"coins";

#undef AC_SWIFT_PRIVATE
