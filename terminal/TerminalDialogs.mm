#import <AppKit/AppKit.h>

#include "TerminalDialogs.h"

#include <QCoreApplication>

namespace konsoll::terminaldialogs
{

bool confirmClipboardRead(const QString &title)
{
    NSAlert *const alert = [[NSAlert alloc] init];
    [alert setAlertStyle:NSAlertStyleWarning];
    [alert setMessageText:@"Allow access to the clipboard?"];
    [alert setInformativeText:[NSString stringWithFormat:@"The program running in “%@” wants to read the clipboard. "
                                                         @"You can change this in Settings > Security.",
                                                         title.toNSString()]];
    [alert addButtonWithTitle:@"Allow"];
    [alert addButtonWithTitle:@"Deny"];
    const bool allowed = [alert runModal] == NSAlertFirstButtonReturn;
    [alert release];
    return allowed;
}

std::optional<QString> answerSshPrompt(const QString &host, const QString &prompt)
{
    // A new host key: ssh asks "Are you sure you want to continue
    // connecting (yes/no/[fingerprint])?" after showing the fingerprint.
    const bool confirmation = prompt.contains(QStringLiteral("(yes/no"));
    NSAlert *const alert = [[NSAlert alloc] init];
    [alert setAlertStyle:confirmation ? NSAlertStyleWarning : NSAlertStyleInformational];
    [alert setMessageText:confirmation
                              ? [NSString stringWithFormat:@"Connect to “%@” for file transfers?", host.toNSString()]
                              : [NSString stringWithFormat:@"Sign in to “%@” for file transfers", host.toNSString()]];
    [alert setInformativeText:confirmation
                                  ? prompt.trimmed().toNSString()
                                  : [NSString stringWithFormat:@"%@\n\n%@ passes it to ssh and keeps it "
                                                               @"nowhere.",
                                                               prompt.trimmed().toNSString(),
                                                               QCoreApplication::applicationName().toNSString()]];
    [alert addButtonWithTitle:confirmation ? @"Connect" : @"OK"];
    [alert addButtonWithTitle:@"Cancel"];
    NSSecureTextField *const field =
        confirmation ? nil : [[NSSecureTextField alloc] initWithFrame:NSMakeRect(0, 0, 260, 24)];
    if (field != nil) {
        [alert setAccessoryView:field];
        [[alert window] setInitialFirstResponder:field];
    }
    [NSApp activateIgnoringOtherApps:YES];
    const bool accepted = [alert runModal] == NSAlertFirstButtonReturn;
    std::optional<QString> answer;
    if (accepted) {
        answer = field != nil ? QString::fromNSString([field stringValue]) : QStringLiteral("yes");
    }
    [field release];
    [alert release];
    return answer;
}

} // namespace konsoll::terminaldialogs
