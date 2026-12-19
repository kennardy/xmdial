#include "sony_head_tracker/logger.hpp"
// Replace the upstream diagnostic logger: do not retain HID data or device identifiers.
namespace sony {
Logger& Logger::instance(){static Logger logger;return logger;}
void Logger::write(LogLevel, std::wstring){}
}
