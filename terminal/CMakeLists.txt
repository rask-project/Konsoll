# Konsoll's terminal as a library, for Konsoll and for applications that embed
# it: the VT emulator (term/), the PTY sessions (pty/, TerminalBackend), the
# scene-graph renderer, links, file transfers over ssh, shell integration and
# the Qt Quick items (TerminalView, Terminal) of the QML module
# Konsoll.Terminal. README.md says how to embed it.
#
# A static library, position independent so it can go into a shared library
# (an editor's plugin): konsoll_terminal (alias Konsoll::Terminal) and its QML
# plugin konsoll_terminalplugin (Konsoll::TerminalPlugin). A consumer links
# both and imports the plugin once in its C++:
#     Q_IMPORT_QML_PLUGIN(Konsoll_TerminalPlugin)
# Its QML uses Rask.Controls (SearchBar) at run time; set KONSOLL_RASK_QML_DIR
# to Rask's built qml/ folder for qmllint and qmlcachegen.
cmake_minimum_required(VERSION 3.21.1)

project(KonsollTerminal LANGUAGES CXX OBJCXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

find_package(Qt6 6.12 REQUIRED COMPONENTS Core Gui Network Qml Quick QuickControls2)

set(KONSOLL_RASK_QML_DIR "" CACHE PATH "Rask's built qml/ folder (Rask.Controls), for qmllint and qmlcachegen")
set(import_path_args)
if(KONSOLL_RASK_QML_DIR)
    set(import_path_args IMPORT_PATH "${KONSOLL_RASK_QML_DIR}")
endif()

# The module's qmldir and .qmltypes in qml/Konsoll/Terminal/; the folder is
# KONSOLL_TERMINAL_QML_DIR, the import path for a consumer's qmllint.
set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/qml")
set(KONSOLL_TERMINAL_QML_DIR "${QT_QML_OUTPUT_DIRECTORY}")
if(NOT PROJECT_IS_TOP_LEVEL)
    set(KONSOLL_TERMINAL_QML_DIR "${KONSOLL_TERMINAL_QML_DIR}" PARENT_SCOPE)
endif()

qt_add_library(konsoll_terminal STATIC)
add_library(Konsoll::Terminal ALIAS konsoll_terminal)

qt_add_qml_module(konsoll_terminal
    URI Konsoll.Terminal
    VERSION 1.0
    NAMESPACE konsoll
    ${import_path_args}
    QML_FILES
        Terminal.qml
        TerminalView.qml
    SOURCES
        AgentStatus.cpp
        AgentStatus.h
        FileDrag.h
        FileDrag.mm
        ImagePreview.h
        ImagePreview.mm
        KeyEncoder.cpp
        KeyEncoder.h
        LinkSettings.cpp
        LinkSettings.h
        NativeKeyTracker.cpp
        NativeKeyTracker.h
        ProcessKind.cpp
        ProcessKind.h
        ScrollbackSettings.cpp
        ScrollbackSettings.h
        ShellFunctions.cpp
        ShellFunctions.h
        ShellStartup.cpp
        ShellStartup.h
        SshTransfers.cpp
        SshTransfers.h
        TerminalBackend.cpp
        TerminalBackend.h
        TerminalDialogs.h
        TerminalDialogs.mm
        TerminalEnvironment.cpp
        TerminalEnvironment.h
        TerminalRenderer.cpp
        TerminalRenderer.h
        TerminalSession.cpp
        TerminalSession.h
        TextLinks.cpp
        TextLinks.h
        pty/PtyProcess.cpp
        pty/PtyProcess.h
        pty/PtyWorker.cpp
        pty/PtyWorker.h
        term/Cell.h
        term/Charsets.cpp
        term/Charsets.h
        term/CharWidth.cpp
        term/CharWidth.h
        term/Grapheme.cpp
        term/Grapheme.h
        term/Graphics.cpp
        term/Graphics.h
        term/Palette.cpp
        term/Palette.h
        term/Screen.cpp
        term/Screen.h
        term/Scrollback.cpp
        term/Scrollback.h
        term/ScreenRect.cpp
        term/Terminal.cpp
        term/Terminal.h
        term/TerminalReports.cpp
)
add_library(Konsoll::TerminalPlugin ALIAS konsoll_terminalplugin)

# The version the terminal reports (XTVERSION, DA2): Konsoll's, or the tag of
# the checkout another project builds the library from.
if(NOT KONSOLL_DISPLAY_VERSION)
    execute_process(
        COMMAND git describe --tags --abbrev=0
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        OUTPUT_VARIABLE KONSOLL_DISPLAY_VERSION
        OUTPUT_STRIP_TRAILING_WHITESPACE
        ERROR_QUIET
    )
    string(REGEX REPLACE "^v" "" KONSOLL_DISPLAY_VERSION "${KONSOLL_DISPLAY_VERSION}")
    if(NOT KONSOLL_DISPLAY_VERSION)
        set(KONSOLL_DISPLAY_VERSION "0.0.0")
    endif()
endif()
target_compile_definitions(konsoll_terminal PRIVATE KONSOLL_VERSION="${KONSOLL_DISPLAY_VERSION}")

# The shell integration the sessions install (:/shell-integration/...), and
# what Konsoll brings to an ssh host.
qt_add_resources(konsoll_terminal "konsoll_shell_integration"
    PREFIX "/"
    BASE ".."
    FILES
        ../shell-integration/konsoll.zsh
        ../shell-integration/konsoll.bash
        ../shell-integration/konsoll.fish
        ../shell-integration/konsoll-agent-hook
        ../shell-integration/konsoll-ssh.sh
        ../shell-integration/konsoll-remote.sh
        ../shell-integration/konsoll.sh
        ../shell-integration/konsoll-remote-hook
)

# <TerminalBackend.h>, "term/Terminal.h": for the generated QML type
# registrations and for the code that uses the library.
target_include_directories(konsoll_terminal PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

target_link_libraries(konsoll_terminal
    PUBLIC
        Qt6::Core
        Qt6::Gui
        Qt6::Network
        Qt6::Qml
        Qt6::Quick
    PRIVATE
        Qt6::QuickControls2
        "-framework AppKit"
        "-framework CoreGraphics"
        "-framework QuickLookThumbnailing"
        "-framework UniformTypeIdentifiers"
        z
)
