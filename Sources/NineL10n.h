#import <Foundation/Foundation.h>

/*
 * Localizzazione di NineHA.
 *
 * Le chiavi sono i testi italiani presenti nel codice: NL(@"Accendi").
 * Le traduzioni stanno in Resources/<lingua>.lproj/Localizable.strings.
 * Una chiave assente restituisce il testo italiano.
 *
 * La lingua segue iOS, oppure la scelta fatta nelle impostazioni
 * dell'app (NineHA.Language). Lingue non supportate: inglese.
 */

extern NSString *const NineLanguageChangedNotification;

// format_arg: il compilatore controlla ancora gli argomenti di
// stringWithFormat: quando la chiave contiene %@, %ld, ...
NSString *NL(NSString *key) __attribute__((format_arg(1)));

NSArray *NLSupportedLanguages(void);        // @[@"it", @"en", ...]
NSString *NLLanguageName(NSString *code);   // nome nella lingua stessa
NSString *NLPreferredLanguage(void);        // nil = segue il sistema
void NLSetPreferredLanguage(NSString *code);
NSString *NLCurrentLanguage(void);          // lingua effettivamente in uso
NSString *NLSystemLanguage(void);           // lingua che userebbe "Sistema"
NSLocale *NLLocale(void);                   // per numeri e date
