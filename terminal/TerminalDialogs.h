#pragma once

#include <QString>

#include <optional>

namespace konsoll::terminaldialogs
{

// Asks whether the program in the terminal titled `title` may read the
// clipboard (OSC 52 query). True if the user allowed it.
bool confirmClipboardRead(const QString &title);

// ssh's question `prompt` while a file transfer connects to `host`
// (SshTransfers.h): a password, passphrase or code typed in a secure field,
// or "yes" to a new host key. nullopt when cancelled.
std::optional<QString> answerSshPrompt(const QString &host, const QString &prompt);

} // namespace konsoll::terminaldialogs
