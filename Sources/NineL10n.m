#import "NineL10n.h"

NSString *const NineLanguageChangedNotification = @"NineHA.LanguageChanged";

static NSString *const NLPreferenceKey = @"NineHA.Language";

static NSBundle *NLCachedBundle;
static NSString *NLCachedLanguage;

NSArray *NLSupportedLanguages(void) {
    return @[@"it", @"en", @"fr", @"de", @"es"];
}

NSString *NLLanguageName(NSString *code) {
    NSDictionary *names = @{
        @"it": @"Italiano", @"en": @"English", @"fr": @"Français",
        @"de": @"Deutsch", @"es": @"Español"
    };
    return names[code] ?: code;
}

NSString *NLPreferredLanguage(void) {
    NSString *code = [[NSUserDefaults standardUserDefaults]
        stringForKey:NLPreferenceKey];
    return [NLSupportedLanguages() containsObject:code] ? code : nil;
}

void NLSetPreferredLanguage(NSString *code) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

    if ([NLSupportedLanguages() containsObject:code]) {
        [defaults setObject:code forKey:NLPreferenceKey];
    } else {
        [defaults removeObjectForKey:NLPreferenceKey];
    }

    NLCachedBundle = nil;
    NLCachedLanguage = nil;

    [[NSNotificationCenter defaultCenter]
        postNotificationName:NineLanguageChangedNotification object:nil];
}

NSString *NLSystemLanguage(void) {
    // Prima lingua di sistema supportata; altrimenti inglese.
    for (NSString *preferred in [NSLocale preferredLanguages]) {
        NSString *code = [[preferred componentsSeparatedByString:@"-"]
            firstObject].lowercaseString;
        if ([NLSupportedLanguages() containsObject:code]) return code;
    }
    return @"en";
}

NSString *NLCurrentLanguage(void) {
    if (!NLCachedLanguage) {
        NLCachedLanguage = NLPreferredLanguage() ?: NLSystemLanguage();
    }
    return NLCachedLanguage;
}

static NSBundle *NLBundle(void) {
    if (NLCachedBundle) return NLCachedBundle;

    NSString *path = [[NSBundle mainBundle]
        pathForResource:NLCurrentLanguage() ofType:@"lproj"];
    NLCachedBundle = path ? [NSBundle bundleWithPath:path] : nil;
    if (!NLCachedBundle) NLCachedBundle = [NSBundle mainBundle];
    return NLCachedBundle;
}

NSString *NL(NSString *key) {
    if (!key.length) return key;
    return [NLBundle() localizedStringForKey:key value:key table:nil];
}

NSLocale *NLLocale(void) {
    NSDictionary *regions = @{
        @"it": @"it_IT", @"en": @"en_US", @"fr": @"fr_FR",
        @"de": @"de_DE", @"es": @"es_ES"
    };

    // Se la lingua coincide con quella di sistema usiamo il locale
    // dell'utente (per esempio en_GB o de_CH).
    NSLocale *current = [NSLocale currentLocale];
    NSString *language = [current objectForKey:NSLocaleLanguageCode];
    if ([language isEqualToString:NLCurrentLanguage()]) return current;

    return [NSLocale localeWithLocaleIdentifier:regions[NLCurrentLanguage()]];
}
