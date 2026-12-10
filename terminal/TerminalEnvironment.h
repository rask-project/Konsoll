#pragma once

class QQmlEngine;

namespace konsoll
{

// What terminals need once per application, wherever they are embedded: the
// native key codes of the kitty protocol (NativeKeyTracker), the mouse events
// a Cmd+drag of a file link starts from (FileDrag.h) and the shell functions
// the integration scripts source (ShellFunctions); with `engine`, the
// image://konsoll-preview/ provider of the Cmd+hover previews on it. Safe to
// call again: TerminalRenderer and TerminalSession call it as they start.
void prepareTerminalEnvironment(QQmlEngine *engine);

} // namespace konsoll
