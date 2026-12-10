# A window holding one embedded terminal (Konsoll.Terminal's Terminal): what
# an application that embeds Konsoll's terminal does, and its check. Built
# with KONSOLL_BUILD_EXAMPLES; run build/.../examples/embed/konsoll-embed.app.
qt_add_executable(konsoll-embed MACOSX_BUNDLE main.cpp)

qt_add_qml_module(konsoll-embed
    URI EmbedExample
    VERSION 1.0
    IMPORT_PATH "${KONSOLL_TERMINAL_QML_DIR}" "${CMAKE_BINARY_DIR}/external/rask/qml"
    DEPENDENCIES Konsoll.Terminal
    QML_FILES Main.qml
)

set_target_properties(konsoll-embed PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER com.github.rask-project.konsoll.embed-example
    MACOSX_BUNDLE_BUNDLE_NAME "Konsoll Embed"
)

# The terminal's library and QML plugin; Rask.Controls for its find bar.
target_link_libraries(konsoll-embed PRIVATE
    Qt6::Quick
    Konsoll::Terminal
    Konsoll::TerminalPlugin
    Rask::Controls
)
rask_embed_libraries(konsoll-embed LIBRARIES Rask::Controls)
